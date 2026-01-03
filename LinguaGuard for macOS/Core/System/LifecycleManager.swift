//
//  LifecycleManager.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import AppKit
import Combine

// MARK: - App State

/// Application state
enum AppState: String {
    case launching
    case active
    case inactive
    case background
    case terminating
}

// MARK: - Lifecycle Manager

/// Manages application lifecycle events
@MainActor
final class LifecycleManager: ObservableObject {
    
    // MARK: - Singleton
    
    static let shared = LifecycleManager()
    
    // MARK: - Published Properties
    
    @Published private(set) var appState: AppState = .launching
    @Published private(set) var lastActiveDate: Date?
    @Published private(set) var sessionStartDate: Date = Date()
    
    // MARK: - Properties
    
    private var cancellables = Set<AnyCancellable>()
    private let secureStorage: SecureStorage
    
    // MARK: - Initialization
    
    init(secureStorage: SecureStorage = .shared) {
        self.secureStorage = secureStorage
        setupNotifications()
    }
    
    // MARK: - Setup
    
    private func setupNotifications() {
        // App did become active
        NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.handleBecomeActive()
            }
            .store(in: &cancellables)
        
        // App will resign active
        NotificationCenter.default.publisher(for: NSApplication.willResignActiveNotification)
            .sink { [weak self] _ in
                self?.handleResignActive()
            }
            .store(in: &cancellables)
        
        // App will terminate
        NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)
            .sink { [weak self] _ in
                self?.handleWillTerminate()
            }
            .store(in: &cancellables)
        
        // App did finish launching
        NotificationCenter.default.publisher(for: NSApplication.didFinishLaunchingNotification)
            .sink { [weak self] _ in
                self?.handleDidFinishLaunching()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Lifecycle Handlers
    
    private func handleDidFinishLaunching() {
        appState = .active
        sessionStartDate = Date()
        
        Task {
            await performStartupSecurityCheck()
        }
    }
    
    private func handleBecomeActive() {
        appState = .active
        lastActiveDate = Date()
        
        Task {
            await secureStorage.refreshSecurityStatus()
        }
    }
    
    private func handleResignActive() {
        appState = .inactive
        lastActiveDate = Date()
    }
    
    private func handleWillTerminate() {
        appState = .terminating
        performSecureCleanup()
    }
    
    // MARK: - Security
    
    /// Perform security check on startup
    private func performStartupSecurityCheck() async {
        let status = await secureStorage.performSecurityCheck()
        
        if !status.isHealthy {
            print("⚠️ Security check warning: \(status.statusMessage)")
        }
    }
    
    /// Perform secure cleanup before termination
    private func performSecureCleanup() {
        // Clear any sensitive in-memory data
        // Note: Keychain data persists across launches
        
        // Cancel any pending network requests
        URLSession.shared.invalidateAndCancel()
    }
    
    // MARK: - Session Info
    
    /// Get current session duration
    var sessionDuration: TimeInterval {
        Date().timeIntervalSince(sessionStartDate)
    }
    
    /// Get formatted session duration
    var formattedSessionDuration: String {
        let duration = sessionDuration
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    // MARK: - App Info
    
    /// Get app version info
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    /// Get app build number
    var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    
    /// Get full version string
    var fullVersionString: String {
        "\(appVersion) (\(buildNumber))"
    }
}
