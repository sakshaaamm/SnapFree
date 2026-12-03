import XCTest
import AppKit
@testable import SnapFree

final class SnapFreeTests: XCTestCase {
    // MARK: - Display geometry

    func testScreenCaptureKitRectConvertsToAppKitCoordinates() {
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        let source = CGRect(x: 120, y: 80, width: 300, height: 200)

        let converted = DisplayGeometry.appKitRect(fromScreenCaptureKit: source)

        XCTAssertEqual(converted.minX, 120)
        XCTAssertEqual(converted.minY, primaryHeight - 280)
        XCTAssertEqual(converted.width, 300)
        XCTAssertEqual(converted.height, 200)
    }

    // MARK: - Redaction

    func testRedactionUsesBottomLeftRegionForCropping() throws {
        let image = makeImage(size: 100) { context in
            // Top half red, bottom half blue in the displayed image.
            context.setFillColor(NSColor.red.cgColor)
            context.fill(CGRect(x: 0, y: 50, width: 100, height: 50))
            context.setFillColor(NSColor.blue.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: 100, height: 50))
        }
        let model = AnnotationCanvasModel(image: image)

        let patch = try XCTUnwrap(model.effectPatch(
            .pixelate(scale: 8),
            region: CGRect(x: 25, y: 10, width: 50, height: 30)
        ))
        let color = try XCTUnwrap(centerColor(of: patch))

        XCTAssertGreaterThan(color.blue, 0.8)
        XCTAssertLessThan(color.red, 0.2)
    }

    func testRedactionRespectsAnnotationOrderDuringExport() throws {
        let image = makeImage(size: 100) { context in
            context.setFillColor(NSColor.white.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: 100, height: 100))
        }
        let model = AnnotationCanvasModel(image: image)
        let redRect = ShapeAnnotation(
            type: .rectangle,
            frame: CGRect(x: 35, y: 35, width: 30, height: 30),
            color: .red,
            fillColor: .red
        )
        let blur = BlurAnnotation(frame: CGRect(x: 20, y: 20, width: 60, height: 60), blurRadius: 2)
        model.annotations = [redRect, blur]

        let output = model.renderFinalImage()
        let cgImage = try XCTUnwrap(output.cgImage(forProposedRect: nil, context: nil, hints: nil))
        let color = try XCTUnwrap(centerColor(of: cgImage))

        // The later blur must cover the earlier rectangle, matching the preview.
        XCTAssertGreaterThan(color.red, 0.8)
        XCTAssertGreaterThan(color.green, 0.8)
        XCTAssertGreaterThan(color.blue, 0.8)
    }

    // MARK: - Storage

    func testGeneratedFilenamesDoNotOverwriteExistingCaptures() throws {
        let fileManager = FileManager.default
        let directory = fileManager.temporaryDirectory
            .appendingPathComponent("SnapFreeTests-\(UUID().uuidString)", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: directory) }

        let storage = StorageManager.shared
        storage.saveDirectoryOverride = directory
        defer { storage.saveDirectoryOverride = nil }

        let image = makeImage(size: 8) { context in
            context.setFillColor(NSColor.black.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }

        let first = try storage.saveImage(image)
        let second = try storage.saveImage(image)

        XCTAssertNotEqual(first.lastPathComponent, second.lastPathComponent)
        XCTAssertTrue(fileManager.fileExists(atPath: first.path))
        XCTAssertTrue(fileManager.fileExists(atPath: second.path))
    }

    func testJPEGExtensionUsesJPEGEncoding() throws {
        let fileManager = FileManager.default
        let directory = fileManager.temporaryDirectory
            .appendingPathComponent("SnapFreeTests-\(UUID().uuidString)", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: directory) }

        let image = makeImage(size: 8) { context in
            context.setFillColor(NSColor.red.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }
        let url = directory.appendingPathComponent("capture.jpeg")

        try StorageManager.shared.saveImage(image, to: url)
        let data = try Data(contentsOf: url)

        XCTAssertTrue(data.starts(with: [0xFF, 0xD8]))
    }

    // MARK: - Editing

    func testCropMovesAnnotationsIntoCroppedCoordinateSpace() {
        let image = makeImage(size: 100) { context in
            context.setFillColor(NSColor.white.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: 100, height: 100))
        }
        let model = AnnotationCanvasModel(image: image)
        let annotation = ShapeAnnotation(
            type: .rectangle,
            frame: CGRect(x: 60, y: 60, width: 20, height: 20),
            color: .red
        )
        model.annotations = [annotation]

        let command = CropCommand(
            cropRect: CGRect(x: 50, y: 50, width: 50, height: 50),
            canvas: model
        )
        model.history.execute(command)

        XCTAssertEqual(model.image.size.width, 50)
        XCTAssertEqual(model.annotations.first?.frame, CGRect(x: 10, y: 10, width: 20, height: 20))

        model.history.undo()

        XCTAssertEqual(model.image.size.width, 100)
        XCTAssertEqual(model.annotations.first?.frame, CGRect(x: 60, y: 60, width: 20, height: 20))
    }

    func testHistoryChangesMarkCanvasDirty() {
        let image = makeImage(size: 20) { context in
            context.setFillColor(NSColor.white.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
        }
        let model = AnnotationCanvasModel(image: image)
        let annotation = ShapeAnnotation(
            type: .rectangle,
            frame: CGRect(x: 2, y: 2, width: 10, height: 10),
            color: .red
        )

        XCTAssertFalse(model.hasUnsavedChanges)
        model.history.execute(AddAnnotationCommand(annotation: annotation, canvas: model))
        XCTAssertTrue(model.hasUnsavedChanges)

        model.markSaved()
        XCTAssertFalse(model.hasUnsavedChanges)
    }

    // MARK: - Helpers

    private func makeImage(size: Int, draw: (CGContext) -> Void) -> NSImage {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let context = CGContext(
            data: nil,
            width: size,
            height: size,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        draw(context)
        let cgImage = context.makeImage()!
        return NSImage(cgImage: cgImage, size: NSSize(width: size, height: size))
    }

    private func centerColor(of image: CGImage) -> (red: Double, green: Double, blue: Double)? {
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        let offset = ((height / 2) * width + (width / 2)) * 4
        return (
            Double(pixels[offset]) / 255,
            Double(pixels[offset + 1]) / 255,
            Double(pixels[offset + 2]) / 255
        )
    }
}