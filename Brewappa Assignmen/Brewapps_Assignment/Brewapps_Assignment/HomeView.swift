//
//  ContentView.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import SwiftUI
import Auth

struct HomeView: View {
    @ObservedObject var viewModel: AuthViewModel
    @StateObject private var quoteVM = QuoteViewModel()
    @StateObject private var quoteOfTheDayVM = QuoteOfTheDayViewModel()
    @State private var selectedTab = 1 // 0: Quotes, 1: Library, 2: Fav, 3: Profile
    @State private var showAddQuoteSheet = false
    @State private var isInitialLoading = true
    @State private var widgetQuoteId: UUID?
    @Environment(\.openURL) private var openURL
    
    var body: some View {
        NavigationView {
            ZStack {
                if isInitialLoading {
                    // Loading Screen
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading...")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground))
                    .accessibilityLabel("Loading app data")
                } else {
                    VStack(spacing: 0) {
                        // Main Content
                        if selectedTab == 0 {
                            QuoteView(vm: quoteVM, authViewModel: viewModel)
                        } else if selectedTab == 1 {
                            LibraryView(viewModel: viewModel, quoteVM: quoteVM, quoteOfTheDayVM: quoteOfTheDayVM, selectedTab: $selectedTab)
                        } else if selectedTab == 2 {
                            FavoritesView(vm: quoteVM)
                        } else {
                            ProfileView(viewModel: viewModel)
                        }
                        
                        // Bottom Navigation Bar
                        BottomNavigationBar(selectedTab: $selectedTab, onAddQuote: {
                            showAddQuoteSheet = true
                        })
                    }
                }
            }
        }
        .sheet(isPresented: $showAddQuoteSheet) {
            AddQuoteView(viewModel: quoteVM)
        }
        .task {
            // Load all data before showing the screen
            await loadAllData()
            isInitialLoading = false
        }
        .onChange(of: selectedTab) { oldValue, newTab in
            // Reload favorites when switching to Fav tab
            if newTab == 2, let userId = viewModel.currentUser?.id {
                quoteVM.setUserId(userId)
                Task {
                    await quoteVM.loadFavorites()
                }
            }
        }
        .onOpenURL { url in
            // Handle widget deep link
            handleWidgetDeepLink(url: url)
        }
    }
    
    private func loadAllData() async {
        // Load user profile
        await viewModel.loadUserProfile()
        
        // Load quotes data
        await quoteVM.loadCategories()
        await quoteVM.loadAllQuotes(ignoreCategoryFilter: true)
        
        // Load favorites if user is logged in
        if let userId = viewModel.currentUser?.id {
            quoteVM.setUserId(userId)
            await quoteVM.loadFavorites()
        }
        
        // Load quote of the day
        await quoteOfTheDayVM.loadQuoteOfTheDay()
        
        // If opened from widget, navigate to Library tab
        if widgetQuoteId != nil {
            selectedTab = 1
            widgetQuoteId = nil // Reset after navigation
        }
    }
    
    private func handleWidgetDeepLink(url: URL) {
        // Handle widget deep link
        if url.scheme == Constants.DeepLink.scheme && url.host == Constants.DeepLink.host {
            let pathComponents = url.pathComponents
            if pathComponents.count > 1, let quoteIdString = pathComponents.last,
               let quoteId = UUID(uuidString: quoteIdString) {
                // Store quote ID and navigate to Library tab
                widgetQuoteId = quoteId
                selectedTab = 1 // Navigate to Library tab where Quote of the Day is displayed
                
                // Ensure data is loaded if not already
                if !isInitialLoading {
                    Task {
                        await quoteOfTheDayVM.loadQuoteOfTheDay()
                    }
                }
            }
        }
    }
    }


