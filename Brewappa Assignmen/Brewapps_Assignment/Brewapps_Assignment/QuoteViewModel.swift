//
//  QuoteViewModel.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import Foundation
import Combine
import Supabase

@MainActor
class QuoteViewModel: ObservableObject {
    @Published var quotes: [Quote] = []
    @Published var quote: Quote?
    @Published var error: String?
    @Published var favorites: [Quote] = []
    @Published var isLoading = false
    @Published var searchText: String = ""
    @Published var selectedCategory: String? = nil
    @Published var categories: [String] = []
    @Published var filteredQuotes: [Quote] = []
    @Published var allQuotesForCounting: [Quote] = []

    private let service = QuoteService()
    private var currentUserId: UUID?

    func setUserId(_ userId: UUID?) {
        currentUserId = userId
    }

    func loadAllQuotes(ignoreCategoryFilter: Bool = false) async {
        // Prevent multiple simultaneous loads
        guard !isLoading else { return }
        isLoading = true
        error = nil
        
        do {
            // Fetch quotes with category filter if selected (unless ignoreCategoryFilter is true)
            let categoryToUse = ignoreCategoryFilter ? nil : selectedCategory
            let newQuotes = try await service.fetchAllQuotes(category: categoryToUse)
            
            // Only update if quotes actually changed to prevent unnecessary view updates
            let newIds = Set(newQuotes.map { $0.id })
            let currentIds = Set(quotes.map { $0.id })
            if newIds != currentIds {
                quotes = newQuotes
                // Initialize filteredQuotes with all quotes, then apply search filter
                filteredQuotes = newQuotes
                applyFilters()
            }
        } catch {
            self.error = error.localizedDescription
            print("❌ Error loading quotes: \(error.localizedDescription)")
        }
        isLoading = false
    }
    
    func loadCategories() async {
        // Only load if categories are empty to avoid unnecessary reloads
        guard categories.isEmpty else { return }
        do {
            categories = try await service.fetchCategories()
            print("✅ Loaded \(categories.count) categories: \(categories)")
        } catch {
            print("⚠️ Failed to load categories: \(error.localizedDescription)")
            // Don't set error for categories - it's not critical
        }
    }
    
    func applyFilters() {
        var filtered = quotes
        
        // Apply search filter (category filter is applied at database level)
        if !searchText.isEmpty {
            let searchLower = searchText.lowercased()
            filtered = filtered.filter { quote in
                quote.content.lowercased().contains(searchLower) ||
                quote.author.lowercased().contains(searchLower)
            }
        }
        
        // Only update if changed to prevent unnecessary view updates
        let filteredIds = Set(filtered.map { $0.id })
        let currentIds = Set(filteredQuotes.map { $0.id })
        if filteredIds != currentIds {
            filteredQuotes = filtered
        }
    }
    
    func setCategory(_ category: String?) {
        guard selectedCategory != category else { return } // Prevent unnecessary reloads
        selectedCategory = category
        // Reload quotes from database with category filter
        Task {
            await loadAllQuotes()
        }
    }
    
    func setSearchText(_ text: String) {
        searchText = text
        // Apply filters immediately for real-time search
        applyFilters()
    }
    
    func loadQuote() async {
        isLoading = true
        error = nil
        do {
            quote = try await service.fetchRandomQuote()
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func loadFavorites() async {
        guard let userId = currentUserId else { return }
        do {
            favorites = try await service.fetchFavorites(userId: userId)
        } catch {
            // Don't show error for favorites loading - just log it
            // This prevents UI errors when favorites can't be loaded
            print("⚠️ Failed to load favorites: \(error.localizedDescription)")
            // Keep existing favorites if loading fails
        }
    }
    
    func toggleFavorite(for quote: Quote) async {
        guard let userId = currentUserId else { 
            error = "Please log in to add favorites"
            return 
        }
        
        let isFavorite = favorites.contains { $0.id == quote.id }
        
        // Optimistic update - update UI immediately
        if isFavorite {
            favorites.removeAll { $0.id == quote.id }
        } else {
            favorites.append(quote)
        }
        
        do {
            if isFavorite {
                try await service.removeFavorite(userId: userId, quoteId: quote.id)
            } else {
                try await service.addFavorite(userId: userId, quoteId: quote.id)
            }
            // Reload favorites to ensure sync with server, but don't wait for it
            Task {
                await loadFavorites()
            }
        } catch {
            // Revert optimistic update on error
            if isFavorite {
                favorites.append(quote)
            } else {
                favorites.removeAll { $0.id == quote.id }
            }
            // Don't set error for duplicate favorites - it's not really an error
            let errorString = error.localizedDescription.lowercased()
            if !errorString.contains("duplicate") && 
               !errorString.contains("unique") && 
               !errorString.contains("23505") {
                print("❌ Failed to update favorite: \(error.localizedDescription)")
                // Don't show error to user for better UX
            }
        }
    }
    
    func isFavorite(_ quote: Quote) -> Bool {
        favorites.contains { $0.id == quote.id }
    }
    
    func refreshFavorites() async {
        guard let userId = currentUserId else { return }
        await loadFavorites()
    }
    
    func addQuote(content: String, author: String, category: String?) async throws {
        isLoading = true
        error = nil
        
        do {
            let newQuote = try await service.addQuote(content: content, author: author, category: category)
            // Add to quotes list
            quotes.insert(newQuote, at: 0)
            filteredQuotes.insert(newQuote, at: 0)
            
            // Reload categories to include new category if needed
            if let category = category, !category.isEmpty {
                await loadCategories()
            }
            
            // Reload all quotes to ensure consistency
            await loadAllQuotes(ignoreCategoryFilter: false)
        } catch {
            self.error = error.localizedDescription
            throw error
        }
        
        isLoading = false
    }
    
    func updateQuote(id: UUID, content: String, author: String, category: String?) async throws {
        isLoading = true
        error = nil
        
        do {
            let updatedQuote = try await service.updateQuote(id: id, content: content, author: author, category: category)
            
            // Update in quotes list
            if let index = quotes.firstIndex(where: { $0.id == id }) {
                quotes[index] = updatedQuote
            }
            
            // Update in filtered quotes
            if let index = filteredQuotes.firstIndex(where: { $0.id == id }) {
                filteredQuotes[index] = updatedQuote
            }
            
            // Update in favorites if present
            if let index = favorites.firstIndex(where: { $0.id == id }) {
                favorites[index] = updatedQuote
            }
            
            // Reload categories to include new category if needed
            if let category = category, !category.isEmpty {
                await loadCategories()
            }
            
            // Reload all quotes to ensure consistency
            await loadAllQuotes(ignoreCategoryFilter: false)
        } catch {
            self.error = error.localizedDescription
            throw error
        }
        
        isLoading = false
    }
    
    func deleteQuote(id: UUID) async throws {
        isLoading = true
        error = nil
        
        do {
            try await service.deleteQuote(id: id)
            
            // Remove from quotes list
            quotes.removeAll { $0.id == id }
            
            // Remove from filtered quotes
            filteredQuotes.removeAll { $0.id == id }
            
            // Remove from favorites if present
            favorites.removeAll { $0.id == id }
            
            // Reload all quotes to ensure consistency
            await loadAllQuotes(ignoreCategoryFilter: false)
        } catch {
            self.error = error.localizedDescription
            throw error
        }
        
        isLoading = false
    }
}
