//
//  APIClient.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import Combine

// MARK: - API Client

/// Modern async/await HTTP client with authentication handling
@MainActor
final class APIClient: ObservableObject {
    
    // MARK: - Singleton
    
    static let shared = APIClient()
    
    // MARK: - Published Properties
    
    @Published private(set) var isLoading: Bool = false
    
    // MARK: - Properties
    
    private let session: URLSession
    private let secureStorage: SecureStorage
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    private let maxRetries: Int = 3
    private let useMockResponses: Bool = true // Set to false for real backend
    
    // MARK: - Initialization
    
    init(
        session: URLSession = .shared,
        secureStorage: SecureStorage = .shared
    ) {
        self.session = session
        self.secureStorage = secureStorage
        
        self.decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        self.encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
    }
    
    // MARK: - Public Methods
    
    /// Make an API request and decode the response
    /// - Parameter endpoint: The endpoint to call
    /// - Returns: The decoded response
    /// - Throws: APIError if the request fails
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        // Use mock responses for demo
        if useMockResponses {
            return try await mockRequest(endpoint)
        }
        
        return try await performRequest(endpoint)
    }
    
    /// Make a request without expecting a response body
    /// - Parameter endpoint: The endpoint to call
    func requestVoid(_ endpoint: Endpoint) async throws {
        if useMockResponses {
            // Simulate network delay
            try await Task.sleep(nanoseconds: 500_000_000)
            return
        }
        
        let _: EmptyResponse = try await performRequest(endpoint)
    }
    
    // MARK: - Authentication Methods
    
    /// Login with email and password
    /// - Parameters:
    ///   - email: User email
    ///   - password: User password
    /// - Returns: The login response
    func login(email: String, password: String) async throws -> LoginResponse {
        let deviceService = DeviceRegistrationService.shared
        let deviceInfo = try deviceService.getDeviceInfo()
        
        let endpoint = Endpoints.login(
            email: email,
            password: password,
            deviceId: deviceInfo.deviceId,
            deviceName: deviceInfo.deviceName
        )
        
        let response: LoginResponse = try await request(endpoint)
        
        // Save token securely
        let token = response.toAuthToken()
        try await secureStorage.saveToken(token)
        
        return response
    }
    
    /// Logout the current user
    func logout() async {
        // Try to notify server
        do {
            try await requestVoid(Endpoints.logout)
        } catch {
            print("⚠️ Server logout failed: \(error.localizedDescription)")
        }
        
        // Always clear local data
        await secureStorage.secureLogout()
    }
    
    // MARK: - Private Methods
    
    /// Perform the actual HTTP request
    private func performRequest<T: Decodable>(_ endpoint: Endpoint, retryCount: Int = 0) async throws -> T {
        isLoading = true
        defer { isLoading = false }
        
        // Get auth token if needed
        var authToken: String? = nil
        if endpoint.requiresAuth {
            if let token = try await secureStorage.getToken() {
                authToken = token.accessToken
            }
        }
        
        // Build request
        guard let request = endpoint.urlRequest(authToken: authToken) else {
            throw APIError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            // Handle response status
            switch httpResponse.statusCode {
            case 200...299:
                do {
                    return try decoder.decode(T.self, from: data)
                } catch {
                    throw APIError.decodingError
                }
                
            case 401:
                // Try to refresh token and retry
                if retryCount < maxRetries {
                    if let refreshToken = try await secureStorage.getToken()?.refreshToken {
                        let refreshEndpoint = Endpoints.refreshToken(refreshToken)
                        if let refreshRequest = refreshEndpoint.urlRequest() {
                            let (refreshData, refreshResponse) = try await session.data(for: refreshRequest)
                            
                            if let httpRefresh = refreshResponse as? HTTPURLResponse,
                               httpRefresh.statusCode == 200 {
                                let refreshResult = try decoder.decode(RefreshTokenResponse.self, from: refreshData)
                                let newToken = AuthToken(
                                    accessToken: refreshResult.accessToken,
                                    refreshToken: refreshToken,
                                    expiresAt: Date().addingTimeInterval(TimeInterval(refreshResult.expiresIn))
                                )
                                try await secureStorage.saveToken(newToken)
                                
                                // Retry original request
                                return try await performRequest(endpoint, retryCount: retryCount + 1)
                            }
                        }
                    }
                }
                await secureStorage.secureLogout()
                throw APIError.unauthorized
                
            case 403:
                throw APIError.forbidden
                
            case 404:
                throw APIError.notFound
                
            case 429:
                throw APIError.rateLimited
                
            case 500...599:
                throw APIError.serverError(httpResponse.statusCode)
                
            default:
                throw APIError.serverError(httpResponse.statusCode)
            }
            
        } catch let error as APIError {
            throw error
        } catch is CancellationError {
            throw APIError.cancelled
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    /// Mock request for demo purposes
    private func mockRequest<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        isLoading = true
        defer { isLoading = false }
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: 800_000_000)
        
        // Return mock responses based on endpoint
        let mockData = getMockResponse(for: endpoint.path)
        
        do {
            return try decoder.decode(T.self, from: mockData)
        } catch {
            throw APIError.decodingError
        }
    }
    
    /// Get mock response data for an endpoint
    private func getMockResponse(for path: String) -> Data {
        let response: String
        
        if path.contains("/auth/login") {
            response = """
            {
                "access_token": "mock_access_token_\(UUID().uuidString)",
                "refresh_token": "mock_refresh_token_\(UUID().uuidString)",
                "expires_in": 3600,
                "token_type": "Bearer",
                "user": {
                    "id": "user_123",
                    "email": "user@example.com",
                    "name": "Demo User"
                }
            }
            """
        } else if path.contains("/devices/register") {
            response = """
            {
                "registered": true,
                "device_token": "device_token_\(UUID().uuidString)",
                "message": "Device registered successfully"
            }
            """
        } else if path.contains("/licenses/validate") {
            response = """
            {
                "valid": true,
                "license": {
                    "key": "DEMO-LICENSE-KEY",
                    "email": "user@example.com",
                    "features": ["language_detection", "auto_correct", "secure_storage"],
                    "status": "valid"
                },
                "message": "License is valid"
            }
            """
        } else if path.contains("/users/me") {
            response = """
            {
                "id": "user_123",
                "email": "user@example.com",
                "name": "Demo User"
            }
            """
        } else {
            response = """
            {
                "success": true
            }
            """
        }
        
        return response.data(using: .utf8) ?? Data()
    }
}

// MARK: - Empty Response

/// Used for endpoints that don't return a body
private struct EmptyResponse: Decodable {}
