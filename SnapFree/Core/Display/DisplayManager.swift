//
//  DisplayManager.swift
//  SnapFree
//
//  Phase 1: Foundation - Multi-Display Support
//

import AppKit
import ScreenCaptureKit

class DisplayManager: ObservableObject {
    static let shared = DisplayManager()
    
    @Published var displays: [SCDisplay] = []
    @Published var windows: [SCWindow] = []
    
    private init() {}
    
    /// Refresh the list of available displays and windows
    @MainActor
    func refreshContent() async throws {
        let content = try await SCShareableContent.excludingDesktopWindows(
            false,
            onScreenWindowsOnly: true
        )
        
        self.displays = content.displays
        self.windows = content.windows
        
        print("🖥️ Found \(displays.count) displays, \(windows.count) windows")
    }
    
    /// Get the main display
    var mainDisplay: SCDisplay? {
        displays.first { $0.displayID == CGMainDisplayID() }
    }
    
    /// Get display at mouse cursor location.
    ///
    /// `NSEvent.mouseLocation` and `NSScreen.frame` both use AppKit's global
    /// bottom-left coordinate space, while `SCDisplay.frame` uses a top-left
    /// origin. Match the screen first, then map its display ID to SCDisplay.
    func displayAtMouseLocation() -> SCDisplay? {
        let mouseLocation = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) }) else {
            return mainDisplay
        }
        return display(withID: screen.displayID) ?? mainDisplay
    }

    /// Find a ScreenCaptureKit display by its Core Graphics display ID.
    func display(withID displayID: CGDirectDisplayID) -> SCDisplay? {
        displays.first { $0.displayID == displayID }
    }

    /// Native backing scale for a ScreenCaptureKit display.
    func backingScale(for display: SCDisplay) -> CGFloat {
        backingScale(forDisplayID: display.displayID)
    }

    func backingScale(forDisplayID displayID: CGDirectDisplayID) -> CGFloat {
        NSScreen.screens.first { $0.displayID == displayID }?.backingScaleFactor
            ?? NSScreen.main?.backingScaleFactor
            ?? 2
    }
    
    /// Get windows belonging to a specific app
    func windowsForApp(named appName: String) -> [SCWindow] {
        windows.filter { $0.owningApplication?.applicationName == appName }
    }
    
    /// Get windows excluding the current app
    var otherWindows: [SCWindow] {
        windows.filter { 
            $0.owningApplication?.bundleIdentifier != Bundle.main.bundleIdentifier 
        }
    }
}

// MARK: - Screen Geometry

extension NSScreen {
    /// Core Graphics display ID for this screen.
    var displayID: CGDirectDisplayID {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID)
            ?? CGMainDisplayID()
    }
}

enum DisplayGeometry {
    /// Convert a ScreenCaptureKit/Quartz global rect (top-left origin on the
    /// primary display) into AppKit's global coordinate space (bottom-left).
    static func appKitRect(fromScreenCaptureKit rect: CGRect) -> CGRect {
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        return CGRect(
            x: rect.origin.x,
            y: primaryHeight - rect.maxY,
            width: rect.width,
            height: rect.height
        )
    }
}
