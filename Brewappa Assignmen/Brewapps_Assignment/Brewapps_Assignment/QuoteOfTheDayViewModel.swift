//
//  QuoteOfTheDayViewModel.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import Foundation
import Combine
import UserNotifications

@MainActor
class QuoteOfTheDayViewModel: ObservableObject {
    @Published var quoteOfTheDay: Quote?
    @Published var isLoading = false
    @Published var error: String?
    @Published var notificationEnabled = false
    @Published var notificationTime = Date()
    
    private let service = QuoteService()
    private let userDefaults = UserDefaults.standard
    private let notificationTimeKey = Constants.UserDefaultsKeys.notificationTime
    private let notificationEnabledKey = Constants.UserDefaultsKeys.notificationEnabled
    
    init() {
        loadNotificationSettings()
        requestNotificationPermission()
    }
    
    func loadQuoteOfTheDay() async {
        isLoading = true
        error = nil
        
        do {
            quoteOfTheDay = try await service.fetchQuoteOfTheDay()
        } catch {
            self.error = error.localizedDescription
            print("❌ Error loading quote of the day: \(error.localizedDescription)")
        }
        
        isLoading = false
    }
    
    // MARK: - Notification Settings
    
    func loadNotificationSettings() {
        notificationEnabled = userDefaults.bool(forKey: notificationEnabledKey)
        
        if let savedTime = userDefaults.object(forKey: notificationTimeKey) as? Date {
            notificationTime = savedTime
        } else {
            // Default to 8:00 AM
            var components = DateComponents()
            components.hour = 8
            components.minute = 0
            notificationTime = Calendar.current.date(from: components) ?? Date()
        }
    }
    
    func saveNotificationSettings() {
        userDefaults.set(notificationEnabled, forKey: notificationEnabledKey)
        userDefaults.set(notificationTime, forKey: notificationTimeKey)
        scheduleNotification()
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("❌ Notification permission error: \(error.localizedDescription)")
            }
            Task { @MainActor in
                if granted {
                    self.scheduleNotification()
                }
            }
        }
    }
    
    func scheduleNotification() {
        let center = UNUserNotificationCenter.current()
        
        // Remove existing notifications
        center.removeAllPendingNotificationRequests()
        
        guard notificationEnabled else {
            return
        }
        
        // Get notification time components
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: notificationTime)
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = Constants.Notification.title
        content.body = Constants.Notification.body
        content.sound = .default
        content.badge = 1
        
        // Schedule recurring daily notification
        var dateComponents = DateComponents()
        dateComponents.hour = components.hour
        dateComponents.minute = components.minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let identifier = Constants.Notification.identifier
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request) { error in
            if let error = error {
                print("❌ Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("✅ Scheduled daily quote notification at \(components.hour ?? 0):\(components.minute ?? 0)")
            }
        }
    }
    
    func updateNotificationSchedule() {
        scheduleNotification()
    }
}
