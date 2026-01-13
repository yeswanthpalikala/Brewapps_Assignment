//
//  AddQuoteView.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import SwiftUI

struct AddQuoteView: View {
    @ObservedObject var viewModel: QuoteViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var content: String = ""
    @State private var author: String = ""
    @State private var selectedCategory: String? = nil
    @State private var customCategory: String = ""
    @State private var showCustomCategory = false
    @State private var isSubmitting = false
    @State private var errorMessage: String? = nil
    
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
            .navigationTitle("Add Quote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .accessibilityLabel("Cancel")
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Submit") {
                        submitQuote()
                    }
                    .disabled(isSubmitting || content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel("Submit quote")
                    .accessibilityHint(isSubmitting ? "Submitting quote" : "Submits the quote to add it to the database")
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
                    .accessibilityLabel("Submitting quote")
                }
            }
            .task {
                await viewModel.loadCategories()
            }
        }
    }
    
    private func submitQuote() {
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
                try await viewModel.addQuote(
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
