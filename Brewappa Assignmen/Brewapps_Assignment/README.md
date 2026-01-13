# Brewapps Assignment - Quote App

A comprehensive iOS app for browsing, managing, and sharing inspirational quotes with daily quote notifications and home screen widgets.

## Features

### ✅ Authentication & User Accounts
- Sign up with email/password
- Login/logout functionality
- Password reset flow
- User profile screen (name, avatar)
- Session persistence (stay logged in)

### ✅ Quote Browsing & Discovery
- Home feed displaying quotes (infinite scroll)
- Browse quotes by category (Motivation, Love, Success, Wisdom, Humor)
- Search quotes by keyword
- Search/filter by author
- Pull-to-refresh functionality
- Loading states and empty states handled gracefully

### ✅ Favorites & Collections
- Save quotes to favorites (heart/bookmark)
- View all favorited quotes in a dedicated screen
- Create custom collections based on categories
- Add/remove quotes from favorites
- Cloud sync — favorites persist across devices when logged in

### ✅ Daily Quote & Notifications
- "Quote of the Day" prominently displayed on Library screen
- Quote of the day changes daily (date-based selection)
- Local push notification for daily quote
- User can set preferred notification time in settings

### ✅ Sharing & Export
- Share quote as text via system share sheet
- Share functionality available on all quote cards

### ✅ Home Screen Widget
- Widget displaying current quote of the day
- Widget updates daily
- Tapping widget opens the app to that quote

## Tech Stack

- **Language**: Swift 5.0
- **Framework**: SwiftUI
- **Backend**: Supabase (Authentication & Database)
- **Architecture**: MVVM (Model-View-ViewModel)
- **Notifications**: UserNotifications Framework
- **Widgets**: WidgetKit

## Project Structure

```
Brewapps_Assignment/
├── Brewapps_Assignment/
│   ├── App/
│   │   └── Brewapps_AssignmentApp.swift      # App entry point
│   │
│   ├── Models/
│   │   └── Quote.swift                       # Quote data model
│   │
│   ├── Services/
│   │   ├── Supabase.swift                    # Supabase client configuration
│   │   ├── QuoteService.swift                # Quote data service
│   │   └── ErrorHandler.swift                # Error handling utilities
│   │
│   ├── ViewModels/
│   │   ├── AuthViewModel.swift               # Authentication logic
│   │   ├── QuoteViewModel.swift              # Quote management logic
│   │   └── QuoteOfTheDayViewModel.swift      # Quote of the day & notifications
│   │
│   ├── Views/
│   │   ├── AuthView.swift                    # Login/Sign up screen
│   │   ├── HomeView.swift                    # Main container with tabs
│   │   ├── QuoteView.swift                   # Quotes browsing screen
│   │   ├── ProfileView.swift                 # User profile screen
│   │   ├── AddQuoteView.swift                # Add quote form
│   │   ├── EditQuoteView.swift               # Edit quote form
│   │   └── SettingsView.swift                # Notification settings
│   │
│   ├── Components/
│   │   └── ShareSheet.swift                  # Share functionality wrapper
│   │
│   ├── Widgets/
│   │   ├── QuoteOfTheDayWidget.swift         # Widget implementation
│   │   └── WidgetBundle.swift                # Widget bundle (in extension)
│   │
│   └── Utilities/
│       └── Constants.swift                   # App constants and strings
│
└── README.md                                  # This file
```

## Setup Instructions

### Prerequisites

- Xcode 15.0 or later
- iOS 17.0+ deployment target
- Supabase account and project

### 1. Clone the Repository

```bash
git clone <repository-url>
cd "Brewappa Assignmen/Brewapps_Assignment"
```

### 2. Supabase Setup

