//
//  WindowHighlightOverlayView.swift
//  SnapFree
//
//  Phase 1: Foundation - Window Selection UI
//

import AppKit
import ScreenCaptureKit

class WindowHighlightOverlayView: NSView {
    
    // The screen this overlay covers (used for coordinate conversion)
    let screen: NSScreen

    // Currently highlighted window
    private var highlightedWindow: SCWindow?
    private var highlightedRect: NSRect = .zero
    
    // Visual properties
    private let highlightColor = NSColor.systemBlue.withAlphaComponent(0.2)
    private let borderColor = NSColor.systemBlue
    private let borderWidth: CGFloat = 3
    
    // MARK: - Initialization
    
    init(frame frameRect: NSRect, screen: NSScreen) {
        self.screen = screen
        super.init(frame: frameRect)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
    }
    
    // MARK: - Drawing
    
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Draw transparent overlay
        NSColor.black.withAlphaComponent(0.1).setFill()
        bounds.fill()
        
        // Draw highlight around selected window
        if !highlightedRect.isEmpty {
            // Clear highlight area
            context.setBlendMode(.destinationOut)
            highlightColor.setFill()
            highlightedRect.fill()
            context.setBlendMode(.normal)
            
            // Draw border
            borderColor.setStroke()
            let borderPath = NSBezierPath(rect: highlightedRect)
            borderPath.lineWidth = borderWidth
            borderPath.stroke()
            
            // Draw window name
            if let window = highlightedWindow {
                drawWindowName(window, in: highlightedRect)
            }
        }
    }
    
    private func drawWindowName(_ window: SCWindow, in rect: NSRect) {
        let appName = window.owningApplication?.applicationName ?? "Unknown"
        let title = window.title ?? ""
        let text = title.isEmpty ? appName : "\(appName) - \(title)"
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor.white
        ]
        
        let textSize = text.size(withAttributes: attributes)
        let textOrigin = NSPoint(
            x: rect.minX + 8,
            y: rect.minY + 8
        )
        
        // Draw background
        let bgRect = NSRect(
            x: textOrigin.x - 4,
            y: textOrigin.y - 2,
            width: textSize.width + 8,
            height: textSize.height + 4
        )
        NSColor.darkGray.withAlphaComponent(0.8).setFill()
        bgRect.fill()
        
        // Draw text
        text.draw(at: textOrigin, withAttributes: attributes)
    }
    
    // MARK: - Mouse Events
    
    override func mouseMoved(with event: NSEvent) {
        // NSEvent.mouseLocation is already in AppKit's global bottom-left
        // coordinate space, which is what window hit-testing needs.
        let mouseLocation = NSEvent.mouseLocation
        
        if let window = findWindowAt(mouseLocation) {
            highlightedWindow = window
            highlightedRect = localRect(for: window)
        } else {
            highlightedWindow = nil
            highlightedRect = .zero
        }
        needsDisplay = true
    }
    
    override func mouseDown(with event: NSEvent) {
        if let window = highlightedWindow {
            Task { @MainActor in
                SelectionOverlayManager.shared.confirmWindowSelection(window)
            }
        } else {
            Task { @MainActor in
                SelectionOverlayManager.shared.cancelWindowSelection()
            }
        }
    }
    
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { // Escape key
            Task { @MainActor in
                SelectionOverlayManager.shared.cancelWindowSelection()
            }
        }
    }
    
    // MARK: - Helpers
    
    private func findWindowAt(_ point: NSPoint) -> SCWindow? {
        // SCWindow.frame uses a global top-left origin. Convert each candidate
        // into AppKit's space before hit-testing.
        DisplayManager.shared.otherWindows.first { window in
            DisplayGeometry.appKitRect(fromScreenCaptureKit: window.frame).contains(point)
        }
    }

    /// Convert a window's global ScreenCaptureKit frame into this overlay's
    /// screen-local, bottom-left coordinate space for drawing.
    private func localRect(for window: SCWindow) -> NSRect {
        let globalRect = DisplayGeometry.appKitRect(fromScreenCaptureKit: window.frame)
        return globalRect.offsetBy(dx: -screen.frame.minX, dy: -screen.frame.minY)
    }
    
    // MARK: - Hit Testing
    
    override var acceptsFirstResponder: Bool { true }
    override var canBecomeKeyView: Bool { true }
    
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        
        // Start tracking mouse movements
        let options: NSTrackingArea.Options = [
            .mouseMoved,
            .activeAlways,
            .inVisibleRect
        ]
        let trackingArea = NSTrackingArea(rect: bounds, options: options, owner: self, userInfo: nil)
        addTrackingArea(trackingArea)
    }
}
