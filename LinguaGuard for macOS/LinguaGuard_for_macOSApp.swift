//
//  LinguaGuard_for_macOSApp.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - App Entry Point

@main
struct LinguaGuard_for_macOSApp: App {
    
    // MARK: - State Objects
    
    @StateObject private var secureStorage = SecureStorage.shared
    @StateObject private var lifecycleManager = LifecycleManager.shared
    
    // MARK: - Body
    
    var body: some Scene {
        // Main Window
        WindowGroup {
            ContentView()
                .environmentObject(secureStorage)
                .onAppear {
                    // Perform initial security check
                    Task {
                        await secureStorage.refreshSecurityStatus()
                    }
                }
        }
        .windowStyle(.automatic)
        .defaultSize(width: 900, height: 600)
        .commands {
            // Custom Commands
            CommandGroup(replacing: .appInfo) {
                Button("About LinguaGuard") {
                    NSApp.orderFrontStandardAboutPanel(
                        options: [
                            .applicationName: "LinguaGuard",
                            .applicationVersion: lifecycleManager.appVersion,
                            .version: lifecycleManager.buildNumber,
                            .credits: NSAttributedString(string: "Secure Language Intelligence for macOS")
                        ]
                    )
                }
            }
            
            CommandGroup(after: .appInfo) {
                Divider()
                Button("Check for Updates...") {
                    // Placeholder for update check
                }
                .keyboardShortcut("U", modifiers: [.command])
            }
        }
        
        // Settings Window
        Settings {
            SettingsView()
        }
    }
}

// MARK: - Root Content View

struct ContentView: View {
    
    // MARK: - Properties
    
    @EnvironmentObject var secureStorage: SecureStorage
    @State private var isCheckingAuth = true
    
    // MARK: - Body
    
    var body: some View {
        Group {
            if isCheckingAuth {
                // Loading View
                loadingView
            } else if secureStorage.isAuthenticated {
                // Authenticated - Show Dashboard
                DashboardView()
            } else {
                // Not Authenticated - Show Login
                LoginView()
            }
        }
        .animation(.easeInOut, value: secureStorage.isAuthenticated)
        .task {
            // Check authentication status on launch
            await checkAuthentication()
        }
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: "shield.checkered")
                .font(.system(size: 48))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            ProgressView()
                .scaleEffect(0.8)
            
            Text("Initializing security...")
                .font(AppTheme.Typography.caption)
                .foregroundColor(AppTheme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.Colors.background)
    }
    
    // MARK: - Helpers
    
    private func checkAuthentication() async {
        // Brief delay for smooth transition
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        await secureStorage.refreshSecurityStatus()
        isCheckingAuth = false
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .environmentObject(SecureStorage.shared)
}
