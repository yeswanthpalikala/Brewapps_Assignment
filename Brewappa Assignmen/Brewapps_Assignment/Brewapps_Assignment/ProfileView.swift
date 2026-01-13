//
//  ProfileView.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var viewModel: AuthViewModel
    @StateObject private var quoteOfTheDayVM = QuoteOfTheDayViewModel()
    @State private var editingName: String = ""
    @State private var isEditing = false
    @State private var showImagePicker = false
    @State private var showSettings = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Title Header (matching Library screen)
                HStack {
                    Text("Profile")
                        .font(.system(size: 34, weight: .bold))
                        .accessibilityAddTraits(.isHeader)
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                // Avatar Section
                VStack(spacing: 16) {
                    if let avatarURL = viewModel.avatarURL, !avatarURL.isEmpty {
                        AsyncImage(url: URL(string: avatarURL)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .foregroundColor(.gray)
                        }
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.primary, lineWidth: 3))
                        .accessibilityLabel("Profile picture")
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .foregroundColor(.gray)
                            .frame(width: 120, height: 120)
                            .overlay(Circle().stroke(Color.primary, lineWidth: 3))
                            .accessibilityLabel("Profile picture placeholder")
                    }
                    
                    Button {
                        isEditing = true
                    } label: {
                        Text("Change Avatar")
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                    .accessibilityLabel("Change avatar")
                    .accessibilityHint("Opens options to change your profile picture")
                }
                .padding(.top, 20)
                
                // User Info Section
                VStack(alignment: .leading, spacing: 16) {
                    if isEditing {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Name")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .accessibilityHidden(true)
                            
                            TextField("Enter your name", text: $editingName)
                                .textFieldStyle(.roundedBorder)
                                .accessibilityLabel("Name field")
                                .accessibilityValue(editingName.isEmpty ? "Empty" : editingName)
                                .accessibilityHint("Enter your display name")
                            
                            HStack(spacing: 12) {
                                Button("Cancel") {
                                    editingName = viewModel.userName
                                    isEditing = false
                                }
                                .buttonStyle(.bordered)
                                .frame(maxWidth: .infinity)
                                .accessibilityLabel("Cancel")
                                .accessibilityHint("Cancels editing and discards changes")
                                
                                Button("Save Changes") {
                                    Task {
                                        await viewModel.updateProfile(name: editingName, avatarURL: viewModel.avatarURL)
                                        isEditing = false
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .frame(maxWidth: .infinity)
                                .accessibilityLabel("Save changes")
                                .accessibilityHint("Saves your profile changes")
                            }
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 16) {
                            InfoRow(label: "Name", value: viewModel.userName)
                            InfoRow(label: "Email", value: viewModel.userEmail)
                            
                                Button {
                                    editingName = viewModel.userName
                                    isEditing = true
                                } label: {
                                    HStack {
                                        Image(systemName: "pencil")
                                        Text("Edit Profile")
                                    }
                                    .font(.body)
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                                .accessibilityLabel("Edit Profile")
                                .accessibilityHint("Opens profile editing mode")
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                
                if let error = viewModel.errorMessage, error.contains("Profile updated") {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text(error)
                            .foregroundColor(.green)
                            .font(.caption)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
                    .accessibilityLabel("Success: \(error)")
                }
                
                // Settings Button
                Button {
                    showSettings = true
                } label: {
                    HStack {
                        Image(systemName: "gearshape")
                        Text("Settings")
                    }
                    .font(.body)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.primary.opacity(0.1))
                    .cornerRadius(12)
                }
                .accessibilityLabel("Settings")
                .accessibilityHint("Opens settings for daily quote notifications")
                
                // Logout Button
                Button {
                    Task {
                        await viewModel.logout()
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.right.square")
                        Text("Logout")
                    }
                    .font(.body)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                }
                .accessibilityLabel("Logout")
                .accessibilityHint("Signs out of your account")
                
                Spacer()
            }
            .padding()
            .padding(.bottom, 100) // Space for bottom nav
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
        .sheet(isPresented: $showSettings) {
            SettingsView(viewModel: quoteOfTheDayVM)
        }
        .onAppear {
            editingName = viewModel.userName
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.gray)
                .accessibilityHidden(true)
            Spacer()
            Text(value)
                .font(.body)
                .fontWeight(.medium)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}
