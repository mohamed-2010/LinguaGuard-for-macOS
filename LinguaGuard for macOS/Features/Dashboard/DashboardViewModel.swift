//
//  DashboardViewModel.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import Combine

// MARK: - Dashboard View Model

@MainActor
final class DashboardViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published private(set) var securityStatus: SecurityStatus = .unknown
    @Published private(set) var currentLanguage: DetectedLanguage?
    @Published private(set) var isRefreshing: Bool = false
    @Published var selectedTab: DashboardTab = .textEditor
    
    // MARK: - Properties
    
    private let secureStorage: SecureStorage
    private let textProcessor: TextProcessor
    private let lifecycleManager: LifecycleManager
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    
    var sessionDuration: String {
        lifecycleManager.formattedSessionDuration
    }
    
    var appVersion: String {
        lifecycleManager.fullVersionString
    }
    
    // MARK: - Initialization
    
    init(
        secureStorage: SecureStorage = .shared,
        textProcessor: TextProcessor = .shared,
        lifecycleManager: LifecycleManager = .shared
    ) {
        self.secureStorage = secureStorage
        self.textProcessor = textProcessor
        self.lifecycleManager = lifecycleManager
        
        // Set initial values synchronously
        self.securityStatus = secureStorage.securityStatus
        self.currentLanguage = textProcessor.currentLanguage
        
        // Defer binding setup to avoid publishing during view init
        Task { @MainActor [weak self] in
            self?.setupBindings()
        }
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Observe security status changes
        secureStorage.$securityStatus
            .dropFirst() // Skip initial value (already set)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newStatus in
                self?.securityStatus = newStatus
            }
            .store(in: &cancellables)
        
        // Observe language changes
        textProcessor.$currentLanguage
            .dropFirst() // Skip initial value (already set)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newLanguage in
                self?.currentLanguage = newLanguage
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Actions
    
    /// Refresh security status
    func refreshStatus() async {
        isRefreshing = true
        defer { isRefreshing = false }
        
        await secureStorage.refreshSecurityStatus()
    }
    
    /// Logout user
    func logout() async {
        await secureStorage.secureLogout()
    }
}

// MARK: - Dashboard Tab

enum DashboardTab: String, CaseIterable, Identifiable {
    case textEditor = "Text Editor"
    case security = "Security"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .textEditor: return "text.cursor"
        case .security: return "shield.checkered"
        }
    }
}
