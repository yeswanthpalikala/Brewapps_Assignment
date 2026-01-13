//
//  QuoteView.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import SwiftUI
import Auth

struct QuoteView: View {
    @ObservedObject var vm: QuoteViewModel
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject private var quoteOfTheDayVM = QuoteOfTheDayViewModel()
    @State private var hasLoadedOnce = false
    
    var body: some View {
        ZStack {
            // Only show full loading screen on initial load
            if vm.isLoading && !hasLoadedOnce && vm.quotes.isEmpty {
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Loading quotes...")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .accessibilityLabel("Loading quotes")
            } else if let error = vm.error {
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                        .accessibilityHidden(true)
                    
                    Text("Error loading quotes")
                        .font(.headline)
                        .accessibilityLabel("Error loading quotes")
                    
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .accessibilityLabel("Error message: \(error)")
                    
                    Button {
                        Task {
                            await vm.loadAllQuotes()
                        }
                    } label: {
                        Text("Try Again")
                            .font(.body)
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Try again button")
                    .accessibilityHint("Retries loading quotes")
                }
                .padding()
            } else if vm.quotes.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "quote.bubble")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                        .accessibilityHidden(true)
                    
                    Text("No quotes available")
                        .font(.headline)
                        .foregroundColor(.gray)
                        .accessibilityLabel("No quotes available")
                    
                    Text("Check back later for new quotes")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Check back later for new quotes")
                }
            } else {
                VStack(spacing: 0) {
                    // Search Bar with Filter
                    HStack(spacing: 12) {
                        // Search Field
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                                .accessibilityHidden(true)
                            
                            TextField("Search quotes or authors...", text: $vm.searchText)
                                .textFieldStyle(.plain)
                                .onChange(of: vm.searchText) { oldValue, newValue in
                                    vm.setSearchText(newValue)
                                }
                                .accessibilityLabel("Search quotes")
                                .accessibilityHint("Type to search quotes by content or author")
                            
                            if !vm.searchText.isEmpty {
                                Button {
                                    vm.searchText = ""
                                    vm.setSearchText("")
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.gray)
                                }
                                .accessibilityLabel("Clear search")
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        
                        // Filter Dropdown Button
                        Menu {
                            Button {
                                vm.setCategory(nil)
                            } label: {
                                HStack {
                                    Text("All Categories")
                                    if vm.selectedCategory == nil {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                            
                            Divider()
                            
                            ForEach(vm.categories, id: \.self) { category in
                                Button {
                                    vm.setCategory(category)
                                } label: {
                                    HStack {
                                        Text(category)
                                        if vm.selectedCategory == category {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "line.3.horizontal.decrease.circle")
                                    .font(.system(size: 18))
                                if let selectedCategory = vm.selectedCategory {
                                    Text(selectedCategory)
                                        .font(.subheadline)
                                        .lineLimit(1)
                                } else {
                                    Text("Filter")
                                        .font(.subheadline)
                                }
                            }
                            .foregroundColor(.primary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        }
                        .accessibilityLabel("Filter by category")
                        .accessibilityHint("Opens category filter dropdown")
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    ScrollView {
                        LazyVStack(spacing: 20) {
                            if vm.filteredQuotes.isEmpty && !vm.searchText.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray.opacity(0.5))
                                        .accessibilityHidden(true)
                                    Text("No quotes found")
                                        .font(.headline)
                                        .foregroundColor(.gray)
                                        .accessibilityLabel("No quotes found")
                                    Text("Try a different search term")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .accessibilityLabel("Try a different search term")
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                            } else {
                                ForEach(vm.filteredQuotes.isEmpty ? vm.quotes : vm.filteredQuotes) { quote in
                                    QuoteCard(
                                        quote: quote,
                                        viewModel: vm,
                                        showFavoriteButton: authViewModel.currentUser?.id != nil
                                    )
                                }
                            }
                        }
                        .padding()
                        .padding(.bottom, 100) // Space for bottom nav
                    }
                    .accessibilityLabel("Quotes list")
                    .overlay(alignment: .top) {
                        // Subtle loading indicator at top when loading after initial load
                        if vm.isLoading && hasLoadedOnce {
                            ProgressView()
                                .padding(.top, 8)
                                .background(Color(.systemBackground).opacity(0.8))
                        }
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
        .refreshable {
            if let userId = authViewModel.currentUser?.id {
                vm.setUserId(userId)
                await vm.loadFavorites()
            }
            await vm.loadAllQuotes()
        }
        .task {
            // Load data only once when view appears
            if let userId = authViewModel.currentUser?.id {
                vm.setUserId(userId)
                await vm.loadCategories()
                await vm.loadFavorites()
                await vm.loadAllQuotes()
            } else {
                await vm.loadCategories()
                await vm.loadAllQuotes()
            }
            await quoteOfTheDayVM.loadQuoteOfTheDay()
            hasLoadedOnce = true
        }
    }
}

struct QuoteCard: View {
    let quote: Quote
    @ObservedObject var viewModel: QuoteViewModel
    let showFavoriteButton: Bool
    @State private var showShareSheet = false
    @State private var showEditSheet = false
    
    var isFavorite: Bool {
        viewModel.isFavorite(quote)
    }
    
    var shareText: String {
        "\(quote.content)\n- \(quote.author)"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Quote Content with decorative quote marks
            HStack(alignment: .top, spacing: 12) {
                Text("")
                    .font(.system(size: 40, weight: .bold, design: .serif))
                    .foregroundColor(.gray.opacity(0.3))
                    .accessibilityHidden(true)
                
                Text(quote.content)
                    .font(.title3)
                    .fontWeight(.medium)
                    .italic()
                    .multilineTextAlignment(.leading)
                    .foregroundColor(.primary)
                    .accessibilityLabel("Quote: \(quote.content)")
                
                Spacer()
                
                // Edit Button - Top Right Corner
                if showFavoriteButton {
                    Button {
                        showEditSheet = true
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                            .padding(8)
                            .background(Color.primary.opacity(0.1))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Edit quote")
                    .accessibilityHint("Opens form to edit this quote")
                }
            }
            
            // Author
            HStack {
                Spacer()
                Text("- \(quote.author)")
                    .font(.headline)
                    .foregroundColor(.gray)
                    .accessibilityLabel("Author: \(quote.author)")
            }
            
            // Action Buttons
            HStack(spacing: 12) {
                // Share Button
                Button {
                    showShareSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .medium))
                        Text("Share")
                            .font(.subheadline)
                    }
                    .foregroundColor(.blue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Share quote")
                .accessibilityHint("Opens share sheet to share this quote")
                
                Spacer()
                
                // Delete Button (show for all quotes if logged in)
                if showFavoriteButton {
                    Button {
                        Task { @MainActor in
                            do {
                                try await viewModel.deleteQuote(id: quote.id)
                            } catch {
                                print("❌ Error deleting quote: \(error.localizedDescription)")
                            }
                        }
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.red)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Delete quote")
                    .accessibilityHint("Permanently deletes this quote from the database")
                }
                
                // Favorite Button
                if showFavoriteButton {
                    Button {
                        Task { @MainActor in
                            await viewModel.toggleFavorite(for: quote)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .font(.system(size: 16, weight: .medium))
                            Text(isFavorite ? "Favorited" : "Favorite")
                                .font(.subheadline)
                        }
                        .foregroundColor(isFavorite ? .red : .gray)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(isFavorite ? Color.red.opacity(0.1) : Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
                    .accessibilityValue(isFavorite ? "Favorited" : "Not favorited")
                    .accessibilityHint("Toggles favorite status for this quote")
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        )
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [shareText])
        }
        .sheet(isPresented: $showEditSheet) {
            EditQuoteView(quote: quote, viewModel: viewModel)
        }
    }
}

struct FavoritesView: View {
    @ObservedObject var vm: QuoteViewModel
    @State private var showShareSheet = false
    @State private var selectedQuote: Quote?
    @State private var searchText = ""
    @State private var selectedCategory: String?
    
    var filteredFavorites: [Quote] {
        var filtered = vm.favorites
        
        // Apply search filter
        if !searchText.isEmpty {
            let searchLower = searchText.lowercased()
            filtered = filtered.filter { quote in
                quote.content.lowercased().contains(searchLower) ||
                quote.author.lowercased().contains(searchLower)
            }
        }
        
        // Apply category filter
        if let category = selectedCategory, !category.isEmpty {
            filtered = filtered.filter { quote in
                quote.category?.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) == category.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        
        return filtered
    }
    
    var favoriteCategories: [String] {
        let categories = vm.favorites.compactMap { $0.category }
            .filter { !$0.isEmpty }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        return Array(Set(categories)).sorted()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Title Header (matching Library screen)
            HStack {
                Text("Fav")
                    .font(.system(size: 34, weight: .bold))
                    .accessibilityAddTraits(.isHeader)
                
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            // Search Bar with Filter
            HStack(spacing: 12) {
                // Search Field
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                        .accessibilityHidden(true)
                    
                    TextField("Search favorites...", text: $searchText)
                        .textFieldStyle(.plain)
                        .accessibilityLabel("Search favorites")
                        .accessibilityHint("Type to search favorites by content or author")
                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                        .accessibilityLabel("Clear search")
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                
                // Filter Dropdown Button
                if !favoriteCategories.isEmpty {
                    Menu {
                        Button {
                            selectedCategory = nil
                        } label: {
                            HStack {
                                Text("All Categories")
                                if selectedCategory == nil {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                        
                        Divider()
                        
                        ForEach(favoriteCategories, id: \.self) { category in
                            Button {
                                selectedCategory = category
                            } label: {
                                HStack {
                                    Text(category)
                                    if selectedCategory == category {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                                .font(.system(size: 18))
                            if let selectedCategory = selectedCategory {
                                Text(selectedCategory)
                                    .font(.subheadline)
                                    .lineLimit(1)
                            } else {
                                Text("Filter")
                                    .font(.subheadline)
                            }
                        }
                        .foregroundColor(.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .accessibilityLabel("Filter by category")
                    .accessibilityHint("Opens category filter dropdown")
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            ScrollView {
                VStack(spacing: 12) {
                    if filteredFavorites.isEmpty {
                        VStack(spacing: 16) {
                            if vm.favorites.isEmpty {
                                Image(systemName: "heart.slash")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray)
                                    .accessibilityHidden(true)
                                
                                Text("No favorites yet")
                                    .font(.headline)
                                    .foregroundColor(.gray)
                                    .accessibilityLabel("No favorites yet")
                                
                                Text("Add quotes to your favorites to see them here")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                                    .accessibilityLabel("Add quotes to your favorites to see them here")
                            } else {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray.opacity(0.5))
                                    .accessibilityHidden(true)
                                
                                Text("No favorites found")
                                    .font(.headline)
                                    .foregroundColor(.gray)
                                    .accessibilityLabel("No favorites found")
                                
                                Text("Try a different search term or filter")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                    .accessibilityLabel("Try a different search term or filter")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        ForEach(filteredFavorites) { quote in
                            FavoriteQuoteCard(
                                quote: quote,
                                onShare: {
                                    selectedQuote = quote
                                    showShareSheet = true
                                },
                                onDelete: {
                                    Task {
                                        await vm.toggleFavorite(for: quote)
                                    }
                                }
                            )
                        }
                    }
                }
                .padding()
                .padding(.bottom, 100) // Space for bottom nav
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
        .task {
            await vm.loadFavorites()
        }
        .sheet(isPresented: $showShareSheet) {
            if let quote = selectedQuote {
                ShareSheet(items: ["\(quote.content)\n- \(quote.author)"])
            }
        }
    }
}

struct FavoriteQuoteCard: View {
    let quote: Quote
    let onShare: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(quote.content)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)
                    .lineLimit(nil)
                    .accessibilityLabel("Quote: \(quote.content)")
                
                Text("— \(quote.author)")
                    .font(.system(size: 13))
                    .foregroundColor(.primary)
                    .accessibilityLabel("Author: \(quote.author)")
            }
            
            Spacer()
            
            HStack(spacing: 16) {
                Button {
                    onShare()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18))
                        .foregroundColor(.primary)
                }
                .accessibilityLabel("Share quote")
                .accessibilityHint("Shares the quote via system share sheet")
                
                Button {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 18))
                        .foregroundColor(.red)
                }
                .accessibilityLabel("Delete quote")
                .accessibilityHint("Removes this quote from favorites")
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

struct QuoteOfTheDayCard: View {
    let quote: Quote
    @ObservedObject var viewModel: QuoteOfTheDayViewModel
    @ObservedObject var authViewModel: AuthViewModel
    @ObservedObject var quoteVM: QuoteViewModel
    @State private var showShareSheet = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Quote of the Day")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                        .accessibilityAddTraits(.isHeader)
                    
                    Text(Date().formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Date: \(Date().formatted(date: .abbreviated, time: .omitted))")
                }
                
                Spacer()
                
                // Favorite Button
                if authViewModel.currentUser?.id != nil {
                    Button {
                        Task {
                            await quoteVM.toggleFavorite(for: quote)
                        }
                    } label: {
                        Image(systemName: quoteVM.isFavorite(quote) ? "heart.fill" : "heart")
                            .font(.system(size: 20))
                            .foregroundColor(quoteVM.isFavorite(quote) ? .red : .gray)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(quoteVM.isFavorite(quote) ? "Remove from favorites" : "Add to favorites")
                }
            }
            
            Divider()
            
            // Quote Content
            VStack(alignment: .leading, spacing: 12) {
                Text(quote.content)
                    .font(.title2)
                    .fontWeight(.medium)
                    .italic()
                    .foregroundColor(.primary)
                    .accessibilityLabel("Quote: \(quote.content)")
                
                HStack {
                    Spacer()
                    Text("— \(quote.author)")
                        .font(.headline)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Author: \(quote.author)")
                }
            }
            
            // Action Buttons
            HStack(spacing: 16) {
                Button {
                    showShareSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .medium))
                        Text("Share")
                            .font(.subheadline)
                    }
                    .foregroundColor(.blue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Share quote")
                
                Spacer()
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
        )
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: ["\(quote.content)\n- \(quote.author)"])
        }
    }
}
