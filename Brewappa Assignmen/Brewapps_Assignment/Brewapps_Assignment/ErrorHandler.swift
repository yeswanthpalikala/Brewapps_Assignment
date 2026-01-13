//
//  ErrorHandler.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import Foundation

enum AppError: LocalizedError {
    case networkError(String)
    case authenticationError(String)
    case databaseError(String)
    case validationError(String)
    case unknownError(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return message.isEmpty ? Constants.ErrorMessages.networkError : message
        case .authenticationError(let message):
            return message.isEmpty ? Constants.ErrorMessages.loginFailed : message
        case .databaseError(let message):
            return message.isEmpty ? Constants.ErrorMessages.quoteLoadFailed : message
        case .validationError(let message):
            return message
        case .unknownError(let message):
            return message.isEmpty ? Constants.ErrorMessages.unknownError : message
        }
    }
    
    static func from(_ error: Error) -> AppError {
        let errorString = error.localizedDescription.lowercased()
        
        if errorString.contains("network") || errorString.contains("connection") || errorString.contains("timeout") {
            return .networkError(error.localizedDescription)
        } else if errorString.contains("auth") || errorString.contains("login") || errorString.contains("password") || errorString.contains("email") {
            return .authenticationError(error.localizedDescription)
        } else if errorString.contains("database") || errorString.contains("query") || errorString.contains("table") {
            return .databaseError(error.localizedDescription)
        } else {
            return .unknownError(error.localizedDescription)
        }
    }
}

struct ErrorHandler {
    static func handle(_ error: Error, defaultMessage: String = Constants.ErrorMessages.unknownError) -> String {
        if let appError = error as? AppError {
            return appError.errorDescription ?? defaultMessage
        }
        
        let appError = AppError.from(error)
        return appError.errorDescription ?? defaultMessage
    }
    
    static func log(_ error: Error, context: String) {
        print("❌ [\(context)] Error: \(error.localizedDescription)")
        if let appError = error as? AppError {
            print("   Type: \(appError)")
        }
    }
}
