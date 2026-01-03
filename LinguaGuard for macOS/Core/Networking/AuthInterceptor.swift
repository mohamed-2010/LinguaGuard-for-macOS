//
//  AuthInterceptor.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation

// MARK: - Auth Interceptor Protocol

/// Protocol for intercepting and modifying requests
protocol RequestInterceptor {
    func intercept(_ request: URLRequest) async -> URLRequest
    func shouldRetry(_ response: HTTPURLResponse, data: Data?) async -> Bool
    func handleUnauthorized() async
}

// MARK: - Auth Interceptor

/// Handles authentication for API requests
/// - Injects Bearer token into requests
/// - Handles 401 responses with token refresh
/// - Revokes session on auth failure
actor AuthInterceptor: RequestInterceptor {
    
    // MARK: - Properties
    
    private let secureStorage: SecureStorage
    private var isRefreshing: Bool = false
    private var pendingRequests: [(CheckedContinuation<Void, Never>)] = []
    
    // MARK: - Initialization
    
    init(secureStorage: SecureStorage) {
        self.secureStorage = secureStorage
    }
    
    // MARK: - Request Interception
    
    /// Inject authentication token into request
    nonisolated func intercept(_ request: URLRequest) async -> URLRequest {
        var modifiedRequest = request
        
        // Get the current token
        if let token = try? await secureStorage.getToken() {
            modifiedRequest.setValue(
                "\(token.tokenType) \(token.accessToken)",
                forHTTPHeaderField: "Authorization"
            )
        }
        
        return modifiedRequest
    }
    
    /// Determine if request should be retried after failure
    func shouldRetry(_ response: HTTPURLResponse, data: Data?) async -> Bool {
        // Only retry on 401 Unauthorized
        guard response.statusCode == 401 else {
            return false
        }
        
        // Try to refresh the token
        return await refreshTokenIfNeeded()
    }
    
    /// Handle unauthorized response (e.g., logout user)
    nonisolated func handleUnauthorized() async {
        await secureStorage.secureLogout()
    }
    
    // MARK: - Token Refresh
    
    /// Attempt to refresh the authentication token
    private func refreshTokenIfNeeded() async -> Bool {
        // If already refreshing, wait for completion
        if isRefreshing {
            await withCheckedContinuation { continuation in
                pendingRequests.append(continuation)
            }
            // Check if refresh succeeded
            return await secureStorage.hasValidToken()
        }
        
        isRefreshing = true
        defer {
            isRefreshing = false
            // Resume all pending requests
            for continuation in pendingRequests {
                continuation.resume()
            }
            pendingRequests.removeAll()
        }
        
        do {
            // Get the refresh token
            guard let currentToken = try await secureStorage.getToken(),
                  let refreshToken = currentToken.refreshToken else {
                return false
            }
            
            // Create refresh request
            let endpoint = Endpoints.refreshToken(refreshToken)
            guard let request = endpoint.urlRequest() else {
                return false
            }
            
            // Make the refresh request
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return false
            }
            
            // Decode the response
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let refreshResponse = try decoder.decode(RefreshTokenResponse.self, from: data)
            
            // Create new token
            let newToken = AuthToken(
                accessToken: refreshResponse.accessToken,
                refreshToken: refreshToken, // Keep the same refresh token
                expiresAt: Date().addingTimeInterval(TimeInterval(refreshResponse.expiresIn))
            )
            
            // Save the new token
            try await secureStorage.saveToken(newToken)
            
            return true
            
        } catch {
            print("⚠️ Token refresh failed: \(error.localizedDescription)")
            return false
        }
    }
}

// MARK: - Request Modifier

/// Modifier for adding common headers to requests
struct RequestModifier {
    
    /// Add standard headers to a request
    static func addStandardHeaders(to request: inout URLRequest) {
        // Add common headers
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("LinguaGuard-macOS/1.0", forHTTPHeaderField: "User-Agent")
        request.setValue(UUID().uuidString, forHTTPHeaderField: "X-Request-ID")
        request.setValue(ISO8601DateFormatter().string(from: Date()), forHTTPHeaderField: "X-Request-Time")
    }
    
    /// Add device info headers
    static func addDeviceHeaders(to request: inout URLRequest, deviceInfo: DeviceInfo) {
        request.setValue(deviceInfo.deviceId, forHTTPHeaderField: "X-Device-ID")
        request.setValue(deviceInfo.osVersion, forHTTPHeaderField: "X-OS-Version")
        request.setValue(deviceInfo.appVersion, forHTTPHeaderField: "X-App-Version")
    }
}
