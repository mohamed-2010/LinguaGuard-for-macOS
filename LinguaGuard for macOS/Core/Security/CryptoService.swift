//
//  CryptoService.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import CryptoKit

// MARK: - Crypto Error

/// Errors that can occur during cryptographic operations
enum CryptoError: LocalizedError {
    case keyGenerationFailed
    case encryptionFailed
    case decryptionFailed
    case invalidData
    case keyNotFound
    case sealedBoxCorrupted
    
    var errorDescription: String? {
        switch self {
        case .keyGenerationFailed:
            return "Failed to generate encryption key."
        case .encryptionFailed:
            return "Failed to encrypt data."
        case .decryptionFailed:
            return "Failed to decrypt data."
        case .invalidData:
            return "The provided data is invalid."
        case .keyNotFound:
            return "Encryption key not found in storage."
        case .sealedBoxCorrupted:
            return "The encrypted data has been corrupted."
        }
    }
}

// MARK: - Crypto Service

/// CryptoKit-based encryption/decryption service using AES-GCM
final class CryptoService: Sendable {
    
    // MARK: - Singleton
    
    static let shared = CryptoService()
    
    // MARK: - Properties
    
    private let keychain: KeychainService
    
    // MARK: - Initialization
    
    init(keychain: KeychainService = .shared) {
        self.keychain = keychain
    }
    
    // MARK: - Key Management
    
    /// Get or generate the encryption key
    /// - Returns: The symmetric key for encryption/decryption
    /// - Throws: CryptoError if key management fails
    func getOrCreateKey() throws -> SymmetricKey {
        // Try to retrieve existing key
        if let keyData: Data = try? keychain.retrieve(forAccount: KeychainAccount.encryptionKey) {
            return SymmetricKey(data: keyData)
        }
        
        // Generate new key
        let key = generateSecureKey()
        
        // Store the key securely
        let keyData = key.withUnsafeBytes { Data($0) }
        try keychain.save(keyData, forAccount: KeychainAccount.encryptionKey)
        
        return key
    }
    
    /// Generate a new secure encryption key
    /// - Returns: A new 256-bit AES key
    func generateSecureKey() -> SymmetricKey {
        SymmetricKey(size: .bits256)
    }
    
    /// Delete the stored encryption key (useful for secure logout)
    func deleteKey() throws {
        try keychain.delete(forAccount: KeychainAccount.encryptionKey)
    }
    
    // MARK: - Encryption
    
    /// Encrypt data using AES-GCM
    /// - Parameter data: The data to encrypt
    /// - Returns: The encrypted data (nonce + ciphertext + tag)
    /// - Throws: CryptoError if encryption fails
    func encrypt(_ data: Data) throws -> Data {
        let key = try getOrCreateKey()
        
        do {
            let sealedBox = try AES.GCM.seal(data, using: key)
            
            guard let combined = sealedBox.combined else {
                throw CryptoError.encryptionFailed
            }
            
            return combined
        } catch let error as CryptoError {
            throw error
        } catch {
            throw CryptoError.encryptionFailed
        }
    }
    
    /// Encrypt a string
    /// - Parameter string: The string to encrypt
    /// - Returns: The encrypted data
    /// - Throws: CryptoError if encryption fails
    func encrypt(_ string: String) throws -> Data {
        guard let data = string.data(using: .utf8) else {
            throw CryptoError.invalidData
        }
        return try encrypt(data)
    }
    
    /// Encrypt a Codable object
    /// - Parameter object: The object to encrypt
    /// - Returns: The encrypted data
    /// - Throws: CryptoError if encryption fails
    func encrypt<T: Encodable>(_ object: T) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        guard let data = try? encoder.encode(object) else {
            throw CryptoError.invalidData
        }
        
        return try encrypt(data)
    }
    
    // MARK: - Decryption
    
    /// Decrypt data using AES-GCM
    /// - Parameter encryptedData: The encrypted data (nonce + ciphertext + tag)
    /// - Returns: The decrypted data
    /// - Throws: CryptoError if decryption fails
    func decrypt(_ encryptedData: Data) throws -> Data {
        let key = try getOrCreateKey()
        
        do {
            let sealedBox = try AES.GCM.SealedBox(combined: encryptedData)
            return try AES.GCM.open(sealedBox, using: key)
        } catch {
            throw CryptoError.decryptionFailed
        }
    }
    
    /// Decrypt data to a string
    /// - Parameter encryptedData: The encrypted data
    /// - Returns: The decrypted string
    /// - Throws: CryptoError if decryption fails
    func decryptToString(_ encryptedData: Data) throws -> String {
        let data = try decrypt(encryptedData)
        
        guard let string = String(data: data, encoding: .utf8) else {
            throw CryptoError.invalidData
        }
        
        return string
    }
    
    /// Decrypt data to a Codable object
    /// - Parameter encryptedData: The encrypted data
    /// - Returns: The decrypted object
    /// - Throws: CryptoError if decryption fails
    func decrypt<T: Decodable>(_ encryptedData: Data) throws -> T {
        let data = try decrypt(encryptedData)
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        guard let object = try? decoder.decode(T.self, from: data) else {
            throw CryptoError.invalidData
        }
        
        return object
    }
    
    // MARK: - Hashing
    
    /// Generate a SHA-256 hash of data
    /// - Parameter data: The data to hash
    /// - Returns: The hash as a hex string
    func sha256Hash(_ data: Data) -> String {
        let digest = SHA256.hash(data: data)
        return digest.compactMap { String(format: "%02x", $0) }.joined()
    }
    
    /// Generate a SHA-256 hash of a string
    /// - Parameter string: The string to hash
    /// - Returns: The hash as a hex string
    func sha256Hash(_ string: String) -> String {
        guard let data = string.data(using: .utf8) else {
            return ""
        }
        return sha256Hash(data)
    }
    
    // MARK: - Verification
    
    /// Check if encryption is available and working
    /// - Returns: True if encryption/decryption works correctly
    func isEncryptionAvailable() -> Bool {
        let testData = "LinguaGuard Security Test".data(using: .utf8)!
        
        do {
            let encrypted = try encrypt(testData)
            let decrypted = try decrypt(encrypted)
            return testData == decrypted
        } catch {
            return false
        }
    }
}
