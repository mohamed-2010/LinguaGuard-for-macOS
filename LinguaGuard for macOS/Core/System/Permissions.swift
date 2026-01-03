//
//  Permissions.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import AppKit
import Combine

// MARK: - Permission Type

/// Types of permissions the app may need
enum PermissionType: String, CaseIterable {
    case accessibility = "Accessibility"
    case automation = "Automation"
    case fullDiskAccess = "Full Disk Access"
    case inputMonitoring = "Input Monitoring"
    
    var description: String {
        switch self {
        case .accessibility:
            return "Required for system-wide text processing"
        case .automation:
            return "Required for app automation features"
        case .fullDiskAccess:
            return "Required for accessing all files"
        case .inputMonitoring:
            return "Required for keyboard input monitoring"
        }
    }
    
    var settingsPath: String {
        switch self {
        case .accessibility:
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        case .automation:
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation"
        case .fullDiskAccess:
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
        case .inputMonitoring:
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
        }
    }
}

// MARK: - Permissions Manager

/// Manages permission requests and status
@MainActor
final class PermissionsManager: ObservableObject {
    
    // MARK: - Singleton
    
    static let shared = PermissionsManager()
    
    // MARK: - Published Properties
    
    @Published private(set) var accessibilityGranted: Bool = false
    
    // MARK: - Initialization
    
    init() {
        checkAccessibility()
    }
    
    // MARK: - Accessibility
    
    /// Check if accessibility permission is granted
    func checkAccessibility() {
        accessibilityGranted = AXIsProcessTrusted()
    }
    
    /// Request accessibility permission
    /// - Parameter prompt: Whether to show the system prompt
    func requestAccessibility(prompt: Bool = true) {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): prompt]
        accessibilityGranted = AXIsProcessTrustedWithOptions(options)
    }
    
    /// Open System Preferences to the accessibility pane
    func openAccessibilitySettings() {
        openSettings(for: .accessibility)
    }
    
    // MARK: - General Settings
    
    /// Open System Preferences to a specific pane
    func openSettings(for permission: PermissionType) {
        if let url = URL(string: permission.settingsPath) {
            NSWorkspace.shared.open(url)
        }
    }
    
    /// Open System Preferences to Security & Privacy
    func openSecurityPreferences() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security") {
            NSWorkspace.shared.open(url)
        }
    }
    
    // MARK: - Status
    
    /// Get overall permission status
    var permissionStatus: PermissionStatus {
        PermissionStatus(
            accessibility: accessibilityGranted,
            timestamp: Date()
        )
    }
}

// MARK: - Permission Status

/// Overall permission status
struct PermissionStatus: Equatable {
    let accessibility: Bool
    let timestamp: Date
    
    var allGranted: Bool {
        accessibility
    }
    
    var description: String {
        if allGranted {
            return "All permissions granted"
        }
        var missing: [String] = []
        if !accessibility { missing.append("Accessibility") }
        return "Missing: \(missing.joined(separator: ", "))"
    }
}
