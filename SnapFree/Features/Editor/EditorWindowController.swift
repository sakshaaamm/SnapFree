//
//  EditorWindowController.swift
//  SnapFree
//
//  Hosts the SwiftUI annotation editor in a standalone window.
//

import AppKit
import SwiftUI

@MainActor
final class EditorWindowController: NSWindowController {
    
    private let canvasModel: AnnotationCanvasModel

    init(capture: CaptureItem) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 900, height: 650),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "SnapFree Editor"
        window.isReleasedWhenClosed = false
        window.center()
        
        let model = AnnotationCanvasModel(image: capture.image)
        self.canvasModel = model

        super.init(window: window)
        window.delegate = self
        
        let root = EditorView(capture: capture, canvasModel: model) { [weak self] in
            // onClose: dismiss the editor window. The window delegate asks for
            // confirmation if there are unsaved annotations.
            self?.close()
        }
        window.contentView = NSHostingView(rootView: root)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func show() {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

extension EditorWindowController: NSWindowDelegate {
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard canvasModel.hasUnsavedChanges else {
            return true
        }

        let alert = NSAlert()
        alert.messageText = "Discard unsaved annotations?"
        alert.informativeText = "Your edits have not been saved or copied."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Discard Changes")
        alert.addButton(withTitle: "Cancel")
        return alert.runModal() == .alertFirstButtonReturn
    }
}
