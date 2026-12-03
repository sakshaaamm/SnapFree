//
//  EditCommand.swift
//  SnapFree
//
//  Phase 2: Annotation Editor - Command Pattern for Undo/Redo
//

import AppKit

// MARK: - Command Protocol

protocol EditCommand {
    func execute()
    func undo()
    func redo()
}

// MARK: - Add Annotation Command

class AddAnnotationCommand: EditCommand {
    private let annotation: any AnnotationProtocol
    private weak var canvas: AnnotationCanvasModel?
    
    init(annotation: any AnnotationProtocol, canvas: AnnotationCanvasModel) {
        self.annotation = annotation
        self.canvas = canvas
    }
    
    func execute() {
        canvas?.addAnnotation(annotation)
    }
    
    func undo() {
        canvas?.removeAnnotation(annotation)
    }
    
    func redo() {
        execute()
    }
}

// MARK: - Remove Annotation Command

class RemoveAnnotationCommand: EditCommand {
    private let annotation: any AnnotationProtocol
    private let index: Int
    private weak var canvas: AnnotationCanvasModel?
    
    init(annotation: any AnnotationProtocol, index: Int, canvas: AnnotationCanvasModel) {
        self.annotation = annotation
        self.index = index
        self.canvas = canvas
    }
    
    func execute() {
        canvas?.removeAnnotation(annotation)
    }
    
    func undo() {
        canvas?.insertAnnotation(annotation, at: index)
    }
    
    func redo() {
        execute()
    }
}

// MARK: - Move Annotation Command

class MoveAnnotationCommand: EditCommand {
    private let annotationID: UUID
    private let oldFrame: CGRect
    private let newFrame: CGRect
    private weak var canvas: AnnotationCanvasModel?
    
    init(annotationID: UUID, from oldFrame: CGRect, to newFrame: CGRect, canvas: AnnotationCanvasModel) {
        self.annotationID = annotationID
        self.oldFrame = oldFrame
        self.newFrame = newFrame
        self.canvas = canvas
    }
    
    func execute() {
        canvas?.moveAnnotation(id: annotationID, to: newFrame)
    }
    
    func undo() {
        canvas?.moveAnnotation(id: annotationID, to: oldFrame)
    }
    
    func redo() {
        execute()
    }
}

// MARK: - Resize Annotation Command

class ResizeAnnotationCommand: EditCommand {
    private let annotation: any AnnotationProtocol
    private let oldFrame: CGRect
    private let newFrame: CGRect
    
    init(annotation: any AnnotationProtocol, from oldFrame: CGRect, to newFrame: CGRect) {
        self.annotation = annotation
        self.oldFrame = oldFrame
        self.newFrame = newFrame
    }
    
    func execute() {
        // Apply new frame
    }
    
    func undo() {
        // Restore old frame
    }
    
    func redo() {
        execute()
    }
}

// MARK: - Crop Command

class CropCommand: EditCommand {
    private let requestedCropRect: CGRect
    private var originalImage: NSImage?
    private var croppedImage: NSImage?
    private var originalAnnotations: [any AnnotationProtocol] = []
    private var croppedAnnotations: [any AnnotationProtocol] = []
    private weak var canvas: AnnotationCanvasModel?
    
    init(cropRect: CGRect, canvas: AnnotationCanvasModel) {
        self.requestedCropRect = cropRect
        self.canvas = canvas
    }
    
    func execute() {
        guard let canvas = canvas else { return }
        let bounds = CGRect(origin: .zero, size: canvas.image.size)
        let cropRect = requestedCropRect.standardized.intersection(bounds)
        guard !cropRect.isNull, cropRect.width > 1, cropRect.height > 1 else { return }

        originalImage = canvas.image
        originalAnnotations = canvas.annotations

        let cropped = canvas.crop(to: cropRect)
        croppedImage = cropped
        croppedAnnotations = originalAnnotations.map {
            shifted($0, dx: -cropRect.minX, dy: -cropRect.minY)
        }

        canvas.image = cropped
        canvas.annotations = croppedAnnotations
        canvas.selectedAnnotation = nil
    }
    
    func undo() {
        guard let original = originalImage else { return }
        canvas?.image = original
        canvas?.annotations = originalAnnotations
        canvas?.selectedAnnotation = nil
    }
    
    func redo() {
        guard let cropped = croppedImage else { return }
        canvas?.image = cropped
        canvas?.annotations = croppedAnnotations
        canvas?.selectedAnnotation = nil
    }

    /// Move an annotation into the cropped image's coordinate space.
    private func shifted(_ annotation: any AnnotationProtocol, dx: CGFloat, dy: CGFloat) -> any AnnotationProtocol {
        var copy = annotation
        copy.frame = copy.frame.offsetBy(dx: dx, dy: dy)

        if var arrow = copy as? ArrowAnnotation {
            arrow.startPoint = CGPoint(x: arrow.startPoint.x + dx, y: arrow.startPoint.y + dy)
            arrow.endPoint = CGPoint(x: arrow.endPoint.x + dx, y: arrow.endPoint.y + dy)
            arrow.frame = copy.frame
            return arrow
        }
        if var line = copy as? ShapeAnnotation, line.type == .line {
            if let start = line.startPoint {
                line.startPoint = CGPoint(x: start.x + dx, y: start.y + dy)
            }
            if let end = line.endPoint {
                line.endPoint = CGPoint(x: end.x + dx, y: end.y + dy)
            }
            line.frame = copy.frame
            return line
        }
        if var pen = copy as? PenAnnotation {
            pen.points = pen.points.map { CGPoint(x: $0.x + dx, y: $0.y + dy) }
            pen.frame = copy.frame
            return pen
        }
        return copy
    }
}
