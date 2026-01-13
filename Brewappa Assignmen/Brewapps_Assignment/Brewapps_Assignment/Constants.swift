//
//  Constants.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import Foundation

struct Constants {
    
    // MARK: - App Information
    struct App {
        static let name = "Brewapps Assignment"
        static let bundleIdentifier = "Yeswanth-Demo.Brewapps-Assignment"
        static let urlScheme = "brewapps"
    }
    
    // MARK: - Database
    struct Database {
        static let quotesTable = "quotes"
        static let favoritesTable = "favorites"
        static let quotesSchema = "public"
    }
    
    // MARK: - UserDefaults Keys
    struct UserDefaultsKeys {
        static let notificationTime = "quoteNotificationTime"
        static let notificationEnabled = "quoteNotificationEnabled"
    }
    
    // MARK: - Deep Link
    struct DeepLink {
        static let scheme = "brewapps"
        static let host = "quote"
        static func quoteURL(quoteId: UUID) -> String {
            "\(scheme)://\(host)/\(quoteId.uuidString)"
        }
    }
    
    // MARK: - Notification
    struct Notification {
        static let title = "Quote of the Day"
        static let body = "Check out today's inspiring quote!"
        static let identifier = "quoteOfTheDay_daily"
    }
    
    // MARK: - Default Quotes (for widget offline mode)
    struct DefaultQuotes {
        static let quotes = [
            Quote(id: UUID(), content: "The only way to do great work is to love what you do.", author: "Steve Jobs", category: "Motivation"),
            Quote(id: UUID(), content: "Success is not final, failure is not fatal: it is the courage to continue that counts.", author: "Winston Churchill", category: "Success"),
            Quote(id: UUID(), content: "Believe you can and you're halfway there.", author: "Theodore Roosevelt", category: "Motivation"),
            Quote(id: UUID(), content: "The future belongs to those who believe in the beauty of their dreams.", author: "Eleanor Roosevelt", category: "Wisdom"),
            Quote(id: UUID(), content: "It is during our darkest moments that we must focus to see the light.", author: "Aristotle", category: "Wisdom")
        ]
    }
    
    // MARK: - Error Messages
    struct ErrorMessages {
        static let loginFailed = "Login failed. Please check your credentials."
        static let signupFailed = "Sign up failed. Please try again."
        static let networkError = "Network error. Please check your connection."
        static let invalidEmail = "Please enter a valid email address."
        static let passwordTooShort = "Password must be at least 6 characters."
        static let emailNotConfirmed = "Please confirm your email before logging in."
        static let quoteLoadFailed = "Failed to load quotes. Please try again."
        static let favoriteLoadFailed = "Failed to load favorites."
        static let quoteAddFailed = "Failed to add quote. Please try again."
        static let quoteUpdateFailed = "Failed to update quote. Please try again."
        static let quoteDeleteFailed = "Failed to delete quote. Please try again."
        static let profileUpdateFailed = "Failed to update profile. Please try again."
        static let resetPasswordFailed = "Failed to send reset email. Please try again."
        static let resetPasswordSuccess = "Password reset email sent. Please check your inbox."
        static let logoutFailed = "Failed to logout. Please try again."
        static let sessionExpired = "Your session has expired. Please login again."
        static let unknownError = "An unknown error occurred. Please try again."
    }
    
    // MARK: - Success Messages
    struct SuccessMessages {
        static let accountCreated = "Account created successfully!"
        static let loginSuccess = "Logged in successfully!"
        static let profileUpdated = "Profile updated successfully!"
        static let quoteAdded = "Quote added successfully!"
        static let quoteUpdated = "Quote updated successfully!"
        static let quoteDeleted = "Quote deleted successfully!"
        static let favoriteAdded = "Added to favorites!"
        static let favoriteRemoved = "Removed from favorites!"
    }
    
    // MARK: - UI Strings
    struct UIStrings {
        // Navigation
        static let quotes = "Quotes"
        static let library = "Library"
        static let favorites = "Fav"
        static let profile = "Profile"
        
        // Buttons
        static let login = "Login"
        static let signUp = "Sign Up"
        static let logout = "Logout"
        static let cancel = "Cancel"
        static let save = "Save"
        static let submit = "Submit"
        static let edit = "Edit"
        static let delete = "Delete"
        static let share = "Share"
        static let favorite = "Favorite"
        static let favorited = "Favorited"
        static let addQuote = "Add Quote"
        static let editQuote = "Edit Quote"
        static let tryAgain = "Try Again"
        static let forgotPassword = "Forgot Password?"
        static let backToLogin = "Back to Login"
        static let sendResetLink = "Send Reset Link"
        static let changeAvatar = "Change Avatar"
        static let editProfile = "Edit Profile"
        static let saveChanges = "Save Changes"
        static let settings = "Settings"
        static let done = "Done"
        
        // Labels
        static let email = "Email"
        static let password = "Password"
        static let name = "Name"
        static let author = "Author"
        static let content = "Content"
        static let category = "Category"
        static let allCategories = "All Categories"
        static let filter = "Filter"
        static let search = "Search"
        static let searchQuotes = "Search quotes or authors..."
        static let searchFavorites = "Search favorites..."
        static let customCategory = "Custom"
        static let enterCustomCategory = "Enter custom category"
        static let quoteContent = "Quote content"
        static let authorName = "Author name"
        
        // Sections
        static let quoteDetails = "Quote Details"
        static let myCollections = "MY COLLECTIONS"
        static let recentSaves = "RECENT SAVES"
        static let allFavorites = "All Favorites"
        static let quoteOfTheDay = "Quote of the Day"
        static let dailyQuoteNotifications = "Daily Quote Notifications"
        
        // Messages
        static let loading = "Loading..."
        static let loadingQuotes = "Loading quotes..."
        static let noQuotesAvailable = "No quotes available"
        static let noQuotesFound = "No quotes found"
        static let noFavoritesYet = "No favorites yet"
        static let noFavoritesFound = "No favorites found"
        static let noSavedQuotesYet = "No saved quotes yet"
        static let checkBackLater = "Check back later for new quotes"
        static let tryDifferentSearch = "Try a different search term"
        static let tryDifferentFilter = "Try a different search term or filter"
        static let addQuotesToFavorites = "Add quotes to your favorites to see them here"
        static let errorLoadingQuotes = "Error loading quotes"
        static let pleaseFillAllFields = "Please fill in all required fields"
        
        // Settings
        static let enableNotifications = "Enable Notifications"
        static let notificationTime = "Notification Time"
        static let notificationDescription = "Receive a daily quote notification at your preferred time."
        
        // Placeholders
        static let enterEmail = "Email"
        static let enterPassword = "Password"
        static let enterName = "Enter your name"
        static let enterQuoteContent = "Quote content"
        static let enterAuthorName = "Author name"
    }
    
    // MARK: - Accessibility
    struct Accessibility {
        static let emailField = "Email address"
        static let passwordField = "Password"
        static let loginButton = "Login button"
        static let signUpButton = "Create Account button"
        static let shareQuote = "Share quote"
        static let addToFavorites = "Add to favorites"
        static let removeFromFavorites = "Remove from favorites"
        static let editQuote = "Edit quote"
        static let deleteQuote = "Delete quote"
        static let searchQuotes = "Search quotes"
        static let filterByCategory = "Filter by category"
        static let clearSearch = "Clear search"
    }
}