1. Create a Supabase project at [supabase.com](https://supabase.com)
2. Get your project URL and anon key
3. Update `Supabase.swift` with your credentials:

```swift
let supabaseURL = URL(string: "YOUR_SUPABASE_URL")!
let supabaseKey = "YOUR_SUPABASE_ANON_KEY"
```

### 3. Database Setup

Run these SQL commands in your Supabase SQL Editor:

```sql
-- Create quotes table
CREATE TABLE IF NOT EXISTS public.quotes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    content TEXT NOT NULL,
    author TEXT NOT NULL,
    category TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create favorites table
CREATE TABLE IF NOT EXISTS public.favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    quote_id UUID REFERENCES public.quotes(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, quote_id)
);

-- Enable Row Level Security (RLS)
ALTER TABLE public.quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;

-- Create policies for quotes (public read, authenticated write)
CREATE POLICY "Quotes are viewable by everyone" ON public.quotes
    FOR SELECT USING (true);

CREATE POLICY "Users can insert quotes" ON public.quotes
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Users can update quotes" ON public.quotes
    FOR UPDATE USING (auth.role() = 'authenticated');

CREATE POLICY "Users can delete quotes" ON public.quotes
    FOR DELETE USING (auth.role() = 'authenticated');

-- Create policies for favorites
CREATE POLICY "Users can view their own favorites" ON public.favorites
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own favorites" ON public.favorites
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own favorites" ON public.favorites
    FOR DELETE USING (auth.uid() = user_id);

-- Insert sample quotes
INSERT INTO public.quotes (content, author, category) VALUES
('The only way to do great work is to love what you do.', 'Steve Jobs', 'Motivation'),
('Success is not final, failure is not fatal: it is the courage to continue that counts.', 'Winston Churchill', 'Success'),
('Believe you can and you''re halfway there.', 'Theodore Roosevelt', 'Motivation'),
('The future belongs to those who believe in the beauty of their dreams.', 'Eleanor Roosevelt', 'Wisdom'),
('It is during our darkest moments that we must focus to see the light.', 'Aristotle', 'Wisdom');
```

### 4. Configure Authentication

1. In Supabase Dashboard → Authentication → Settings
2. Disable "Enable email confirmations" (for development) or configure email templates
3. Configure password reset settings

### 5. Install Dependencies

The project uses Swift Package Manager. Dependencies should be automatically resolved:
- Supabase Swift SDK

### 6. Configure URL Scheme (for Widget Deep Linking)

Add to your `Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>brewapps</string>
        </array>
    </dict>
</array>
```

### 7. Widget Extension Setup (Optional)

To enable the home screen widget:

1. In Xcode: **File → New → Target → Widget Extension**
2. Name it: `QuoteWidgetExtension`
3. Move `QuoteOfTheDayWidget.swift` and `WidgetBundle.swift` to the extension target
4. Uncomment `@main` in `WidgetBundle.swift`
5. Add `Quote.swift` to both targets (main app and widget extension)
6. Build and run the widget extension

See `WIDGET_SETUP_INSTRUCTIONS.md` for detailed steps.

### 8. Build and Run

1. Open `Brewapps_Assignment.xcodeproj` in Xcode
2. Select your development team in Signing & Capabilities
3. Select a simulator or device
4. Press ⌘R to build and run

## Architecture

### MVVM Pattern

- **Model**: `Quote.swift` - Data structures
- **View**: SwiftUI views (e.g., `QuoteView`, `HomeView`)
- **ViewModel**: Business logic (e.g., `QuoteViewModel`, `AuthViewModel`)
- **Service**: Data layer (e.g., `QuoteService`)

### Key Components

- **Constants.swift**: Centralized string constants and configuration
- **ErrorHandler.swift**: Standardized error handling
- **Services**: Handle all API/database interactions
- **ViewModels**: Manage state and business logic
- **Views**: Present UI and handle user interactions

## Features in Detail

### Quote Management
- Add new quotes with content, author, and category
- Edit existing quotes
- Delete quotes from database
- Search and filter quotes by category

### Favorites System
- Toggle favorites with optimistic updates
- View all favorites in dedicated screen
- Search and filter favorites
- Sync across devices via Supabase

### Daily Quote
- Date-based selection ensures same quote for the day
- Prominently displayed on Library screen
- Updates automatically at midnight

### Notifications
- Local push notifications
- Configurable notification time
- Daily recurring notifications

## Error Handling

The app uses a centralized error handling system:
- `ErrorHandler.swift` provides standardized error processing
- All errors are logged with context
- User-friendly error messages via `Constants.ErrorMessages`

## Constants & Localization

All strings are centralized in `Constants.swift`:
- UI strings
- Error messages
- Success messages
- Configuration values

This makes localization and maintenance easier.

## Testing

### Manual Testing Checklist

- [ ] User registration and login
- [ ] Password reset flow
- [ ] Quote browsing and search
- [ ] Adding/editing/deleting quotes
- [ ] Favorites functionality
- [ ] Daily quote display
- [ ] Notification scheduling
- [ ] Widget display and deep linking
- [ ] Profile management
- [ ] Session persistence

## Troubleshooting

### Common Issues

1. **"Email not confirmed" error**
   - Disable email confirmation in Supabase Auth settings, or
   - Check your email and confirm the account

2. **Widget not showing**
   - Ensure widget files are in a separate Widget Extension target
   - Check that `@main` is only in the Widget Extension target

3. **Database errors**
   - Verify RLS policies are set up correctly
   - Check that tables exist in the `public` schema
   - Ensure Supabase URL and key are correct

4. **Notifications not working**
   - Check notification permissions in iOS Settings
   - Verify notification time is set in app settings

## Future Enhancements

- [ ] Dark mode / Light mode toggle
- [ ] Multiple theme options
- [ ] Font size adjustment
- [ ] Quote card image generation
- [ ] Export quotes to PDF
- [ ] Social sharing with quote cards
- [ ] Offline mode with local caching
- [ ] App Groups for widget data sharing

## License

This project is created for assignment purposes.

## Contact

For questions or issues, please refer to the project documentation or contact the development team.
