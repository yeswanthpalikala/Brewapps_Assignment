//
//  HomeViewModel.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import Foundation
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var currentQuote: Quote?
    @Published var isLoading = false
    @Published var error: String?
    @Published var selectedTab: BottomTab = .categories
    @Published var isDarkMode = false
    
    private let quoteService = QuoteService()
    
    enum BottomTab: String, CaseIterable {
        case categories = "CATEGORIES"
        case themes = "THEMES"
        case reminders = "REMINDERS"
        case more = "MORE"
    }
    
    func loadRandomQuote() async {
        isLoading = true
        error = nil
        do {
            currentQuote = try await quoteService.fetchRandomQuote()
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func loadNextQuote() async {
        await loadRandomQuote()
    }
}
