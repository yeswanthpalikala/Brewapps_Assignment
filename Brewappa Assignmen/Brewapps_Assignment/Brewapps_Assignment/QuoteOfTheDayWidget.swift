//
//  QuoteOfTheDayWidget.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import WidgetKit
import SwiftUI
import Intents

struct QuoteOfTheDayWidget: Widget {
    let kind: String = "QuoteOfTheDayWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteOfTheDayTimelineProvider()) { entry in
            QuoteOfTheDayWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Quote of the Day")
        .description("Displays today's inspiring quote")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct QuoteOfTheDayTimelineProvider: TimelineProvider {
    typealias Entry = QuoteOfTheDayEntry
    
    func placeholder(in context: Context) -> QuoteOfTheDayEntry {
        QuoteOfTheDayEntry(
            date: Date(),
            quote: Quote(
                id: UUID(),
                content: "The only way to do great work is to love what you do.",
                author: "Steve Jobs",
                category: "Motivation"
            )
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (QuoteOfTheDayEntry) -> Void) {
        let entry = QuoteOfTheDayEntry(
            date: Date(),
            quote: getQuoteOfTheDay()
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteOfTheDayEntry>) -> Void) {
        var entries: [QuoteOfTheDayEntry] = []
        
        // Get current date
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        
        // Create entry for today
        let todayEntry = QuoteOfTheDayEntry(
            date: startOfDay,
            quote: getQuoteOfTheDay()
        )
        entries.append(todayEntry)
        
        // Schedule next update for tomorrow at midnight
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        let timeline = Timeline(entries: entries, policy: .after(tomorrow))
        completion(timeline)
    }
    
    private func getQuoteOfTheDay() -> Quote {
        // This should match the logic in QuoteService.fetchQuoteOfTheDay()
        // For widget, we'll use a simplified version that works offline
        // In production, you might want to cache quotes in UserDefaults or App Group
        
        // Use date-based selection (same as QuoteService)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let daysSinceEpoch = calendar.dateComponents([.day], from: Date(timeIntervalSince1970: 0), to: today).day ?? 0
        let index = daysSinceEpoch % Constants.DefaultQuotes.quotes.count
        
        return Constants.DefaultQuotes.quotes[index]
    }
}

struct QuoteOfTheDayEntry: TimelineEntry {
    let date: Date
    let quote: Quote
}

struct QuoteOfTheDayWidgetEntryView: View {
    var entry: QuoteOfTheDayTimelineProvider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(quote: entry.quote)
        case .systemMedium:
            MediumWidgetView(quote: entry.quote)
        case .systemLarge:
            LargeWidgetView(quote: entry.quote)
        default:
            SmallWidgetView(quote: entry.quote)
        }
    }
}

struct SmallWidgetView: View {
    let quote: Quote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quote of the Day")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Text(quote.content)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(4)
                .minimumScaleFactor(0.8)
            
            Spacer()
            
            Text("— \(quote.author)")
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(.systemBackground))
        .widgetURL(URL(string: Constants.DeepLink.quoteURL(quoteId: quote.id)))
    }
}

struct MediumWidgetView: View {
    let quote: Quote
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Quote of the Day")
                    .font(.headline)
                    .fontWeight(.bold)
                
                Text(quote.content)
                    .font(.body)
                    .fontWeight(.medium)
                    .lineLimit(5)
                    .minimumScaleFactor(0.9)
                
                Spacer()
                
                Text("— \(quote.author)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(.systemBackground))
        .widgetURL(URL(string: Constants.DeepLink.quoteURL(quoteId: quote.id)))
    }
}

struct LargeWidgetView: View {
    let quote: Quote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quote of the Day")
                .font(.title2)
                .fontWeight(.bold)
            
            Text(quote.content)
                .font(.title3)
                .fontWeight(.medium)
                .italic()
                .lineLimit(8)
                .minimumScaleFactor(0.9)
            
            Spacer()
            
            HStack {
                Spacer()
                Text("— \(quote.author)")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(.systemBackground))
        .widgetURL(URL(string: Constants.DeepLink.quoteURL(quoteId: quote.id)))
    }
}

// Preview
struct QuoteOfTheDayWidget_Previews: PreviewProvider {
    static var previews: some View {
        let sampleQuote = Quote(
            id: UUID(),
            content: "The only way to do great work is to love what you do.",
            author: "Steve Jobs",
            category: "Motivation"
        )
        
        Group {
            QuoteOfTheDayWidgetEntryView(entry: QuoteOfTheDayEntry(date: Date(), quote: sampleQuote))
                .previewContext(WidgetPreviewContext(family: .systemSmall))
            
            QuoteOfTheDayWidgetEntryView(entry: QuoteOfTheDayEntry(date: Date(), quote: sampleQuote))
                .previewContext(WidgetPreviewContext(family: .systemMedium))
            
            QuoteOfTheDayWidgetEntryView(entry: QuoteOfTheDayEntry(date: Date(), quote: sampleQuote))
                .previewContext(WidgetPreviewContext(family: .systemLarge))
        }
    }
}
