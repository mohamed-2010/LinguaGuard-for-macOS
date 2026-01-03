//
//  AppTheme.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - App Theme

/// Design system for LinguaGuard
struct AppTheme {
    
    // MARK: - Colors
    
    enum Colors {
        // Primary colors
        static let primary = Color.accentColor
        static let primaryDark = Color(nsColor: .controlAccentColor).opacity(0.8)
        
        // Semantic colors
        static let success = Color.green
        static let warning = Color.orange
        static let error = Color.red
        static let info = Color.blue
        
        // Background colors
        static let background = Color(nsColor: .windowBackgroundColor)
        static let secondaryBackground = Color(nsColor: .controlBackgroundColor)
        static let tertiaryBackground = Color(nsColor: .textBackgroundColor)
        
        // Text colors
        static let text = Color(nsColor: .labelColor)
        static let secondaryText = Color(nsColor: .secondaryLabelColor)
        static let tertiaryText = Color(nsColor: .tertiaryLabelColor)
        
        // Security status colors
        static let securityActive = Color.green
        static let securityInactive = Color.gray
        static let securityWarning = Color.orange
        
        // Language colors (for visual distinction)
        static func languageColor(for code: String) -> Color {
            switch code {
            case "ar": return .orange
            case "en": return .blue
            case "fr": return .purple
            case "de": return .yellow
            case "es": return .red
            default: return .gray
            }
        }
    }
    
    // MARK: - Typography
    
    enum Typography {
        static let largeTitle = Font.largeTitle.weight(.bold)
        static let title = Font.title.weight(.semibold)
        static let title2 = Font.title2.weight(.semibold)
        static let title3 = Font.title3.weight(.medium)
        static let headline = Font.headline
        static let body = Font.body
        static let callout = Font.callout
        static let caption = Font.caption
        static let caption2 = Font.caption2
        
        // Monospace for code/technical info
        static let code = Font.system(.body, design: .monospaced)
        static let codeSmall = Font.system(.caption, design: .monospaced)
    }
    
    // MARK: - Spacing
    
    enum Spacing {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let xxxl: CGFloat = 48
    }
    
    // MARK: - Dimensions
    
    enum Dimensions {
        // Window sizes
        static let minWindowWidth: CGFloat = 600
        static let minWindowHeight: CGFloat = 400
        static let defaultWindowWidth: CGFloat = 800
        static let defaultWindowHeight: CGFloat = 600
        
        // Card sizes
        static let cardCornerRadius: CGFloat = 12
        static let buttonCornerRadius: CGFloat = 8
        
        // Icon sizes
        static let iconSmall: CGFloat = 16
        static let iconMedium: CGFloat = 24
        static let iconLarge: CGFloat = 32
        static let iconXLarge: CGFloat = 48
        
        // Status indicator
        static let statusIndicatorSize: CGFloat = 10
    }
    
    // MARK: - Shadows
    
    enum Shadows {
        static let small = ShadowStyle.drop(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        static let medium = ShadowStyle.drop(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
        static let large = ShadowStyle.drop(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Animation
    
    enum Animation {
        static let quick = SwiftUI.Animation.easeInOut(duration: 0.15)
        static let normal = SwiftUI.Animation.easeInOut(duration: 0.25)
        static let slow = SwiftUI.Animation.easeInOut(duration: 0.4)
        static let spring = SwiftUI.Animation.spring(response: 0.3, dampingFraction: 0.7)
    }
}

// MARK: - View Extensions

extension View {
    /// Apply card styling
    func cardStyle() -> some View {
        self
            .padding(AppTheme.Spacing.lg)
            .background(AppTheme.Colors.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Dimensions.cardCornerRadius))
    }
    
    /// Apply primary button styling
    func primaryButtonStyle() -> some View {
        self
            .font(AppTheme.Typography.headline)
            .foregroundColor(.white)
            .padding(.horizontal, AppTheme.Spacing.xl)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(AppTheme.Colors.primary)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Dimensions.buttonCornerRadius))
    }
    
    /// Apply secondary button styling
    func secondaryButtonStyle() -> some View {
        self
            .font(AppTheme.Typography.headline)
            .foregroundColor(AppTheme.Colors.primary)
            .padding(.horizontal, AppTheme.Spacing.xl)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(AppTheme.Colors.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Dimensions.buttonCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Dimensions.buttonCornerRadius)
                    .stroke(AppTheme.Colors.primary, lineWidth: 1)
            )
    }
}

// MARK: - Custom Styles

/// Status indicator view
struct StatusIndicator: View {
    let isActive: Bool
    let label: String
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Circle()
                .fill(isActive ? AppTheme.Colors.securityActive : AppTheme.Colors.securityInactive)
                .frame(width: AppTheme.Dimensions.statusIndicatorSize, height: AppTheme.Dimensions.statusIndicatorSize)
            
            Text(label)
                .font(AppTheme.Typography.body)
                .foregroundColor(AppTheme.Colors.text)
        }
    }
}

/// Security badge view
struct SecurityBadge: View {
    let status: SecurityStatus
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: status.isHealthy ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                .foregroundColor(status.isHealthy ? .green : .orange)
            
            Text(status.isHealthy ? "Secure" : "Warning")
                .font(AppTheme.Typography.caption)
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.vertical, AppTheme.Spacing.xs)
        .background(status.isHealthy ? Color.green.opacity(0.1) : Color.orange.opacity(0.1))
        .clipShape(Capsule())
    }
}
