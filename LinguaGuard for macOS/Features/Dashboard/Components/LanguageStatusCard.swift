//
//  LanguageStatusCard.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - Language Status Card

struct LanguageStatusCard: View {
    
    // MARK: - Properties
    
    let detectedLanguage: DetectedLanguage?
    var showConfidence: Bool = true
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            // Header
            HStack {
                Image(systemName: "globe")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Language Detection")
                    .font(AppTheme.Typography.headline)
                
                Spacer()
            }
            
            Divider()
            
            if let language = detectedLanguage {
                // Detected Language Display
                HStack(spacing: AppTheme.Spacing.lg) {
                    // Flag
                    Text(language.flagEmoji)
                        .font(.system(size: 40))
                    
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                        // Language Name
                        Text(language.name)
                            .font(AppTheme.Typography.title3)
                        
                        // Native Name
                        Text(language.nativeName)
                            .font(AppTheme.Typography.callout)
                            .foregroundColor(AppTheme.Colors.secondaryText)
                        
                        // Additional Info
                        HStack(spacing: AppTheme.Spacing.md) {
                            Label(language.script.rawValue, systemImage: "textformat")
                            Label(language.direction == .rightToLeft ? "RTL" : "LTR", systemImage: "arrow.left.and.right")
                        }
                        .font(AppTheme.Typography.caption)
                        .foregroundColor(AppTheme.Colors.tertiaryText)
                    }
                    
                    Spacer()
                    
                    // Confidence
                    if showConfidence {
                        VStack {
                            Text("\(Int(language.confidence * 100))%")
                                .font(AppTheme.Typography.title2)
                                .foregroundColor(confidenceColor(language.confidence))
                            
                            Text("Confidence")
                                .font(AppTheme.Typography.caption2)
                                .foregroundColor(AppTheme.Colors.tertiaryText)
                        }
                    }
                }
            } else {
                // No Language Detected
                HStack {
                    Spacer()
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: "text.cursor")
                            .font(.largeTitle)
                            .foregroundColor(AppTheme.Colors.tertiaryText)
                        
                        Text("Start typing to detect language")
                            .font(AppTheme.Typography.callout)
                            .foregroundColor(AppTheme.Colors.secondaryText)
                    }
                    .padding(.vertical, AppTheme.Spacing.lg)
                    Spacer()
                }
            }
        }
        .padding(AppTheme.Spacing.lg)
        .background(AppTheme.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Dimensions.cardCornerRadius))
    }
    
    // MARK: - Helpers
    
    private func confidenceColor(_ confidence: Double) -> Color {
        switch confidence {
        case 0.8...1.0: return .green
        case 0.6..<0.8: return .orange
        default: return .red
        }
    }
}

// MARK: - Compact Language Badge

struct LanguageBadge: View {
    let language: DetectedLanguage
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            Text(language.flagEmoji)
            Text(language.code.uppercased())
                .font(AppTheme.Typography.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.vertical, AppTheme.Spacing.xs)
        .background(AppTheme.Colors.languageColor(for: language.code).opacity(0.15))
        .clipShape(Capsule())
    }
}

// MARK: - Preview

#Preview {
    VStack {
        LanguageStatusCard(
            detectedLanguage: DetectedLanguage(
                code: "en",
                name: "English",
                nativeName: "English",
                confidence: 0.95
            )
        )
        
        LanguageStatusCard(
            detectedLanguage: DetectedLanguage(
                code: "ar",
                name: "Arabic",
                nativeName: "العربية",
                confidence: 0.87,
                script: .arabic,
                direction: .rightToLeft
            )
        )
        
        LanguageStatusCard(detectedLanguage: nil)
    }
    .padding()
    .frame(width: 450)
}
