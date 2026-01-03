//
//  SecurityStatusCard.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - Security Status Card

struct SecurityStatusCard: View {
    
    // MARK: - Properties
    
    let status: SecurityStatus
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            // Header
            HStack {
                Image(systemName: "shield.checkered")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: status.isHealthy ? [.green, .mint] : [.orange, .yellow],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Security Status")
                    .font(AppTheme.Typography.headline)
                
                Spacer()
                
                // Overall Status Badge
                Text(status.isHealthy ? "Secure" : "Warning")
                    .font(AppTheme.Typography.caption)
                    .padding(.horizontal, AppTheme.Spacing.sm)
                    .padding(.vertical, AppTheme.Spacing.xs)
                    .background(status.isHealthy ? Color.green.opacity(0.15) : Color.orange.opacity(0.15))
                    .foregroundColor(status.isHealthy ? .green : .orange)
                    .clipShape(Capsule())
            }
            
            Divider()
            
            // Status Items
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                SecurityStatusRow(
                    icon: "key.fill",
                    title: "Keychain",
                    isActive: status.isKeychainAccessible
                )
                
                SecurityStatusRow(
                    icon: "lock.fill",
                    title: "Encryption",
                    isActive: status.isEncryptionEnabled
                )
                
                SecurityStatusRow(
                    icon: "person.badge.shield.checkmark.fill",
                    title: "Session",
                    isActive: status.isSessionValid
                )
            }
            
            // Last Check Time
            HStack {
                Spacer()
                Text("Last checked: \(status.lastSecurityCheck.relativeFormatted)")
                    .font(AppTheme.Typography.caption2)
                    .foregroundColor(AppTheme.Colors.tertiaryText)
            }
        }
        .padding(AppTheme.Spacing.lg)
        .background(AppTheme.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Dimensions.cardCornerRadius))
    }
}

// MARK: - Security Status Row

struct SecurityStatusRow: View {
    let icon: String
    let title: String
    let isActive: Bool
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(isActive ? .green : .gray)
                .frame(width: 20)
            
            Text(title)
                .font(AppTheme.Typography.body)
            
            Spacer()
            
            HStack(spacing: AppTheme.Spacing.xs) {
                Circle()
                    .fill(isActive ? Color.green : Color.gray)
                    .frame(width: 8, height: 8)
                
                Text(isActive ? "Active" : "Inactive")
                    .font(AppTheme.Typography.caption)
                    .foregroundColor(isActive ? .green : .gray)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack {
        SecurityStatusCard(status: SecurityStatus(
            isKeychainAccessible: true,
            isEncryptionEnabled: true,
            isSessionValid: true,
            lastSecurityCheck: Date()
        ))
        
        SecurityStatusCard(status: SecurityStatus(
            isKeychainAccessible: true,
            isEncryptionEnabled: true,
            isSessionValid: false,
            lastSecurityCheck: Date().addingTimeInterval(-300)
        ))
    }
    .padding()
    .frame(width: 400)
}
