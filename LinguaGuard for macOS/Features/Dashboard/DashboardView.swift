//
//  DashboardView.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - Dashboard View

struct DashboardView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel = DashboardViewModel()
    @EnvironmentObject var secureStorage: SecureStorage
    
    // MARK: - Body
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            sidebarView
        } detail: {
            // Main Content
            contentView
        }
        .navigationTitle("LinguaGuard")
        .toolbar {
            toolbarContent
        }
    }
    
    // MARK: - Sidebar
    
    private var sidebarView: some View {
        List(selection: $viewModel.selectedTab) {
            Section("Main") {
                ForEach(DashboardTab.allCases) { tab in
                    Label(tab.rawValue, systemImage: tab.icon)
                        .tag(tab)
                }
            }
            
            Section("Status") {
                // Security Status Indicator
                HStack {
                    Image(systemName: "shield.checkered")
                        .foregroundColor(viewModel.securityStatus.isHealthy ? .green : .orange)
                    
                    Text("Security")
                    
                    Spacer()
                    
                    Circle()
                        .fill(viewModel.securityStatus.isHealthy ? Color.green : Color.orange)
                        .frame(width: 8, height: 8)
                }
                
                // Language Indicator
                if let language = viewModel.currentLanguage {
                    HStack {
                        Text(language.flagEmoji)
                        Text(language.name)
                        Spacer()
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .frame(minWidth: 200)
    }
    
    // MARK: - Content
    
    @ViewBuilder
    private var contentView: some View {
        switch viewModel.selectedTab {
        case .textEditor:
            TextEditorView()
            
        case .security:
            securityView
        }
    }
    
    // MARK: - Security View
    
    private var securityView: some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.lg) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Security Dashboard")
                            .font(AppTheme.Typography.title)
                        Text("Monitor your security status")
                            .font(AppTheme.Typography.callout)
                            .foregroundColor(AppTheme.Colors.secondaryText)
                    }
                    
                    Spacer()
                    
                    Button {
                        Task { await viewModel.refreshStatus() }
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                    .disabled(viewModel.isRefreshing)
                }
                
                // Security Status Card
                SecurityStatusCard(status: viewModel.securityStatus)
                
                // Language Card
                LanguageStatusCard(detectedLanguage: viewModel.currentLanguage)
                
                // Session Info
                GroupBox("Session Info") {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        LabeledContent("Session Duration", value: viewModel.sessionDuration)
                        LabeledContent("App Version", value: viewModel.appVersion)
                        LabeledContent("Sandbox", value: AppSandbox.isSandboxed ? "Enabled" : "Disabled")
                    }
                    .padding(AppTheme.Spacing.sm)
                }
            }
            .padding(AppTheme.Spacing.xl)
        }
    }
    
    // MARK: - Toolbar
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            // Security Badge
            SecurityBadge(status: viewModel.securityStatus)
            
            // Settings Link (proper way to open Settings in SwiftUI)
            SettingsLink {
                Image(systemName: "gear")
            }
            .help("Settings")
        }
    }
}

// MARK: - Preview

#Preview {
    DashboardView()
        .environmentObject(SecureStorage.shared)
}
