//
//  SettingsView.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: QuoteOfTheDayViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Daily Quote Notifications")) {
                    Toggle("Enable Notifications", isOn: $viewModel.notificationEnabled)
                        .onChange(of: viewModel.notificationEnabled) { oldValue, newValue in
                            viewModel.saveNotificationSettings()
                        }
                        .accessibilityLabel("Enable daily quote notifications")
                    
                    if viewModel.notificationEnabled {
                        DatePicker("Notification Time", selection: $viewModel.notificationTime, displayedComponents: .hourAndMinute)
                            .onChange(of: viewModel.notificationTime) { oldValue, newValue in
                                viewModel.saveNotificationSettings()
                            }
                            .accessibilityLabel("Set notification time")
                    }
                }
                
                Section(footer: Text("Receive a daily quote notification at your preferred time.")) {
                    EmptyView()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .accessibilityLabel("Done")
                }
            }
        }
    }
}
