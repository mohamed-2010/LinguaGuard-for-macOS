//
//  SecuritySettingsView.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - Security Settings View

struct SecuritySettingsView: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: SettingsViewModel
    @State private var showLogoutConfirmation = false
    @State private var showClearDataConfirmation = false
    
    // MARK: - Body
    
    var body: some View {
        Form {
            // Auto-Lock Section
            Section {
                Toggle("Enable Auto-Lock", isOn: $viewModel.autoLockEnabled)
                
                if viewModel.autoLockEnabled {
                    Picker("Lock after", selection: $viewModel.autoLockTimeout) {
                        Text("1 minute").tag(1)
                        Text("5 minutes").tag(5)
                        Text("15 minutes").tag(15)
                        Text("30 minutes").tag(30)
                    }
                }
            } header: {
                Label("Auto-Lock", systemImage: "lock.fill")
            }
            
            // Data Protection Section
            Section {
                Toggle("Clear data on logout", isOn: $viewModel.clearDataOnLogout)
                
                Button("View Security Log") {
                    // Open security log
                }
            } header: {
                Label("Data Protection", systemImage: "shield.fill")
            }
            
            // Session Section
            Section {
                LabeledContent("Session Duration", value: viewModel.sessionDuration)
                
                Button("Sign Out", role: .destructive) {
                    showLogoutConfirmation = true
                }
            } header: {
                Label("Session", systemImage: "person.fill")
            }
            
            // Danger Zone
            Section {
                Button("Clear All Data", role: .destructive) {
                    showClearDataConfirmation = true
                }
            } header: {
                Label("Danger Zone", systemImage: "exclamationmark.triangle.fill")
            } footer: {
                Text("This will remove all stored tokens, licenses, and preferences.")
            }
        }
        .formStyle(.grouped)
        .confirmationDialog("Sign Out", isPresented: $showLogoutConfirmation) {
            Button("Sign Out", role: .destructive) {
                Task { await viewModel.logout() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to sign out?")
        }
        .confirmationDialog("Clear All Data", isPresented: $showClearDataConfirmation) {
            Button("Clear All Data", role: .destructive) {
                Task { await viewModel.clearAllData() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone. All your data will be permanently deleted.")
        }
    }
}

// MARK: - Preview

#Preview {
    SecuritySettingsView(viewModel: SettingsViewModel())
        .frame(width: 450)
}