struct LibraryView: View {
    @ObservedObject var viewModel: AuthViewModel
    @ObservedObject var quoteVM: QuoteViewModel
    @ObservedObject var quoteOfTheDayVM: QuoteOfTheDayViewModel
    @State private var showShareSheet = false
    @State private var selectedQuote: Quote?
    @Binding var selectedTab: Int
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                HStack {
                    Text("Library")
                        .font(.system(size: 34, weight: .bold))
                        .accessibilityAddTraits(.isHeader)
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                // Quote of the Day Section - Prominently Displayed
                if let quoteOfTheDay = quoteOfTheDayVM.quoteOfTheDay {
                    QuoteOfTheDayCard(quote: quoteOfTheDay, viewModel: quoteOfTheDayVM, authViewModel: viewModel, quoteVM: quoteVM)
                        .padding(.horizontal)
                }
                
                // MY COLLECTIONS Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("MY COLLECTIONS")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal)
                        .accessibilityAddTraits(.isHeader)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            // All Favorites Collection
                            Button {
                                // Navigate to Fav screen (tab 2)
                                selectedTab = 2
                            } label: {
                                CollectionCard(
                                    icon: "heart.fill",
                                    title: "All Favorites",
                                    itemCount: quoteVM.favorites.count,
                                    color: Color.primary
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("All Favorites collection")
                            .accessibilityHint("Opens favorites screen")
                            
                            // Category-based Collections
                            ForEach(quoteVM.categories, id: \.self) { category in
                                let categoryCount = quoteVM.quotes.filter { 
                                    $0.category?.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) == category.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                                }.count
                                
                                Button {
                                    // Navigate to Quotes tab and filter by category
                                    selectedTab = 0
                                    // Small delay to ensure tab switch happens first
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        quoteVM.setCategory(category)
                                    }
                                } label: {
                                    CollectionCard(
                                        icon: categoryIcon(for: category),
                                        title: category,
                                        itemCount: categoryCount,
                                        color: categoryColor(for: category)
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("\(category) collection")
                                .accessibilityHint("Opens quotes filtered by \(category) category")
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // RECENT SAVES Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("RECENT SAVES")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal)
                        .accessibilityAddTraits(.isHeader)
                    
                    if quoteVM.favorites.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "heart.slash")
                                .font(.system(size: 40))
                                .foregroundColor(.gray.opacity(0.5))
                                .accessibilityHidden(true)
                            Text("No saved quotes yet")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .accessibilityLabel("No saved quotes yet")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(Array(quoteVM.favorites.prefix(3))) { quote in
                                RecentSaveCard(
                                    quote: quote,
                                    onShare: {
                                        selectedQuote = quote
                                        showShareSheet = true
                                    },
                                    onDelete: {
                                        Task {
                                            await quoteVM.toggleFavorite(for: quote)
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 100) // Space for bottom nav
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let quote = selectedQuote {
                ShareSheet(items: ["\(quote.content)\n- \(quote.author)"])
            }
        }
        .task(id: selectedTab) {
            // Refresh quote of the day when switching to Library tab
            if selectedTab == 1 {
                await quoteOfTheDayVM.loadQuoteOfTheDay()
            }
        }
    }
    
    // Helper function to get icon for category
    func categoryIcon(for category: String) -> String {
        let categoryLower = category.lowercased()
        if categoryLower.contains("motivation") || categoryLower.contains("inspire") {
            return "flame.fill"
        } else if categoryLower.contains("love") {
            return "heart.fill"
        } else if categoryLower.contains("success") || categoryLower.contains("achieve") {
            return "star.fill"
        } else if categoryLower.contains("wisdom") {
            return "brain.head.profile"
        } else if categoryLower.contains("humor") || categoryLower.contains("funny") || categoryLower.contains("joke") {
            return "face.smiling.fill"
        } else {
            return "book.fill"
        }
    }
    
    // Helper function to get color for category
    func categoryColor(for category: String) -> Color {
        let categoryLower = category.lowercased()
        if categoryLower.contains("motivation") || categoryLower.contains("inspire") {
            return Color.orange
        } else if categoryLower.contains("love") {
            return Color.pink
        } else if categoryLower.contains("success") || categoryLower.contains("achieve") {
            return Color.yellow
        } else if categoryLower.contains("wisdom") {
            return Color.blue
        } else if categoryLower.contains("humor") || categoryLower.contains("funny") || categoryLower.contains("joke") {
            return Color.green
        } else {
            return Color.primary
        }
    }
    }


struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.primary : Color.gray.opacity(0.1))
                .cornerRadius(20)
        }
        .accessibilityLabel("\(title) category")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct CollectionCard: View {
    let icon: String
    let title: String
    let itemCount: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(color)
                    .frame(width: 120, height: 120)
                
                VStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                    
                    Text("\(itemCount) items")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(color.opacity(0.8))
                        .clipShape(Capsule())
                }
            }
            
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.primary)
                .padding(.top, 8)
                .accessibilityLabel("\(title) collection with \(itemCount) items")
        }
        .frame(width: 120)
    }
}

struct RecentSaveCard: View {
    let quote: Quote
    let onShare: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(quote.content)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)
                    .lineLimit(3)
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

struct BottomNavigationBar: View {
    @Binding var selectedTab: Int
    let onAddQuote: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            TabButton(
                icon: "house.fill",
                label: "Quotes",
                isSelected: selectedTab == 0,
                action: { selectedTab = 0 }
            )
            
            TabButton(
                icon: "folder.fill",
                label: "Library",
                isSelected: selectedTab == 1,
                action: { selectedTab = 1 }
            )
            
            // Center Add Button
            Button {
                onAddQuote()
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.primary)
                    .frame(width: 60, height: 60)
                    .background(Color(.systemBackground))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: -2)
            }
            .accessibilityLabel("Add quote")
            .accessibilityHint("Opens form to add a new quote")
            
            TabButton(
                icon: "bookmark.fill",
                label: "Fav",
                isSelected: selectedTab == 2,
                action: { selectedTab = 2 }
            )
            
            TabButton(
                icon: "person.circle.fill",
                label: "Profile",
                isSelected: selectedTab == 3,
                action: { selectedTab = 3 }
            )
        }
        .frame(height: 60)
        .background(Color(.systemBackground))
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(Color.gray.opacity(0.3)),
            alignment: .top
        )
    }
}

struct TabButton: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .primary : .gray)
                
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(isSelected ? .primary : .gray)
            }
            .frame(maxWidth: .infinity)
        }
        .accessibilityLabel(label)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}



