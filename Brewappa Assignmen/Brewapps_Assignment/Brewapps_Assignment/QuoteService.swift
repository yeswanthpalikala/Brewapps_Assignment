//
//  QuoteService.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import Foundation
import Supabase

class QuoteService {
    func fetchAllQuotes(category: String? = nil) async throws -> [Quote] {
        var query = client
            .from(Constants.Database.quotesTable)
            .select()
        
        // Filter by category if provided
        if let category = category, !category.isEmpty {
            query = query.eq("category", value: category)
        }
        
        let quotes: [Quote] = try await query
            .order("created_at", ascending: false)
            .execute()
            .value

        return quotes
    }
    
    func fetchCategories() async throws -> [String] {
        // Fetch all quotes to extract categories
        let quotes: [Quote] = try await client
            .from(Constants.Database.quotesTable)
            .select()
            .execute()
            .value
        
        // Extract unique, non-empty categories from all quotes
        let categories = quotes.compactMap { quote -> String? in
            guard let category = quote.category,
                  !category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                return nil
            }
            return category.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        return Array(Set(categories)).sorted()
    }
    
    func fetchRandomQuote() async throws -> Quote {
        let quotes = try await fetchAllQuotes()
        
        guard let random = quotes.randomElement() else {
            throw AppError.databaseError(Constants.ErrorMessages.quoteLoadFailed)
        }

        return random
    }
    
    func fetchQuoteOfTheDay() async throws -> Quote {
        let quotes = try await fetchAllQuotes()
        
        guard !quotes.isEmpty else {
            throw AppError.databaseError(Constants.ErrorMessages.quoteLoadFailed)
        }
        
        // Use date-based selection for consistent daily quote
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let daysSinceEpoch = calendar.dateComponents([.day], from: Date(timeIntervalSince1970: 0), to: today).day ?? 0
        
        // Select quote based on day index (ensures same quote for the day)
        let index = daysSinceEpoch % quotes.count
        return quotes[index]
    }
    
    func fetchFavorites(userId: UUID) async throws -> [Quote] {
        struct FavoriteRow: Codable {
            let quote_id: UUID
        }
        
        do {
            // First, get all favorite quote IDs for the user
            let favoriteRows: [FavoriteRow] = try await client
                .from(Constants.Database.favoritesTable)
                .select("quote_id")
                .eq("user_id", value: userId)
                .execute()
                .value
            
            // Extract quote IDs
            let quoteIds = favoriteRows.map { $0.quote_id }
            
            // If no favorites, return empty array
            guard !quoteIds.isEmpty else {
                return []
            }
            
            // Fetch all quotes that match the favorite IDs
            let quotes: [Quote] = try await client
                .from(Constants.Database.quotesTable)
                .select()
                .in("id", values: quoteIds)
                .execute()
                .value
            
            return quotes
        } catch {
            // If there's an error, return empty array instead of throwing
            // This handles cases where the quotes table structure might have changed
            print("⚠️ Error fetching favorites: \(error.localizedDescription)")
            return []
        }
    }
    
    func addFavorite(userId: UUID, quoteId: UUID) async throws {
        struct FavoriteInsert: Codable {
            let user_id: UUID
            let quote_id: UUID
        }
        
        do {
            try await client
                .from(Constants.Database.favoritesTable)
                .insert(FavoriteInsert(user_id: userId, quote_id: quoteId))
                .execute()
        } catch {
            // If it's a duplicate error, that's okay - it's already a favorite
            let errorString = error.localizedDescription.lowercased()
            if errorString.contains("duplicate") || 
               errorString.contains("unique") ||
               errorString.contains("23505") { // PostgreSQL unique violation error code
                // Silently ignore duplicate errors
                return
            }
            throw error
        }
    }
    
    func removeFavorite(userId: UUID, quoteId: UUID) async throws {
        try await client
            .from(Constants.Database.favoritesTable)
            .delete()
            .eq("user_id", value: userId)
            .eq("quote_id", value: quoteId)
            .execute()
    }
    
    func addQuote(content: String, author: String, category: String?) async throws -> Quote {
        struct QuoteInsert: Codable {
            let content: String
            let author: String
            let category: String?
        }
        
        let insert = QuoteInsert(content: content, author: author, category: category)
        
        let quote: Quote = try await client
            .from(Constants.Database.quotesTable)
            .insert(insert)
            .select()
            .single()
            .execute()
            .value
        
        return quote
    }
    
    func updateQuote(id: UUID, content: String, author: String, category: String?) async throws -> Quote {
        struct QuoteUpdate: Codable {
            let content: String
            let author: String
            let category: String?
        }
        
        let update = QuoteUpdate(content: content, author: author, category: category)
        
        let quote: Quote = try await client
            .from(Constants.Database.quotesTable)
            .update(update)
            .eq("id", value: id)
            .select()
            .single()
            .execute()
            .value
        
        return quote
    }
    
    func deleteQuote(id: UUID) async throws {
        try await client
            .from(Constants.Database.quotesTable)
            .delete()
            .eq("id", value: id)
            .execute()
    }
}

