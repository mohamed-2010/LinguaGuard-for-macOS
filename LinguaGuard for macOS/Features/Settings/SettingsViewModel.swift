//
//  SettingsViewModel.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Settings View Model

@MainActor
final class SettingsViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    // Language Settings
    @AppStorage("enableAutoCorrect") var enableAutoCorrect: Bool = true {
        didSet { applyLanguageSettings() }
    }
    @AppStorage("enableLanguageDetection") var enableLanguageDetection: Bool = true {
        didSet { applyLanguageSettings() }
    }
    @AppStorage("autoCorrectDelay") var autoCorrectDelay: Double = 0.3 {
        didSet { applyLanguageSettings() }
    }
    @AppStorage("showConfidenceScore") var showConfidenceScore: Bool = true
    
    // Security Settings
    @AppStorage("autoLockEnabled") var autoLockEnabled: Bool = false
    @AppStorage("autoLockTimeout") var autoLockTimeout: Int = 5 // minutes
    @AppStorage("clearDataOnLogout") var clearDataOnLogout: Bool = true
    
    // Appearance Settings
    @AppStorage("showInMenuBar") var showInMenuBar: Bool = false
    @AppStorage("startAtLogin") var startAtLogin: Bool = false
    
    // MARK: - Properties
    
    private let secureStorage: SecureStorage
    private let lifecycleManager: LifecycleManager
    private let textProcessor: TextProcessor
    
    // MARK: - Computed Properties
    
    var appVersion: String {
        lifecycleManager.fullVersionString
    }
    
    var sessionDuration: String {
        lifecycleManager.formattedSessionDuration
    }
    
    // MARK: - Initialization
    
    init(
        secureStorage: SecureStorage = .shared,
        lifecycleManager: LifecycleManager = .shared,
        textProcessor: TextProcessor = .shared
    ) {
        self.secureStorage = secureStorage
        self.lifecycleManager = lifecycleManager
        self.textProcessor = textProcessor
        
        // Apply settings on init
        applyLanguageSettings()
    }
    
    // MARK: - Apply Settings
    
    /// Apply language settings to TextProcessor
    private func applyLanguageSettings() {
        let preferences = LanguagePreferences(
            enableAutoCorrect: enableAutoCorrect,
            enableLanguageDetection: enableLanguageDetection,
            preferredLanguage: nil,
            autoCorrectDelay: autoCorrectDelay
        )
        textProcessor.updatePreferences(preferences)
    }
    
    // MARK: - Actions
    
    /// Logout user
    func logout() async {
        await secureStorage.secureLogout()
    }
    
    /// Clear all data
    func clearAllData() async {
        await secureStorage.secureLogout()
        // Reset all settings to defaults
        enableAutoCorrect = true
        enableLanguageDetection = true
        autoCorrectDelay = 0.3
        showConfidenceScore = true
        autoLockEnabled = false
        autoLockTimeout = 5
        clearDataOnLogout = true
    }
    
    /// Export settings (placeholder)
    func exportSettings() {
        // In production, export settings to file
        print("Exporting settings...")
    }
    
    /// Import settings (placeholder)
    func importSettings() {
        // In production, import settings from file
        print("Importing settings...")
    }
}
