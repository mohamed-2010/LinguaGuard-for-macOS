//
//  SettingsView.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - Settings Tab

enum SettingsTab: String, CaseIterable, Identifiable {
    case general = "General"
    case security = "Security"
    case about = "About"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .general: return "gearshape"
        case .security: return "lock.shield"
        case .about: return "info.circle"
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel = SettingsViewModel()
    
    // MARK: - Body
    
    var body: some View {
        TabView {
            // General Tab
            generalTab
                .tabItem {
                    Label(SettingsTab.general.rawValue, systemImage: SettingsTab.general.icon)
                }
                .tag(SettingsTab.general)
            
            // Security Tab
            SecuritySettingsView(viewModel: viewModel)
                .tabItem {
                    Label(SettingsTab.security.rawValue, systemImage: SettingsTab.security.icon)
                }
                .tag(SettingsTab.security)
            
            // About Tab
            AboutView(viewModel: viewModel)
                .tabItem {
                    Label(SettingsTab.about.rawValue, systemImage: SettingsTab.about.icon)
                }
                .tag(SettingsTab.about)
        }
        .frame(width: 500, height: 400)
    }
    
    // MARK: - General Tab
    
    private var generalTab: some View {
        Form {
            // Language Processing Section
            Section {
                Toggle("Enable Language Detection", isOn: $viewModel.enableLanguageDetection)
                Toggle("Enable Auto-Correct", isOn: $viewModel.enableAutoCorrect)
                Toggle("Show Confidence Score", isOn: $viewModel.showConfidenceScore)
                
                VStack(alignment: .leading) {
                    Text("Auto-correct delay: \(String(format: "%.1f", viewModel.autoCorrectDelay))s")
                    Slider(value: $viewModel.autoCorrectDelay, in: 0.1...1.0, step: 0.1)
                }
            } header: {
                Label("Language Processing", systemImage: "globe")
            }
            
            // Data Section
            Section {
                Button("Export Settings") {
                    viewModel.exportSettings()
                }
                
                Button("Import Settings") {
                    viewModel.importSettings()
                }
            } header: {
                Label("Data", systemImage: "square.and.arrow.up")
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
}
