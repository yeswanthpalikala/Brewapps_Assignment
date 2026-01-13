//
//  AuthView.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import SwiftUI

struct AuthView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var showPassword = false
    @State private var showSignUp = false
    @State private var showResetPassword = false

    var body: some View {
        ZStack {
            // Gradient Background
            LinearGradient(
                colors: [Color.white, Color(red: 0.95, green: 0.93, blue: 0.98)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    
                    if showResetPassword {
                        ResetPasswordView(viewModel: viewModel, onBack: {
                            showResetPassword = false
                        })
                    } else if showSignUp {
                        SignUpView(viewModel: viewModel, onBack: {
                            showSignUp = false
                        })
                    } else {
                        LoginViewContent(
                            viewModel: viewModel,
                            showPassword: $showPassword,
                            onSignUp: { showSignUp = true },
                            onForgotPassword: { showResetPassword = true }
                        )
                    }
                }
            }
        }
        .onAppear {
            Task {
                await viewModel.checkSession()
            }
        }
        .fullScreenCover(isPresented: $viewModel.isLoggedIn) {
            HomeView(viewModel: viewModel)
        }
        .onOpenURL { url in
            // Handle widget deep link even when on auth screen
        }
    }
}

struct LoginViewContent: View {
    @ObservedObject var viewModel: AuthViewModel
    @Binding var showPassword: Bool
    let onSignUp: () -> Void
    let onForgotPassword: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
                .frame(height: 40)
            
            // Greeting
            VStack(spacing: 8) {
                Text("Hello,")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                
                Text("Welcome Back")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.primary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Hello, Welcome Back")
            
            Spacer()
                .frame(height: 20)
            
            // Email Field
            VStack(alignment: .leading, spacing: 8) {
                Text("E-MAIL")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                    .accessibilityHidden(true)
                
                TextField("Enter your email", text: $viewModel.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .accessibilityLabel("Email address")
                    .accessibilityHint("Enter your email address")
            }
            
            // Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("PASSWORD")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                    .accessibilityHidden(true)
                
                HStack {
                    if showPassword {
                        TextField("Enter password", text: $viewModel.password)
                    } else {
                        SecureField("Enter password", text: $viewModel.password)
                    }
                    
                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                            .font(.system(size: 16))
                    }
                    .accessibilityLabel(showPassword ? "Hide password" : "Show password")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .accessibilityLabel("Password")
                .accessibilityHint("Enter your password")
                
                // Forgot Password Link
                HStack {
                    Spacer()
                    Button {
                        onForgotPassword()
                    } label: {
                        Text("Forgot Password?")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    .accessibilityLabel("Forgot Password")
                    .accessibilityHint("Opens password reset screen")
                }
                .padding(.top, 4)
            }
            
            // Error Message
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.system(size: 14))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .accessibilityLabel("Error: \(error)")
            }
            
            // Login Button
            Button {
                Task {
                    await viewModel.login()
                }
            } label: {
                Text("LOG IN")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.purple)
                    .cornerRadius(12)
            }
            .accessibilityLabel("Login button")
            .accessibilityHint("Signs in to your account")
            .padding(.top, 8)
            
            
            // Sign Up Prompt
            HStack(spacing: 4) {
                Text("New to the app?")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Button {
                    onSignUp()
                } label: {
                    Text("Sign Up")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                }
                .accessibilityLabel("Sign Up")
                .accessibilityHint("Opens sign up screen")
            }
            .padding(.top, 32)
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 24)
    }
}

struct SignUpView: View {
    @ObservedObject var viewModel: AuthViewModel
    let onBack: () -> Void
    
    @State private var showPassword = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
                .frame(height: 40)
            
            // Greeting
            VStack(spacing: 8) {
                Text("Hello,")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                
                Text("Create Account")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
                .frame(height: 20)
            
            // Email Field
            VStack(alignment: .leading, spacing: 8) {
                Text("E-MAIL")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                
                TextField("Enter your email", text: $viewModel.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            // Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("PASSWORD")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                
                HStack {
                    if showPassword {
                        TextField("Enter password", text: $viewModel.password)
                    } else {
                        SecureField("Enter password", text: $viewModel.password)
                    }
                    
                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            
            // Error Message
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.system(size: 14))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            // Sign Up Button
            Button {
                Task {
                    await viewModel.signUp()
                }
            } label: {
                Text("SIGN UP")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.purple)
                    .cornerRadius(12)
            }
            .padding(.top, 8)
            
            // Login Prompt
            HStack(spacing: 4) {
                Text("Already have an account?")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Button {
                    onBack()
                } label: {
                    Text("Log In")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                }
            }
            .padding(.top, 32)
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 24)
    }
}

struct ResetPasswordView: View {
    @ObservedObject var viewModel: AuthViewModel
    let onBack: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
                .frame(height: 40)
            
            // Title
            VStack(spacing: 8) {
                Text("Reset")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                
                Text("Password")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
                .frame(height: 20)
            
            // Email Field
            VStack(alignment: .leading, spacing: 8) {
                Text("E-MAIL")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                
                TextField("Enter your email", text: $viewModel.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            // Error/Success Message
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(error.contains("sent") ? .green : .red)
                    .font(.system(size: 14))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            // Send Reset Link Button
            Button {
                Task {
                    await viewModel.resetPassword()
                }
            } label: {
                Text("SEND RESET LINK")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.purple)
                    .cornerRadius(12)
            }
            .padding(.top, 8)
            
            // Back to Login
            Button {
                onBack()
            } label: {
                Text("Back to Login")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding(.top, 32)
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 24)
    }
}
