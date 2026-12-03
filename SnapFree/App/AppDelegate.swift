//
//  AppDelegate.swift
//  SnapFree
//
//  Phase 1: Foundation - App Lifecycle & Permissions
//

import SwiftUI

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    
    // Capture manager reference (using singleton)
    private var captureManager = CaptureManager.shared
    
    // Persistent menu bar item. Held strongly so it never disappears.
    private var statusBarController: StatusBarController?
    
    // Keep a process-info activity to prevent the system from terminating
    // this background (LSUIElement) app automatically.
    private var terminationAssertion: NSObjectProtocol?
    
    private let permissionOnboardingKey = "hasShownScreenRecordingPermissionOnboarding"

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create the persistent status bar item.
        statusBarController = StatusBarController()
        
        // Prevent automatic/sudden termination that causes the app to be
        // killed and relaunched (which re-triggers the permission prompt).
        ProcessInfo.processInfo.disableAutomaticTermination("SnapFree menu bar app must stay alive")
        ProcessInfo.processInfo.disableSuddenTermination()
        
        // Hold an activity assertion so the app is never considered idle.
        terminationAssertion = ProcessInfo.processInfo.beginActivity(
            options: [.background, .suddenTerminationDisabled, .automaticTerminationDisabled],
            reason: "SnapFree menu bar app must stay alive"
        )
        
        // Check permission status without triggering a prompt. On the very first
        // launch, make the one-time system request so SnapFree appears in the
        // Screen Recording list. On later launches, show written recovery
        // instructions at most once instead of prompting repeatedly.
        Task {
            let hasPermission = await PermissionManager.shared.checkScreenRecordingPermission()
            guard !hasPermission else { return }

            if !PermissionManager.shared.hasRequestedScreenRecordingPermission {
                _ = await PermissionManager.shared.ensureScreenRecordingPermission()
                return
            }

            guard !UserDefaults.standard.bool(forKey: permissionOnboardingKey) else {
                return
            }
            UserDefaults.standard.set(true, forKey: permissionOnboardingKey)
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            PermissionManager.shared.showScreenRecordingPermissionAlert()
        }
        
        // Setup global shortcuts
        ShortcutManager.shared.setCaptureManager(captureManager)
        ShortcutManager.shared.registerAllHotKeys()
        
        print("✅ SnapFree launched - Global shortcuts registered")
    }
    
    // Menu bar apps have no windows; never terminate because of that.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
    
    // MARK: - Permissions
    
    func applicationWillTerminate(_ notification: Notification) {
        // Cleanup - unregister hot keys
        ShortcutManager.shared.unregisterAllHotKeys()
        
        // Release the activity assertion
        if let assertion = terminationAssertion {
            ProcessInfo.processInfo.endActivity(assertion)
            terminationAssertion = nil
        }
    }
}
