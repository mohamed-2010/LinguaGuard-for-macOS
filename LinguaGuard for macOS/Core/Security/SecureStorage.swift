//
//  SecureStorage.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import Combine

// MARK: - Secure Storage

/// High-level secure storage API combining Keychain and CryptoService
@MainActor
final class SecureStorage: ObservableObject {
    
    // MARK: - Singleton
    
    static let shared = SecureStorage()
    
    // MARK: - Published Properties
    
    @Published private(set) var securityStatus: SecurityStatus = .unknown
    @Published private(set) var isAuthenticated: Bool = false
    
    // MARK: - Properties
    
    private let keychain: KeychainService
    private let crypto: CryptoService
    
    // MARK: - Initialization
    
    init(keychain: KeychainService = .shared, crypto: CryptoService = .shared) {
        self.keychain = keychain
        self.crypto = crypto
        
        // Note: Don't call refreshSecurityStatus here to avoid
        // "Publishing changes from within view updates" warning.
        // It will be called explicitly from the App's onAppear.
    }
    
    // MARK: - Token Management
    
    /// Save an authentication token securely (encrypted + keychain)
    /// - Parameter token: The auth token to save
    func saveToken(_ token: AuthToken) async throws {
        // Encrypt the token
        let encryptedData = try crypto.encrypt(token)
        
        // Store in keychain
        try keychain.save(encryptedData, forAccount: KeychainAccount.authToken)
        
        isAuthenticated = true
        await refreshSecurityStatus()
    }
    
    /// Retrieve the stored authentication token
    /// - Returns: The decrypted auth token, or nil if not found
    func getToken() async throws -> AuthToken? {
        guard let encryptedData: Data = try keychain.retrieve(forAccount: KeychainAccount.authToken) else {
            return nil
        }
        
        let token: AuthToken = try crypto.decrypt(encryptedData)
        
        // Check if token is expired
        if token.isExpired {
            try? await deleteToken()
            return nil
        }
        
        return token
    }
    
    /// Delete the stored token
    func deleteToken() async throws {
        try keychain.delete(forAccount: KeychainAccount.authToken)
        isAuthenticated = false
        await refreshSecurityStatus()
    }
    
    /// Check if a valid token exists
    func hasValidToken() async -> Bool {
        do {
            if let token = try await getToken() {
                return !token.isExpired
            }
            return false
        } catch {
            return false
        }
    }
    
    // MARK: - License Management
    
    /// Save a license securely
    /// - Parameter license: The license to save
    func saveLicense(_ license: License) throws {
        let encryptedData = try crypto.encrypt(license)
        try keychain.save(encryptedData, forAccount: KeychainAccount.license)
    }
    
    /// Retrieve the stored license
    /// - Returns: The decrypted license, or nil if not found
    func getLicense() throws -> License? {
        guard let encryptedData: Data = try keychain.retrieve(forAccount: KeychainAccount.license) else {
            return nil
        }
        
        return try crypto.decrypt(encryptedData)
    }
    
    /// Delete the stored license
    func deleteLicense() throws {
        try keychain.delete(forAccount: KeychainAccount.license)
    }
    
    /// Validate the current license
    /// - Returns: True if a valid license exists
    func validateLicense() -> Bool {
        do {
            if let license = try getLicense() {
                return license.isValid
            }
            return false
        } catch {
            return false
        }
    }
    
    // MARK: - Device ID
    
    /// Get or generate a unique device ID
    /// - Returns: The device ID
    func getOrCreateDeviceId() throws -> String {
        // Try to retrieve existing ID
        if let existingId: String = try keychain.retrieve(forAccount: KeychainAccount.deviceId) {
            return existingId
        }
        
        // Generate new ID
        let deviceId = generateDeviceId()
        try keychain.save(deviceId, forAccount: KeychainAccount.deviceId)
        
        return deviceId
    }
    
    /// Generate a unique device identifier
    private func generateDeviceId() -> String {
        // Combine hardware info with UUID for uniqueness
        let uuid = UUID().uuidString
        let timestamp = Date().timeIntervalSince1970
        let combined = "\(uuid)-\(timestamp)"
        
        return crypto.sha256Hash(combined)
    }
    
    // MARK: - Generic Secure Storage
    
    /// Store any Codable object securely
    /// - Parameters:
    ///   - object: The object to store
    ///   - key: Unique identifier for the object
    func store<T: Codable>(_ object: T, forKey key: String) throws {
        let encryptedData = try crypto.encrypt(object)
        try keychain.save(encryptedData, forAccount: key)
    }
    
    /// Retrieve a securely stored object
    /// - Parameter key: Unique identifier for the object
    /// - Returns: The decrypted object, or nil if not found
    func retrieve<T: Codable>(forKey key: String) throws -> T? {
        guard let encryptedData: Data = try keychain.retrieve(forAccount: key) else {
            return nil
        }
        
        return try crypto.decrypt(encryptedData)
    }
    
    /// Delete a securely stored object
    /// - Parameter key: Unique identifier for the object
    func delete(forKey key: String) throws {
        try keychain.delete(forAccount: key)
    }
    
    // MARK: - Secure Logout
    
    /// Perform a complete secure logout
    /// - Wipes all secure data
    /// - Clears encryption keys
    /// - Resets authentication state
    func secureLogout() async {
        do {
            // Wipe all keychain data for this app
            try keychain.wipeAll()
            
            // Reset state
            isAuthenticated = false
            await refreshSecurityStatus()
            
            // Clear any in-memory sensitive data
            // (Additional cleanup would go here)
            
        } catch {
            // Log error but continue logout
            print("⚠️ Secure logout warning: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Security Status
    
    /// Refresh and update the security status
    func refreshSecurityStatus() async {
        let isKeychainAccessible = keychain.isAccessible()
        let isEncryptionEnabled = crypto.isEncryptionAvailable()
        let isSessionValid = await hasValidToken()
        
        securityStatus = SecurityStatus(
            isKeychainAccessible: isKeychainAccessible,
            isEncryptionEnabled: isEncryptionEnabled,
            isSessionValid: isSessionValid,
            lastSecurityCheck: Date()
        )
        
        isAuthenticated = isSessionValid
    }
    
    /// Perform a complete security check
    /// - Returns: The current security status
    func performSecurityCheck() async -> SecurityStatus {
        await refreshSecurityStatus()
        return securityStatus
    }
}
