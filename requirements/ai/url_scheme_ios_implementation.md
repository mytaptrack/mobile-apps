# iOS URL Scheme Implementation

## Issue
The iOS app was not handling custom URL schemes correctly for `mytaptrack://settings` and `mytaptrack://student` URLs. The app was only printing the URL but not processing it or navigating to the appropriate views.

## Root Cause
1. **AppDelegate.swift** had a placeholder `application(_:open:options:)` method that only printed the URL
2. No URL parsing or routing logic was implemented
3. No navigation handling for different URL schemes
4. The existing SystemConfig and TrackingTargets models had the correct methods but weren't being called

## Solution
1. **AppDelegate.swift**: Implemented proper URL scheme routing:
   ```swift
   func application(_ application: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
       // Parse URL components
       guard let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
             let scheme = components.scheme,
             let host = components.host else {
           return false
       }
       
       // Only handle mytaptrack URLs
       guard scheme == "mytaptrack" else {
           return false
       }
       
       switch host {
       case "config":
           handleConfigUrl(url: url)
           return true
       case "settings":
           handleSettingsUrl(url: url)
           return true
       case "student":
           handleStudentUrl(url: url)
           return true
       default:
           return false
       }
   }
   ```

2. **URL Handler Methods**: Added specific handlers for each URL type:
   - `handleConfigUrl`: Calls `SystemConfig.Instance().loadFromUrl()` and navigates to home
   - `handleSettingsUrl`: Calls `SystemConfig.Instance().loadFromUrl()` and navigates to settings
   - `handleStudentUrl`: Calls `TrackingTargets.Instance().addToken()` and navigates to home

3. **Navigation System**: Implemented NotificationCenter-based navigation:
   ```swift
   extension Notification.Name {
       static let navigateToHome = Notification.Name("navigateToHome")
       static let navigateToSettings = Notification.Name("navigateToSettings")
   }
   ```

4. **ContentView.swift**: Added tab selection binding and notification observers:
   ```swift
   TabView(selection: $tabSelection) {
       // ... tabs with .tag() values
   }
   .onReceive(NotificationCenter.default.publisher(for: .navigateToHome)) { _ in
       tabSelection = 0
   }
   .onReceive(NotificationCenter.default.publisher(for: .navigateToSettings)) { _ in
       tabSelection = 2
   }
   ```

## URL Scheme Patterns
- `mytaptrack://config?http=...&key=...` - Configuration, navigates to home
- `mytaptrack://settings?http=...&key=...&graphql=...` - Settings configuration, navigates to settings
- `mytaptrack://student?token=...` - Student token handling, navigates to home

## Key Learning Points
1. **URL Parsing**: Use `URLComponents` to safely parse URLs and extract scheme/host
2. **Model Integration**: Existing models (SystemConfig, TrackingTargets) already had the right methods
3. **Navigation**: Use NotificationCenter for decoupled navigation between AppDelegate and SwiftUI views
4. **Tab Management**: Bind TabView selection to @State and update via notifications
5. **Error Handling**: Validate URL format and scheme before processing

## Differences from Android
- iOS uses `application(_:open:options:)` in AppDelegate instead of AndroidManifest.xml intent filters
- iOS navigation uses NotificationCenter instead of direct navigation calls
- iOS URL handling is centralized in AppDelegate rather than distributed across activities

## Future Considerations
- Consider adding URL validation for parameter formats
- May need to handle app launch from URL vs. app already running scenarios
- Consider adding user feedback for successful URL processing