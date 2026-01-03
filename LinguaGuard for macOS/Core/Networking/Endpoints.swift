//
//  Endpoints.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation

// MARK: - Endpoint Configuration

/// API endpoint configuration
struct Endpoint {
    let path: String
    let method: HTTPMethod
    let headers: [String: String]?
    let body: Data?
    let requiresAuth: Bool
    let timeout: TimeInterval
    
    init(
        path: String,
        method: HTTPMethod = .get,
        headers: [String: String]? = nil,
        body: Data? = nil,
        requiresAuth: Bool = true,
        timeout: TimeInterval = 30
    ) {
        self.path = path
        self.method = method
        self.headers = headers
        self.body = body
        self.requiresAuth = requiresAuth
        self.timeout = timeout
    }
    
    /// Create endpoint with Codable body
    static func with<T: Encodable>(
        path: String,
        method: HTTPMethod = .post,
        body: T,
        requiresAuth: Bool = true
    ) -> Endpoint {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let bodyData = try? encoder.encode(body)
        
        return Endpoint(
            path: path,
            method: method,
            headers: ["Content-Type": "application/json"],
            body: bodyData,
            requiresAuth: requiresAuth
        )
    }
}

// MARK: - API Endpoints

/// Predefined API endpoints
enum Endpoints {
    
    // MARK: - Base Configuration
    
    /// Base URL for the API (would be configurable in production)
    static var baseURL: URL {
        // In production, this would come from configuration
        URL(string: "https://api.linguaguard.example.com/v1")!
    }
    
    // MARK: - Authentication
    
    /// Login endpoint
    static func login(email: String, password: String, deviceId: String, deviceName: String) -> Endpoint {
        Endpoint.with(
            path: "/auth/login",
            method: .post,
            body: LoginRequest(
                email: email,
                password: password,
                deviceId: deviceId,
                deviceName: deviceName
            ),
            requiresAuth: false
        )
    }
    
    /// Logout endpoint
    static var logout: Endpoint {
        Endpoint(path: "/auth/logout", method: .post, requiresAuth: true)
    }
    
    /// Refresh token endpoint
    static func refreshToken(_ refreshToken: String) -> Endpoint {
        Endpoint.with(
            path: "/auth/refresh",
            method: .post,
            body: RefreshTokenRequest(refreshToken: refreshToken),
            requiresAuth: false
        )
    }
    
    // MARK: - Device
    
    /// Register device endpoint
    static func registerDevice(_ request: DeviceRegistrationRequest) -> Endpoint {
        Endpoint.with(
            path: "/devices/register",
            method: .post,
            body: request,
            requiresAuth: true
        )
    }
    
    /// Get device info endpoint
    static var currentDevice: Endpoint {
        Endpoint(path: "/devices/current", method: .get, requiresAuth: true)
    }
    
    // MARK: - License
    
    /// Validate license endpoint
    static func validateLicense(key: String, deviceId: String) -> Endpoint {
        Endpoint.with(
            path: "/licenses/validate",
            method: .post,
            body: LicenseValidationRequest(licenseKey: key, deviceId: deviceId),
            requiresAuth: false
        )
    }
    
    // MARK: - User
    
    /// Get current user profile
    static var profile: Endpoint {
        Endpoint(path: "/users/me", method: .get, requiresAuth: true)
    }
}

// MARK: - URL Builder Extension

extension Endpoint {
    /// Build the full URL for this endpoint
    func url(baseURL: URL = Endpoints.baseURL) -> URL? {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: true) else {
            return nil
        }
        
        components.path += path
        return components.url
    }
    
    /// Build a URLRequest for this endpoint
    func urlRequest(baseURL: URL = Endpoints.baseURL, authToken: String? = nil) -> URLRequest? {
        guard let url = url(baseURL: baseURL) else {
            return nil
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = timeout
        
        // Set default headers
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("LinguaGuard-macOS/1.0", forHTTPHeaderField: "User-Agent")
        
        // Set custom headers
        headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // Set auth header if needed
        if requiresAuth, let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // Set body
        if let body {
            request.httpBody = body
        }
        
        return request
    }
}
