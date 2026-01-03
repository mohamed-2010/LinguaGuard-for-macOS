//
//  KeychainService.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import Security

// MARK: - Keychain Error

/// Errors that can occur during Keychain operations
enum KeychainError: LocalizedError {
    case itemNotFound
    case duplicateItem
    case invalidData
    case unexpectedStatus(OSStatus)
    case encodingError
    case decodingError
    case accessDenied
    case authenticationRequired
    
    var errorDescription: String? {
        switch self {
        case .itemNotFound:
            return "The requested item was not found in the Keychain."
        case .duplicateItem:
            return "An item with the same identifier already exists."
        case .invalidData:
            return "The data could not be processed."
        case .unexpectedStatus(let status):
            return "Keychain operation failed with status: \(status)"
        case .encodingError:
            return "Failed to encode data for storage."
        case .decodingError:
            return "Failed to decode stored data."
        case .accessDenied:
            return "Access to the Keychain was denied."
        case .authenticationRequired:
            return "User authentication is required to access this item."
        }
    }
}

// MARK: - Keychain Service

/// A secure wrapper around macOS Keychain Services for storing sensitive data
final class KeychainService: Sendable {
    
    // MARK: - Singleton
    
    static let shared = KeychainService()
    
    // MARK: - Properties
    
    private let configuration: KeychainConfiguration
    
    // MARK: - Initialization
    
    init(configuration: KeychainConfiguration = .default) {
        self.configuration = configuration
    }
    
    // MARK: - Public Methods
    
    /// Save a Codable item to the Keychain
    /// - Parameters:
    ///   - item: The item to save
    ///   - account: Unique identifier for the item
    /// - Throws: KeychainError if the operation fails
    func save<T: Codable>(_ item: T, forAccount account: String) throws {
        // Encode the item to JSON data
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        guard let data = try? encoder.encode(item) else {
            throw KeychainError.encodingError
        }
        
        // Build the query
        var query = baseQuery(for: account)
        query[kSecValueData as String] = data
        
        // Try to add the item
        var status = SecItemAdd(query as CFDictionary, nil)
        
        // If item exists, update it
        if status == errSecDuplicateItem {
            let updateQuery = baseQuery(for: account)
            let updateAttributes: [String: Any] = [
                kSecValueData as String: data
            ]
            status = SecItemUpdate(updateQuery as CFDictionary, updateAttributes as CFDictionary)
        }
        
        // Handle any errors
        guard status == errSecSuccess else {
            throw mapOSStatus(status)
        }
    }
    
    /// Retrieve a Codable item from the Keychain
    /// - Parameter account: Unique identifier for the item
    /// - Returns: The decoded item, or nil if not found
    /// - Throws: KeychainError if the operation fails (except for item not found)
    func retrieve<T: Codable>(forAccount account: String) throws -> T? {
        var query = baseQuery(for: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        // Handle not found separately (return nil instead of throwing)
        if status == errSecItemNotFound {
            return nil
        }
        
        guard status == errSecSuccess else {
            throw mapOSStatus(status)
        }
        
        guard let data = result as? Data else {
            throw KeychainError.invalidData
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        guard let item = try? decoder.decode(T.self, from: data) else {
            throw KeychainError.decodingError
        }
        
        return item
    }
    
    /// Delete an item from the Keychain
    /// - Parameter account: Unique identifier for the item
    /// - Throws: KeychainError if the operation fails
    func delete(forAccount account: String) throws {
        let query = baseQuery(for: account)
        let status = SecItemDelete(query as CFDictionary)
        
        // Item not found is not an error for delete
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw mapOSStatus(status)
        }
    }
    
    /// Wipe all items from the Keychain for this service
    /// - Throws: KeychainError if the operation fails
    func wipeAll() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: configuration.service
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        // Item not found is not an error for wipe
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw mapOSStatus(status)
        }
    }
    
    /// Check if an item exists in the Keychain
    /// - Parameter account: Unique identifier for the item
    /// - Returns: True if the item exists
    func exists(forAccount account: String) -> Bool {
        var query = baseQuery(for: account)
        query[kSecReturnData as String] = false
        
        return SecItemCopyMatching(query as CFDictionary, nil) == errSecSuccess
    }
    
    /// Check if the Keychain is accessible
    /// - Returns: True if we can access the Keychain
    func isAccessible() -> Bool {
        // Try to add and immediately delete a test item
        let testAccount = "__keychain_test__"
        let testData = "test".data(using: .utf8)!
        
        var query = baseQuery(for: testAccount)
        query[kSecValueData as String] = testData
        
        // Delete any existing test item first
        SecItemDelete(query as CFDictionary)
        
        // Try to add
        let addStatus = SecItemAdd(query as CFDictionary, nil)
        
        // Clean up
        SecItemDelete(query as CFDictionary)
        
        return addStatus == errSecSuccess || addStatus == errSecDuplicateItem
    }
    
    // MARK: - Private Methods
    
    /// Build the base query dictionary for a given account
    private func baseQuery(for account: String) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: configuration.service,
            kSecAttrAccount as String: account,
            kSecAttrAccessible as String: configuration.accessibility.secAccessibility
        ]
        
        if let accessGroup = configuration.accessGroup {
            query[kSecAttrAccessGroup as String] = accessGroup
        }
        
        return query
    }
    
    /// Map an OSStatus to a KeychainError
    private func mapOSStatus(_ status: OSStatus) -> KeychainError {
        switch status {
        case errSecItemNotFound:
            return .itemNotFound
        case errSecDuplicateItem:
            return .duplicateItem
        case errSecAuthFailed, errSecInteractionNotAllowed:
            return .accessDenied
        case errSecUserCanceled:
            return .authenticationRequired
        default:
            return .unexpectedStatus(status)
        }
    }
}

// MARK: - Keychain Accounts

/// Predefined account identifiers for common data types
enum KeychainAccount {
    static let authToken = "auth_token"
    static let refreshToken = "refresh_token"
    static let license = "license"
    static let deviceId = "device_id"
    static let encryptionKey = "encryption_key"
    static let userCredentials = "user_credentials"
}
