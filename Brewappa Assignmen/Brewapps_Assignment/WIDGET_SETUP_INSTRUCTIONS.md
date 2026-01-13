# Widget Setup Instructions

## Why the Widget Isn't Showing

Widgets **MUST** be in a separate **Widget Extension** target to appear in the widget gallery. Currently, the widget files are in the main app target, which won't work.

## Step-by-Step Setup

### 1. Create Widget Extension Target

1. In Xcode, go to **File → New → Target**
2. Select **Widget Extension**
3. Click **Next**
4. Name it: `QuoteWidgetExtension`
5. **IMPORTANT**: 
   - ✅ Check "Include Configuration Intent" (optional, but recommended)
   - ✅ Make sure "Activate" is checked
6. Click **Finish**
7. Xcode will ask to activate the scheme - click **Activate**

### 2. Move Widget Files to Extension Target

1. In Xcode Project Navigator, find:
   - `QuoteOfTheDayWidget.swift`
   - `WidgetBundle.swift`

2. Select both files
3. In the File Inspector (right panel), under **Target Membership**:
   - ✅ Check `QuoteWidgetExtension`
   - ❌ Uncheck `Brewapps_Assignment` (main app target)

### 3. Share Quote Model with Widget

The widget needs access to the `Quote` struct. You have two options:

#### Option A: Share via App Group (Recommended)
1. Add `Quote.swift` to both targets:
   - Select `Quote.swift` in Project Navigator
   - In File Inspector, check both:
     - ✅ `Brewapps_Assignment`
     - ✅ `QuoteWidgetExtension`

#### Option B: Copy Quote to Widget Extension
1. Create a copy of `Quote.swift` in the Widget Extension target
2. Make sure it's only in the Widget Extension target

### 4. Update WidgetBundle.swift

Make sure `WidgetBundle.swift` has `@main` attribute (it should already be there):

```swift
@main
struct QuoteWidgetBundle: WidgetBundle {
    var body: some Widget {
        QuoteOfTheDayWidget()
    }
}
```

### 5. Build and Run

1. Select the **QuoteWidgetExtension** scheme from the scheme dropdown
2. Build the project (⌘B)
3. Run on a device or simulator
4. The widget should now appear in the widget gallery

### 6. Add Widget to Home Screen

1. Long press on home screen
2. Tap the **+** button (top left)
3. Search for "Quote of the Day"
4. Select the widget size (Small, Medium, or Large)
5. Tap **Add Widget**

## Troubleshooting

### Widget Still Not Showing?

1. **Check Target Membership**: Make sure widget files are ONLY in the Widget Extension target
2. **Check @main**: Only one file should have `@main` - the WidgetBundle in the extension
3. **Clean Build Folder**: Product → Clean Build Folder (⇧⌘K)
4. **Restart Xcode**: Sometimes Xcode needs a restart to recognize new targets
5. **Check Deployment Target**: Widget Extension should have iOS 17.0+ deployment target

### Build Errors?

- Make sure `Quote.swift` is accessible to the Widget Extension
- Check that all imports are correct (WidgetKit, SwiftUI)
- Ensure the Widget Extension has the same bundle identifier prefix as the main app

## Testing the Widget

1. Add the widget to your home screen
2. Tap the widget - it should open the app to the Library screen
3. The widget should update daily at midnight

## Notes

- Widgets run in a separate process from the main app
- Widgets have limited memory and execution time
- The widget uses a simplified quote selection (offline) - you can enhance it later to fetch from Supabase using App Groups
