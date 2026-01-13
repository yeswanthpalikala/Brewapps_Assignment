//
//  EditQuoteView.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import SwiftUI

struct EditQuoteView: View {
    let quote: Quote
    @ObservedObject var viewModel: QuoteViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var content: String
    @State private var author: String
    @State private var selectedCategory: String?
    @State private var customCategory: String = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String? = nil
    
    init(quote: Quote, viewModel: QuoteViewModel) {
        self.quote = quote
        self.viewModel = viewModel
        _content = State(initialValue: quote.content)
        _author = State(initialValue: quote.author)
        _selectedCategory = State(initialValue: quote.category)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Quote Details")) {
                    TextField("Quote content", text: $content, axis: .vertical)
                        .lineLimit(5...10)
                        .accessibilityLabel("Quote content")
                    
                    TextField("Author name", text: $author)
                        .accessibilityLabel("Author name")
                }
                
                Section(header: Text("Category")) {
                    Picker("Category", selection: $selectedCategory) {
                        Text("None").tag(String?.none)
                        ForEach(viewModel.categories, id: \.self) { category in
                            Text(category).tag(String?(category))
                        }
                        Text("Custom").tag(String?("__custom__"))
                    }
                    .accessibilityLabel("Category picker")
                    
                    if selectedCategory == "__custom__" {
                        TextField("Enter custom category", text: $customCategory)
                            .accessibilityLabel("Custom category")
                    }
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .accessibilityLabel("Error: \(error)")
                    }
                }
            }
            .navigationTitle("Edit Quote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .accessibilityLabel("Cancel")
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveQuote()
                    }
                    .disabled(isSubmitting || content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel("Save quote")
                    .accessibilityHint(isSubmitting ? "Saving quote" : "Saves the edited quote")
                }
            }
            .overlay {
                if isSubmitting {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.white)
                    }
                    .accessibilityLabel("Saving quote")
                }
            }
            .task {
                await viewModel.loadCategories()
            }
        }
    }
    
    private func saveQuote() {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please fill in all required fields"
            return
        }
        
        isSubmitting = true
        errorMessage = nil
        
        let category: String?
        if selectedCategory == "__custom__" {
            category = customCategory.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : customCategory.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            category = selectedCategory
        }
        
        Task {
            do {
                try await viewModel.updateQuote(
                    id: quote.id,
                    content: content.trimmingCharacters(in: .whitespacesAndNewlines),
                    author: author.trimmingCharacters(in: .whitespacesAndNewlines),
                    category: category
                )
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                isSubmitting = false
            }
        }
    }
}
