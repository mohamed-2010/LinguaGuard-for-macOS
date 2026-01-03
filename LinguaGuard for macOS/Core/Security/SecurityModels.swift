//
//  SecurityModels.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation

// MARK: - Auth Token

/// Represents an authentication token with expiration tracking
struct AuthToken: Codable, Equatable {
    let accessToken: String
    let refreshToken: String?
    let expiresAt: Date
    let tokenType: String
    
    init(accessToken: String, refreshToken: String? = nil, expiresAt: Date, tokenType: String = "Bearer") {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
        self.tokenType = tokenType
    }
    
    /// Check if the token is expired
    var isExpired: Bool {
        Date() >= expiresAt
    }
    
    /// Check if the token will expire soon (within 5 minutes)
    var willExpireSoon: Bool {
        let fiveMinutesFromNow = Date().addingTimeInterval(5 * 60)
        return fiveMinutesFromNow >= expiresAt
    }
}

// MARK: - License

/// Represents a software license with validation
struct License: Codable, Equatable {
    let key: String
    let email: String
    let expiresAt: Date?
    let features: [String]
    let status: LicenseStatus
    
    enum LicenseStatus: String, Codable {
        case valid
        case expired
        case revoked
        case trial
    }
    
    /// Check if the license is currently valid
    var isValid: Bool {
        guard status == .valid || status == .trial else { return false }
        if let expiresAt {
            return Date() < expiresAt
        }
        return true
    }
}

// MARK: - Security Status

/// Current security state of the application
struct SecurityStatus: Equatable {
    let isKeychainAccessible: Bool
    let isEncryptionEnabled: Bool
    let isSessionValid: Bool
    let lastSecurityCheck: Date
    
    /// Overall security is healthy when all checks pass
    var isHealthy: Bool {
        isKeychainAccessible && isEncryptionEnabled && isSessionValid
    }
    
    /// Human-readable status message
    var statusMessage: String {
        if isHealthy {
            return "All security features are active"
        }
        var issues: [String] = []
        if !isKeychainAccessible { issues.append("Keychain unavailable") }
        if !isEncryptionEnabled { issues.append("Encryption disabled") }
        if !isSessionValid { issues.append("Session invalid") }
        return issues.joined(separator: ", ")
    }
    
    static var unknown: SecurityStatus {
        SecurityStatus(
            isKeychainAccessible: false,
            isEncryptionEnabled: false,
            isSessionValid: false,
            lastSecurityCheck: Date()
        )
    }
}

// MARK: - Secure Data Wrapper

/// Generic wrapper for securely storing any Codable data
struct SecureDataWrapper<T: Codable>: Codable {
    let data: T
    let createdAt: Date
    let modifiedAt: Date
    
    init(data: T) {
        self.data = data
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
}

// MARK: - Keychain Configuration

/// Configuration for Keychain access
struct KeychainConfiguration {
    let service: String
    let accessGroup: String?
    let accessibility: KeychainAccessibility
    
    init(
        service: String = Bundle.main.bundleIdentifier ?? "com.linguaguard.macos",
        accessGroup: String? = nil,
        accessibility: KeychainAccessibility = .whenUnlockedThisDeviceOnly
    ) {
        self.service = service
        self.accessGroup = accessGroup
        self.accessibility = accessibility
    }
    
    static let `default` = KeychainConfiguration()
}

/// Keychain accessibility options
enum KeychainAccessibility {
    case whenUnlocked
    case whenUnlockedThisDeviceOnly
    case afterFirstUnlock
    case afterFirstUnlockThisDeviceOnly
    
    var secAccessibility: CFString {
        switch self {
        case .whenUnlocked:
            return kSecAttrAccessibleWhenUnlocked
        case .whenUnlockedThisDeviceOnly:
            return kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        case .afterFirstUnlock:
            return kSecAttrAccessibleAfterFirstUnlock
        case .afterFirstUnlockThisDeviceOnly:
            return kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        }
    }
}
