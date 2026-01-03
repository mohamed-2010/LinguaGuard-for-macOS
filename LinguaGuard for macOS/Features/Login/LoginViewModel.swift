//
//  LoginViewModel.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import Combine

// MARK: - Login State

enum LoginState: Equatable {
    case idle
    case loading
    case success
    case error(String)
}

// MARK: - Login View Model

@MainActor
final class LoginViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var rememberMe: Bool = true
    @Published private(set) var state: LoginState = .idle
    @Published private(set) var isPasswordVisible: Bool = false
    
    // MARK: - Properties
    
    private let apiClient: APIClient
    private let secureStorage: SecureStorage
    
    // MARK: - Computed Properties
    
    var isValid: Bool {
        !email.isBlank && !password.isBlank && email.contains("@")
    }
    
    var isLoading: Bool {
        state == .loading
    }
    
    var errorMessage: String? {
        if case .error(let message) = state {
            return message
        }
        return nil
    }
    
    // MARK: - Initialization
    
    init(apiClient: APIClient = .shared, secureStorage: SecureStorage = .shared) {
        self.apiClient = apiClient
        self.secureStorage = secureStorage
    }
    
    // MARK: - Actions
    
    /// Perform login
    func login() async {
        guard isValid else {
            state = .error("Please enter a valid email and password.")
            return
        }
        
        state = .loading
        
        do {
            // Perform login
            _ = try await apiClient.login(email: email, password: password)
            
            // Clear sensitive data from memory
            password = ""
            
            state = .success
            
        } catch let error as APIError {
            state = .error(error.localizedDescription)
        } catch {
            state = .error("An unexpected error occurred. Please try again.")
        }
    }
    
    /// Toggle password visibility
    func togglePasswordVisibility() {
        isPasswordVisible.toggle()
    }
    
    /// Clear error state
    func clearError() {
        if case .error = state {
            state = .idle
        }
    }
    
    /// Reset form
    func reset() {
        email = ""
        password = ""
        state = .idle
        isPasswordVisible = false
    }
}
