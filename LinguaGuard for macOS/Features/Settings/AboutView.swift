//
//  AboutView.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - About View

struct AboutView: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: SettingsViewModel
    @State private var showDebugInfo = false
    
    // MARK: - Body
    
    var body: some View {
        Form {
            // App Info Section
            Section {
                // App Icon and Name
                HStack(spacing: AppTheme.Spacing.lg) {
                    Image(systemName: "shield.checkered")
                        .font(.system(size: 48))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("LinguaGuard")
                            .font(AppTheme.Typography.title2)
                        
                        Text("Secure Language Intelligence")
                            .font(AppTheme.Typography.callout)
                            .foregroundColor(AppTheme.Colors.secondaryText)
                        
                        Text("Version \(viewModel.appVersion)")
                            .font(AppTheme.Typography.caption)
                            .foregroundColor(AppTheme.Colors.tertiaryText)
                    }
                }
                .padding(.vertical, AppTheme.Spacing.md)
            }
            
            // Debug Section
            Section {
                Toggle("Show Debug Info", isOn: $showDebugInfo)
                
                if showDebugInfo {
                    LabeledContent("Bundle ID", value: Bundle.main.bundleIdentifier ?? "N/A")
                    LabeledContent("Build", value: Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "N/A")
                    LabeledContent("Sandbox", value: AppSandbox.isSandboxed ? "Enabled" : "Disabled")
                    LabeledContent("Session", value: viewModel.sessionDuration)
                    
                    Button("Copy Debug Info") {
                        copyDebugInfo()
                    }
                }
            } header: {
                Label("Debug", systemImage: "ant")
            }
            
            // Credits Section
            Section {
                Text("Built with ❤️ using SwiftUI")
                    .font(AppTheme.Typography.caption)
                    .foregroundColor(AppTheme.Colors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                Text("© 2025 Mohamed Ahmed. All rights reserved.")
                    .font(AppTheme.Typography.caption2)
                    .foregroundColor(AppTheme.Colors.tertiaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .formStyle(.grouped)
    }
    
    // MARK: - Helpers
    
    private func copyDebugInfo() {
        let info = """
        LinguaGuard Debug Info
        ----------------------
        Version: \(viewModel.appVersion)
        Bundle ID: \(Bundle.main.bundleIdentifier ?? "N/A")
        Sandbox: \(AppSandbox.isSandboxed ? "Enabled" : "Disabled")
        Session Duration: \(viewModel.sessionDuration)
        OS: \(ProcessInfo.processInfo.operatingSystemVersionString)
        Date: \(Date().formatted)
        """
        
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(info, forType: .string)
    }
}

// MARK: - Preview

#Preview {
    AboutView(viewModel: SettingsViewModel())
        .frame(width: 450)
}
