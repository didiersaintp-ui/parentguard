//
//  AuthenticationView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct AuthenticationView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var isLoginMode = true
    @State private var email = ""
    @State private var password = ""
    @State private var name = ""
    @State private var showingPassword = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Logo and Title
                    logoSection

                    // Form
                    formSection

                    // Primary Action Button
                    actionButton

                    // Mode Toggle
                    modeToggle

                    // Biometric Login (if available)
                    if !isLoginMode {
                        biometricSection
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle(isLoginMode ? "Welcome Back" : "Get Started")
            .navigationBarTitleDisplayMode(.large)
            .disabled(authManager.isLoading)
        }
        .alert("Error", isPresented: .constant(authManager.error != nil)) {
            Button("OK") {
                authManager.error = nil
            }
        } message: {
            Text(authManager.error ?? "")
        }
    }

    private var logoSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "shield.checkered")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("ParentGuard")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Protect your family, empower your children")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical)
    }

    private var formSection: some View {
        VStack(spacing: 16) {
            if !isLoginMode {
                TextField("Full Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.name)
                    .autocapitalization(.words)
            }

            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder)
                .textContentType(.emailAddress)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)

            HStack {
                if showingPassword {
                    TextField("Password", text: $password)
                        .textContentType(isLoginMode ? .password : .newPassword)
                } else {
                    SecureField("Password", text: $password)
                        .textContentType(isLoginMode ? .password : .newPassword)
                }

                Button {
                    showingPassword.toggle()
                } label: {
                    Image(systemName: showingPassword ? "eye.slash" : "eye")
                        .foregroundColor(.secondary)
                }
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(8)

            if isLoginMode {
                HStack {
                    Spacer()
                    Button("Forgot Password?") {
                        // Handle forgot password
                    }
                    .font(.subheadline)
                }
            }
        }
    }

    private var actionButton: some View {
        Button {
            Task {
                if isLoginMode {
                    await authManager.login(email: email, password: password)
                } else {
                    await authManager.register(email: email, password: password, name: name)
                }
            }
        } label: {
            HStack {
                if authManager.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(isLoginMode ? "Sign In" : "Create Account")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isFormValid ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!isFormValid || authManager.isLoading)
    }

    private var modeToggle: some View {
        Button {
            withAnimation {
                isLoginMode.toggle()
                email = ""
                password = ""
                name = ""
            }
        } label: {
            HStack {
                Text(isLoginMode ? "Don't have an account?" : "Already have an account?")
                    .foregroundColor(.secondary)
                Text(isLoginMode ? "Sign Up" : "Sign In")
                    .fontWeight(.semibold)
            }
        }
    }

    private var biometricSection: some View {
        VStack(spacing: 12) {
            Text("or")
                .foregroundColor(.secondary)

            Button {
                Task {
                    let success = await authManager.authenticateWithBiometrics()
                    if success {
                        // Proceed with stored credentials
                        await authManager.checkAuthentication()
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "faceid")
                    Text("Sign in with Face ID")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray6))
                .foregroundColor(.primary)
                .cornerRadius(12)
            }
        }
    }

    private var isFormValid: Bool {
        if isLoginMode {
            return !email.isEmpty && !password.isEmpty
        } else {
            return !email.isEmpty && !password.isEmpty && !name.isEmpty
        }
    }
}

#Preview {
    AuthenticationView()
        .environmentObject(AuthenticationManager.shared)
}
