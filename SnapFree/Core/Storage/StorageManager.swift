//
//  StorageManager.swift
//  SnapFree
//
//  Phase 1: Foundation - File Storage
//

import AppKit
import UniformTypeIdentifiers

class StorageManager {
    static let shared = StorageManager()
    
    private init() {}
    
    // Default save location. Tests may redirect this to a temporary directory.
    var saveDirectoryOverride: URL?

    var defaultSaveURL: URL {
        if let saveDirectoryOverride {
            return saveDirectoryOverride
        }
        let picturesURL = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first!
        return picturesURL.appendingPathComponent("SnapFree")
    }
    
    // Ensure save directory exists
    func ensureSaveDirectory() throws {
        if !FileManager.default.fileExists(atPath: defaultSaveURL.path) {
            try FileManager.default.createDirectory(at: defaultSaveURL, withIntermediateDirectories: true)
        }
    }
    
    /// Save image to disk
    /// - Parameters:
    ///   - image: The image to save
    ///   - filename: Optional custom filename (without extension)
    ///   - format: Image format (PNG or JPEG)
    /// - Returns: URL of saved file
    @discardableResult
    func saveImage(_ image: NSImage, filename: String? = nil, format: ImageFormat = .png) throws -> URL {
        try ensureSaveDirectory()
        
        let name = filename ?? generateFilename()
        let requestedURL = defaultSaveURL
            .appendingPathComponent(name)
            .appendingPathExtension(format.fileExtension)
        // Auto-generated names have one-second resolution. Avoid replacing a
        // previous capture when two screenshots land in the same second.
        let url = filename == nil ? availableURL(for: requestedURL) : requestedURL
        
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let data = bitmap.representation(using: format.bitmapType, properties: [:]) else {
            throw StorageError.encodingFailed
        }
        
        try data.write(to: url, options: .atomic)
        print("✅ Saved image to: \(url.path)")
        return url
    }
    
    /// Show system save panel and save image
    func saveImageWithPanel(_ image: NSImage) -> URL? {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png, .jpeg]
        panel.nameFieldStringValue = generateFilename()
        panel.directoryURL = defaultSaveURL
        
        guard panel.runModal() == .OK, let url = panel.url else {
            return nil
        }
        
        do {
            try saveImage(image, to: url)
            return url
        } catch {
            print("❌ Failed to save: \(error)")
            let alert = NSAlert()
            alert.messageText = "Couldn’t Save Image"
            alert.informativeText = error.localizedDescription
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
            return nil
        }
    }
    
    func saveImage(_ image: NSImage, to url: URL) throws {
        let type = UTType(filenameExtension: url.pathExtension)
        let format: ImageFormat = type?.conforms(to: .jpeg) == true ? .jpeg : .png
        
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let data = bitmap.representation(using: format.bitmapType, properties: [:]) else {
            throw StorageError.encodingFailed
        }
        
        try data.write(to: url, options: .atomic)
    }

    /// Return a non-existing sibling URL by appending " 2", " 3", … when the
    /// requested filename is already taken.
    private func availableURL(for url: URL) -> URL {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: url.path) else {
            return url
        }

        let directory = url.deletingLastPathComponent()
        let base = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        var counter = 2

        while true {
            let candidate = directory
                .appendingPathComponent("\(base) \(counter)")
                .appendingPathExtension(ext)
            if !fileManager.fileExists(atPath: candidate.path) {
                return candidate
            }
            counter += 1
        }
    }
    
    private func generateFilename() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH.mm.ss"
        return "SnapFree \(formatter.string(from: Date()))"
    }
}

// MARK: - Supporting Types

enum ImageFormat: String, CaseIterable {
    case png
    case jpeg
    
    var fileExtension: String {
        rawValue
    }
    
    var bitmapType: NSBitmapImageRep.FileType {
        switch self {
        case .png: return .png
        case .jpeg: return .jpeg
        }
    }
}

enum StorageError: LocalizedError {
    case encodingFailed
    case writeFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .encodingFailed: return "Failed to encode image data"
        case .writeFailed(let error): return "Failed to write file: \(error.localizedDescription)"
        }
    }
}
