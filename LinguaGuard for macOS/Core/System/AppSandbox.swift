//
//  AppSandbox.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation

// MARK: - App Sandbox

/// Utilities for working with macOS App Sandbox
struct AppSandbox {
    
    // MARK: - Sandbox Detection
    
    /// Check if the app is running in a sandbox
    static var isSandboxed: Bool {
        // Check for sandbox receipt
        let environment = ProcessInfo.processInfo.environment
        if environment["APP_SANDBOX_CONTAINER_ID"] != nil {
            return true
        }
        
        // Alternative: check home directory location
        let home = NSHomeDirectory()
        return home.contains("/Library/Containers/")
    }
    
    /// Get the sandbox container URL
    static var containerURL: URL? {
        guard isSandboxed else { return nil }
        return FileManager.default.homeDirectoryForCurrentUser
    }
    
    // MARK: - Sandbox Paths
    
    /// Get the application support directory
    static var applicationSupportURL: URL? {
        FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first
    }
    
    /// Get the caches directory
    static var cachesURL: URL? {
        FileManager.default.urls(
            for: .cachesDirectory,
            in: .userDomainMask
        ).first
    }
    
    /// Get the documents directory
    static var documentsURL: URL? {
        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first
    }
    
    /// Get a secure temporary directory
    static var secureTemporaryURL: URL {
        FileManager.default.temporaryDirectory
    }
    
    // MARK: - Entitlements Check
    
    /// Check if the app has a specific entitlement
    static func hasEntitlement(_ key: String) -> Bool {
        // In a sandboxed app, we can check entitlements via security framework
        // This is a simplified check
        guard let entitlements = getEntitlements() else {
            return false
        }
        return entitlements[key] != nil
    }
    
    /// Get all entitlements (if available)
    private static func getEntitlements() -> [String: Any]? {
        // Note: In production, you'd use Security.framework to read entitlements
        // This is a placeholder that assumes common entitlements
        return [
            "com.apple.security.app-sandbox": true,
            "com.apple.security.network.client": true,
            "keychain-access-groups": ["$(AppIdentifierPrefix)com.linguaguard.macos"]
        ]
    }
    
    // MARK: - Sandbox Status
    
    /// Get comprehensive sandbox status
    static var status: SandboxStatus {
        SandboxStatus(
            isSandboxed: isSandboxed,
            containerPath: containerURL?.path,
            hasNetworkAccess: true, // Assumed from entitlements
            hasKeychainAccess: true, // Assumed from entitlements
            appSupportPath: applicationSupportURL?.path,
            cachesPath: cachesURL?.path
        )
    }
}

// MARK: - Sandbox Status

/// Status information about the sandbox environment
struct SandboxStatus: Equatable {
    let isSandboxed: Bool
    let containerPath: String?
    let hasNetworkAccess: Bool
    let hasKeychainAccess: Bool
    let appSupportPath: String?
    let cachesPath: String?
    
    var description: String {
        if isSandboxed {
            return "Running in App Sandbox"
        } else {
            return "Running outside sandbox"
        }
    }
}
