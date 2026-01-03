//
//  NetworkModels.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation

// MARK: - Login Request/Response

/// Request body for login
struct LoginRequest: Codable {
    let email: String
    let password: String
    let deviceId: String
    let deviceName: String
}

/// Response from login endpoint
struct LoginResponse: Codable {
    let accessToken: String
    let refreshToken: String?
    let expiresIn: Int // seconds until expiration
    let tokenType: String
    let user: UserInfo?
    
    /// Convert to AuthToken
    func toAuthToken() -> AuthToken {
        AuthToken(
            accessToken: accessToken,
            refreshToken: refreshToken,
            expiresAt: Date().addingTimeInterval(TimeInterval(expiresIn)),
            tokenType: tokenType
        )
    }
}

/// Basic user info from server
struct UserInfo: Codable {
    let id: String
    let email: String
    let name: String?
    let createdAt: Date?
}

// MARK: - Refresh Token

/// Request body for token refresh
struct RefreshTokenRequest: Codable {
    let refreshToken: String
}

/// Response from token refresh endpoint
struct RefreshTokenResponse: Codable {
    let accessToken: String
    let expiresIn: Int
}

// MARK: - Device Registration

/// Request body for device registration
struct DeviceRegistrationRequest: Codable {
    let deviceId: String
    let deviceName: String
    let osVersion: String
    let appVersion: String
    let timestamp: Date
}

/// Response from device registration
struct DeviceRegistrationResponse: Codable {
    let registered: Bool
    let deviceToken: String?
    let message: String?
}

/// Device information
struct DeviceInfo: Codable, Equatable {
    let deviceId: String
    let deviceName: String
    let osVersion: String
    let appVersion: String
    let registeredAt: Date?
    
    static var current: DeviceInfo {
        let osVersion = ProcessInfo.processInfo.operatingSystemVersionString
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let deviceName = Host.current().localizedName ?? "Mac"
        
        return DeviceInfo(
            deviceId: "", // Will be set later
            deviceName: deviceName,
            osVersion: osVersion,
            appVersion: appVersion,
            registeredAt: nil
        )
    }
}

// MARK: - License Validation

/// Request for license validation
struct LicenseValidationRequest: Codable {
    let licenseKey: String
    let deviceId: String
}

/// Response from license validation
struct LicenseValidationResponse: Codable {
    let valid: Bool
    let license: License?
    let message: String?
}

// MARK: - API Error Response

/// Standard API error response format
struct APIErrorResponse: Codable {
    let error: String
    let code: String?
    let message: String?
    let statusCode: Int?
}

// MARK: - Generic API Response

/// Generic wrapper for API responses
struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let error: APIErrorResponse?
}

// MARK: - HTTP Method

/// HTTP methods supported by the API client
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

// MARK: - API Error

/// Errors that can occur during API requests
enum APIError: LocalizedError {
    case invalidURL
    case invalidRequest
    case invalidResponse
    case decodingError
    case unauthorized
    case forbidden
    case notFound
    case serverError(Int)
    case networkError(Error)
    case noData
    case tokenExpired
    case rateLimited
    case cancelled
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .invalidRequest:
            return "Invalid request."
        case .invalidResponse:
            return "Server returned an invalid response."
        case .decodingError:
            return "Failed to decode server response."
        case .unauthorized:
            return "Authentication required."
        case .forbidden:
            return "Access denied."
        case .notFound:
            return "Resource not found."
        case .serverError(let code):
            return "Server error (code: \(code))."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .noData:
            return "No data received from server."
        case .tokenExpired:
            return "Session has expired. Please log in again."
        case .rateLimited:
            return "Too many requests. Please try again later."
        case .cancelled:
            return "Request was cancelled."
        }
    }
    
    var isRecoverable: Bool {
        switch self {
        case .tokenExpired, .unauthorized:
            return true
        case .rateLimited:
            return true
        default:
            return false
        }
    }
}
