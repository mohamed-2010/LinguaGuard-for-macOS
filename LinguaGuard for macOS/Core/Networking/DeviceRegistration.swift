//
//  DeviceRegistration.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import IOKit

// MARK: - Device Registration Service

/// Handles secure device identification and registration
final class DeviceRegistrationService: Sendable {
    
    // MARK: - Singleton
    
    static let shared = DeviceRegistrationService()
    
    // MARK: - Properties
    
    private let keychain: KeychainService
    private let crypto: CryptoService
    
    // MARK: - Initialization
    
    init(keychain: KeychainService = .shared, crypto: CryptoService = .shared) {
        self.keychain = keychain
        self.crypto = crypto
    }
    
    // MARK: - Device ID
    
    /// Get or generate a unique device identifier
    /// - Returns: The device ID
    func getOrCreateDeviceId() throws -> String {
        // Try to retrieve existing ID
        if let existingId: String = try keychain.retrieve(forAccount: KeychainAccount.deviceId) {
            return existingId
        }
        
        // Generate new ID based on hardware + UUID
        let deviceId = generateSecureDeviceId()
        try keychain.save(deviceId, forAccount: KeychainAccount.deviceId)
        
        return deviceId
    }
    
    /// Get the current device ID if it exists
    func getDeviceId() throws -> String? {
        try keychain.retrieve(forAccount: KeychainAccount.deviceId)
    }
    
    /// Reset the device ID (useful for testing or re-registration)
    func resetDeviceId() throws {
        try keychain.delete(forAccount: KeychainAccount.deviceId)
    }
    
    // MARK: - Device Info
    
    /// Get current device information
    func getDeviceInfo() throws -> DeviceInfo {
        let deviceId = try getOrCreateDeviceId()
        let osVersion = ProcessInfo.processInfo.operatingSystemVersionString
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let deviceName = Host.current().localizedName ?? "Mac"
        
        return DeviceInfo(
            deviceId: deviceId,
            deviceName: deviceName,
            osVersion: osVersion,
            appVersion: appVersion,
            registeredAt: nil
        )
    }
    
    /// Create a device registration request
    func createRegistrationRequest() throws -> DeviceRegistrationRequest {
        let deviceInfo = try getDeviceInfo()
        
        return DeviceRegistrationRequest(
            deviceId: deviceInfo.deviceId,
            deviceName: deviceInfo.deviceName,
            osVersion: deviceInfo.osVersion,
            appVersion: deviceInfo.appVersion,
            timestamp: Date()
        )
    }
    
    // MARK: - Private Methods
    
    /// Generate a secure device identifier
    private func generateSecureDeviceId() -> String {
        // Combine multiple sources for a unique ID
        var components: [String] = []
        
        // 1. Hardware UUID from IOKit (if available)
        if let hardwareUUID = getHardwareUUID() {
            components.append(hardwareUUID)
        }
        
        // 2. Random UUID for additional entropy
        components.append(UUID().uuidString)
        
        // 3. Timestamp for uniqueness
        components.append(String(Date().timeIntervalSince1970))
        
        // Combine and hash for consistent length
        let combined = components.joined(separator: "-")
        return crypto.sha256Hash(combined)
    }
    
    /// Get the hardware UUID from IOKit
    private func getHardwareUUID() -> String? {
        let matchingDict = IOServiceMatching("IOPlatformExpertDevice")
        let platformExpert = IOServiceGetMatchingService(kIOMainPortDefault, matchingDict)
        
        defer { IOObjectRelease(platformExpert) }
        
        guard platformExpert != 0 else { return nil }
        
        guard let serialNumberAsCFString = IORegistryEntryCreateCFProperty(
            platformExpert,
            kIOPlatformUUIDKey as CFString,
            kCFAllocatorDefault,
            0
        )?.takeUnretainedValue() as? String else {
            return nil
        }
        
        return serialNumberAsCFString
    }
}

// MARK: - Device Name Helper

extension DeviceRegistrationService {
    
    /// Get a friendly device name
    var friendlyDeviceName: String {
        // Try to get the computer name
        if let computerName = Host.current().localizedName {
            return computerName
        }
        
        // Fall back to model name
        return getMacModelName() ?? "Mac"
    }
    
    /// Get the Mac model name
    private func getMacModelName() -> String? {
        var size = 0
        sysctlbyname("hw.model", nil, &size, nil, 0)
        
        var model = [CChar](repeating: 0, count: size)
        sysctlbyname("hw.model", &model, &size, nil, 0)
        
        return String(cString: model)
    }
}
