//
//  LoginView.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import SwiftUI

// MARK: - Login View

struct LoginView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel = LoginViewModel()
    @FocusState private var focusedField: Field?
    
    enum Field {
        case email
        case password
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
            
            Spacer()
            
            // Login Form
            formView
            
            Spacer()
            
            // Footer
            footerView
        }
        .padding(AppTheme.Spacing.xxl)
        .frame(minWidth: 400, minHeight: 500)
        .background(AppTheme.Colors.background)
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            // App Icon
            Image(systemName: "shield.checkered")
                .font(.system(size: 64))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Title
            Text("LinguaGuard")
                .font(AppTheme.Typography.largeTitle)
                .foregroundColor(AppTheme.Colors.text)
            
            // Subtitle
            Text("Secure Language Intelligence")
                .font(AppTheme.Typography.callout)
                .foregroundColor(AppTheme.Colors.secondaryText)
        }
        .padding(.top, AppTheme.Spacing.xl)
    }
    
    // MARK: - Form
    
    private var formView: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            // Email Field
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text("Email")
                    .font(AppTheme.Typography.caption)
                    .foregroundColor(AppTheme.Colors.secondaryText)
                
                TextField("you@example.com", text: $viewModel.email)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.emailAddress)
                    .focused($focusedField, equals: .email)
                    .disabled(viewModel.isLoading)
                    .onSubmit {
                        focusedField = .password
                    }
            }
            
            // Password Field
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text("Password")
                    .font(AppTheme.Typography.caption)
                    .foregroundColor(AppTheme.Colors.secondaryText)
                
                HStack {
                    Group {
                        if viewModel.isPasswordVisible {
                            TextField("Password", text: $viewModel.password)
                        } else {
                            SecureField("Password", text: $viewModel.password)
                        }
                    }
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedField, equals: .password)
                    .disabled(viewModel.isLoading)
                    .onSubmit {
                        Task { await viewModel.login() }
                    }
                    
                    Button {
                        viewModel.togglePasswordVisibility()
                    } label: {
                        Image(systemName: viewModel.isPasswordVisible ? "eye.slash" : "eye")
                            .foregroundColor(AppTheme.Colors.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Remember Me
            Toggle("Remember me", isOn: $viewModel.rememberMe)
                .toggleStyle(.checkbox)
                .font(AppTheme.Typography.callout)
            
            // Error Message
            if let error = viewModel.errorMessage {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text(error)
                        .font(AppTheme.Typography.caption)
                        .foregroundColor(.red)
                }
                .padding(AppTheme.Spacing.sm)
                .background(Color.red.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            // Login Button
            Button {
                Task { await viewModel.login() }
            } label: {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .scaleEffect(0.8)
                    }
                    Text(viewModel.isLoading ? "Signing in..." : "Sign In")
                }
                .frame(maxWidth: .infinity)
                .primaryButtonStyle()
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.isValid || viewModel.isLoading)
            .opacity(viewModel.isValid && !viewModel.isLoading ? 1 : 0.6)
        }
        .frame(maxWidth: 320)
    }
    
    // MARK: - Footer
    
    private var footerView: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            // Security Badge
            HStack(spacing: AppTheme.Spacing.xs) {
                Image(systemName: "lock.shield.fill")
                    .foregroundColor(.green)
                Text("End-to-end encrypted")
                    .font(AppTheme.Typography.caption2)
                    .foregroundColor(AppTheme.Colors.tertiaryText)
            }
            
            // Version
            Text("Version 1.0")
                .font(AppTheme.Typography.caption2)
                .foregroundColor(AppTheme.Colors.tertiaryText)
        }
        .padding(.bottom, AppTheme.Spacing.lg)
    }
}

// MARK: - Preview

#Preview {
    LoginView()
}
