//
//  TextEditorView.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - Text Editor View

struct TextEditorView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel = TextEditorViewModel()
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
            
            Divider()
            
            // Main Content
            HStack(spacing: 0) {
                // Text Editor
                editorView
                
                Divider()
                
                // Side Panel
                sidePanel
            }
        }
        .background(AppTheme.Colors.background)
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            // Title
            VStack(alignment: .leading, spacing: 2) {
                Text("Live Text Editor")
                    .font(AppTheme.Typography.headline)
                
                Text("Type or paste text to detect language and auto-correct")
                    .font(AppTheme.Typography.caption)
                    .foregroundColor(AppTheme.Colors.secondaryText)
            }
            
            Spacer()
            
            // Status Indicators
            HStack(spacing: AppTheme.Spacing.md) {
                // Processing Indicator
                if viewModel.isProcessing {
                    ProgressView()
                        .scaleEffect(0.7)
                }
                
                // Language Badge
                if let language = viewModel.detectedLanguage {
                    LanguageBadge(language: language)
                }
                
                // Character Count
                Text("\(viewModel.text.count) characters")
                    .font(AppTheme.Typography.caption)
                    .foregroundColor(AppTheme.Colors.tertiaryText)
            }
        }
        .padding(AppTheme.Spacing.md)
        .background(AppTheme.Colors.secondaryBackground)
    }
    
    // MARK: - Editor
    
    private var editorView: some View {
        VStack(spacing: 0) {
            // Text Area
            TextEditor(text: $viewModel.text)
                .font(.system(size: 14, design: .monospaced))
                .scrollContentBackground(.hidden)
                .padding(AppTheme.Spacing.md)
            
            // Toolbar
            editorToolbar
        }
        .frame(minWidth: 400)
    }
    
    // MARK: - Editor Toolbar
    
    private var editorToolbar: some View {
        HStack {
            // Clear Button
            Button {
                viewModel.clearText()
            } label: {
                Label("Clear", systemImage: "trash")
            }
            .disabled(viewModel.text.isEmpty)
            
            Spacer()
            
            // Processing Time
            if viewModel.processingResult.processingTime > 0 {
                Text("Processed in \(viewModel.processingTimeFormatted)")
                    .font(AppTheme.Typography.caption2)
                    .foregroundColor(AppTheme.Colors.tertiaryText)
            }
            
            Spacer()
            
            // Apply Corrections Button
            if viewModel.hasCorrections {
                Button {
                    viewModel.applyCorrections()
                } label: {
                    Label("Apply \(viewModel.corrections.count) Corrections", systemImage: "checkmark.circle.fill")
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(AppTheme.Spacing.sm)
        .background(AppTheme.Colors.secondaryBackground.opacity(0.5))
    }
    
    // MARK: - Side Panel
    
    private var sidePanel: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
            // Language Detection
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                Text("Detected Language")
                    .font(AppTheme.Typography.headline)
                
                if let language = viewModel.detectedLanguage {
                    LanguageDetailView(language: language)
                } else {
                    Text("No language detected")
                        .font(AppTheme.Typography.callout)
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, AppTheme.Spacing.xl)
                }
            }
            
            Divider()
            
            // Corrections
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                HStack {
                    Text("Corrections")
                        .font(AppTheme.Typography.headline)
                    
                    Spacer()
                    
                    if !viewModel.corrections.isEmpty {
                        Text("\(viewModel.corrections.count)")
                            .font(AppTheme.Typography.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.orange.opacity(0.2))
                            .foregroundColor(.orange)
                            .clipShape(Capsule())
                    }
                }
                
                if viewModel.corrections.isEmpty {
                    Text("No corrections found")
                        .font(AppTheme.Typography.callout)
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, AppTheme.Spacing.lg)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                            ForEach(viewModel.corrections) { correction in
                                CorrectionRow(correction: correction) {
                                    viewModel.addToDictionary(correction.original)
                                }
                            }
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(AppTheme.Spacing.md)
        .frame(width: 280)
        .background(AppTheme.Colors.secondaryBackground.opacity(0.5))
    }
}

// MARK: - Language Detail View

struct LanguageDetailView: View {
    let language: DetectedLanguage
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            HStack {
                Text(language.flagEmoji)
                    .font(.system(size: 32))
                
                VStack(alignment: .leading) {
                    Text(language.name)
                        .font(AppTheme.Typography.title3)
                    Text(language.nativeName)
                        .font(AppTheme.Typography.caption)
                        .foregroundColor(AppTheme.Colors.secondaryText)
                }
                
                Spacer()
            }
            
            // Stats
            HStack(spacing: AppTheme.Spacing.lg) {
                StatItem(label: "Code", value: language.code.uppercased())
                StatItem(label: "Script", value: language.script.rawValue)
                StatItem(label: "Direction", value: language.direction == .rightToLeft ? "RTL" : "LTR")
            }
            
            // Confidence Bar
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Confidence")
                        .font(AppTheme.Typography.caption)
                    Spacer()
                    Text("\(Int(language.confidence * 100))%")
                        .font(AppTheme.Typography.caption)
                        .fontWeight(.semibold)
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(confidenceColor)
                            .frame(width: geometry.size.width * language.confidence)
                    }
                }
                .frame(height: 8)
            }
        }
        .padding(AppTheme.Spacing.md)
        .background(AppTheme.Colors.background)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    private var confidenceColor: Color {
        switch language.confidence {
        case 0.8...1.0: return .green
        case 0.6..<0.8: return .orange
        default: return .red
        }
    }
}

// MARK: - Stat Item

struct StatItem: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(AppTheme.Typography.callout)
                .fontWeight(.medium)
            Text(label)
                .font(AppTheme.Typography.caption2)
                .foregroundColor(AppTheme.Colors.tertiaryText)
        }
    }
}

// MARK: - Correction Row

struct CorrectionRow: View {
    let correction: Correction
    let onIgnore: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: AppTheme.Spacing.xs) {
                    Text(correction.original)
                        .strikethrough()
                        .foregroundColor(.red)
                    
                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundColor(AppTheme.Colors.tertiaryText)
                    
                    Text(correction.corrected)
                        .foregroundColor(.green)
                }
                .font(AppTheme.Typography.callout)
                
                Text(correction.type.rawValue.capitalized)
                    .font(AppTheme.Typography.caption2)
                    .foregroundColor(AppTheme.Colors.tertiaryText)
            }
            
            Spacer()
            
            Button {
                onIgnore()
            } label: {
                Image(systemName: "xmark.circle")
                    .foregroundColor(AppTheme.Colors.tertiaryText)
            }
            .buttonStyle(.plain)
            .help("Add to dictionary")
        }
        .padding(AppTheme.Spacing.sm)
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Preview

#Preview {
    TextEditorView()
        .frame(width: 800, height: 600)
}
