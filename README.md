# SwiftUIRouter

A powerful, type-safe, and validation-driven router for SwiftUI.

`SwiftUIRouter` is a lightweight yet robust navigation library designed to bring structure, predictability, and business logic to your SwiftUI application's navigation flow. It decouples navigation logic from your views, enables easy handling of deep links, and provides a unique validation engine to redirect or block navigation based on your app's state.

## Features

-   **Type-Safe Navigation**: Leverages Swift's generics and enums to eliminate routing errors at compile time.
-   **Validation & Redirection Engine**: Intercept navigation events to validate them. Perfect for handling authentication checks, feature flags, or A/B testing before a view is shown.
-   **Deep Linking Ready**: Easily construct routes from strings and parameters, making it simple to integrate with URLs and push notifications.
-   **Decoupled Views**: Views don't need to know about other views. They just ask the router to navigate to a logical destination.
-   **Full SwiftUI Integration**: Works seamlessly with `NavigationStack`, `.sheet`, and `@EnvironmentObject`.
-   **Minimal & Modern**: A clean API built for SwiftUI on iOS 16+.

## Core Concepts

Before you start, it's helpful to understand the three main components:

1.  **`ViewRoute` (Protocol)**: A protocol that you conform your app's navigation to. It defines all possible destinations, making your navigation type-safe. Each route represents a screen.

2.  **`Routable` (Protocol)**: A protocol that your destination `View`s conform to. It gives them two key responsibilities:
    *   **Validation**: A static `validate(route:)` function to approve, reject, or redirect a navigation request.
    *   **Deep Link Construction**: A static `buildRoute(params:)` function that can construct a `ViewRoute` from a string key and parameters.

3.  **`Router` (ObservableObject)**: The central coordinator for all navigation. You create an instance of it, register your routable views, and inject it into your SwiftUI environment.

## Usage Guide

Here’s a step-by-step guide to integrating `SwiftUIRouter` into your app.

### 1. Define Your Routes

Create an enum that conforms to `ViewRoute`. This enum will represent every possible navigation destination in your app.

**`AppRoute.swift`**
```swift
import SwiftUI
import SwiftUIRouter

enum AppRoute: ViewRoute {
    case home
    case profile(userID: String)
    case settings
    case error(message: String)

    // The body property is the single source of truth for view creation.
    @ViewBuilder
    var body: some View {
        switch self {
        case .home:
            HomeView()
        case .profile(let userID):
            ProfileView(userID: userID)
        case .settings:
            SettingsView()
        case .error(let message):
            ErrorView(error: message)
        }
    }
    
    // The viewType connects a route to its corresponding Routable view
    // for validation and deep link handling.
    var viewType: any Routable.Type {
        switch self {
        case .home:     return HomeView.self
        case .profile:  return ProfileView.self
        case .settings: return SettingsView.self
        case .error:    return ErrorView.self
        }
    }
}
```

### 2. Make Your Views Routable

Conform your destination views to the `Routable` protocol. This is where you define validation logic and how to build a route from a string key (for deep links).

**`ProfileView.swift`**
```swift
struct ProfileView: View, Routable {
    let userID: String

    var body: some View {
        Text("Profile for User ID: \(userID)")
            .navigationTitle("Profile")
    }

    // MARK: - Routable Conformance
    
    static var RoutableKey: String { "profile" }

    static func buildRoute(params: [String: String]) -> any ViewRoute {
        let userID = params["userID"] ?? ""
        return AppRoute.profile(userID: userID)
    }
    
    // This is the validation engine in action!
    static func validate(route: some ViewRoute) -> ValidationResult {
        guard let appRoute = route as? AppRoute, case .profile(let userID) = appRoute else {
            return .invalid(message: "Mismatched route type.")
        }
        
        // Redirect for a specific user ID
        if userID == "000" {
            return .redirect(to: AppRoute.settings)
        }
        
        // Block navigation for an empty user ID
        if userID.isEmpty {
            return .invalid(message: "User ID cannot be empty.")
        }
        
        // Otherwise, the route is valid
        return .valid
    }
}
```

**Other Views**

```swift
// MARK: - Settings View
struct SettingsView: View, Routable {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Text("Settings").font(.largeTitle)
            Button("Done") { dismiss() }
        }
        .navigationTitle("Settings")
        .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Close") { dismiss() } } }
    }
    
    static var RoutableKey: String {
        return "settings"
    }
    
    static func buildRoute(params: [String: String]) -> any ViewRoute {
        return AppRoute.settings
    }
}

// MARK: - Error View
struct ErrorView: View, Routable {
    let error: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.red)
            Text("Navigation Error").font(.title)
            Text(error)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .navigationTitle("Error")
    }
    
    static func buildRoute(params: [String: String]) -> any ViewRoute {
        let errorMessage = params["error"] ?? "Unknown error"
        return AppRoute.error(error: errorMessage)
    }
    
    static var RoutableKey: String {
        return "error"
    }
}
```

*Note: Simple views like `SettingsView` can have minimal `Routable` conformance, often just providing the `RoutableKey` and `buildRoute`.*

### 3. Set Up the Router

In your app's entry point, create an instance of the `Router`, register all your `Routable` views, and inject it into the SwiftUI environment.

**`MyApp.swift`**
```swift
@main
struct MyApp: App {
    @StateObject private var router: Router<AppRoute> = {
        let router = Router<AppRoute>()
        
        // Register all views that can be navigated to.
        // This is essential for deep linking.
        router.register(RoutableType: HomeView.self)
        router.register(RoutableType: ProfileView.self)
        router.register(RoutableType: SettingsView.self)
        router.register(RoutableType: ErrorView.self)
        
        return router
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(router)
        }
    }
}
```

### 4. Connect to Your UI

In your root view, use a `NavigationStack` bound to the router's `path`. Use the `.navigationDestination` modifier to tell SwiftUI how to render the views for your routes.

**`ContentView.swift`**
```swift
struct ContentView: View {
    @EnvironmentObject private var router: Router<AppRoute>

    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView() // Your root view
                .navigationDestination(for: AppRoute.self) { route in
                    router.view(for: route)
                }
        }
        .sheet(item: $router.presentingSheet) { route in
            // Sheets can also have their own NavigationStack
            NavigationStack {
                router.view(for: route)
            }
        }
    }
}
```

### 5. Perform Navigation

Now you can navigate from any view that has access to the router in its environment.

**`HomeView.swift`**
```swift
struct HomeView: View, Routable {
    @EnvironmentObject private var router: Router<AppRoute>

    var body: some View {
        VStack(spacing: 15) {
            // --- Basic Navigation ---
            Button("Go to Profile (ID: 123)") {
                router.navigate(to: .profile(userID: "123"))
            }

            // --- Present a Sheet ---
            Button("Open Settings Sheet") {
                router.presentSheet(for: .settings)
            }

            // --- Navigation with Validation (Redirect) ---
            Button("Go to Profile (Redirects to Settings)") {
                // The router will automatically handle the redirect defined in ProfileView.validate()
                router.navigate(to: .profile(userID: "000"))
            }

            // --- Navigation with Validation (Invalid) ---
            Button("Go to Invalid Profile (Empty ID)") {
                let result = router.navigateWithResult(to: .profile(userID: ""))
                if case .failure(let error) = result {
                    // Handle the validation failure, e.g., show an error view
                    router.navigate(to: .error(message: error.localizedDescription))
                }
            }
            
            // --- Navigation from a String (Deep Linking) ---
            Button("Build Profile from String (ID: 456)") {
                if let route = router.buildRoute(from: "profile", parameters: ["userID": "456"]) {
                    router.navigate(to: route)
                }
            }
        }
        .navigationTitle("Home")
    }
    
    // ... Routable conformance
}
```

## API Reference

### `Router`

| Method/Property                            | Description                                                              |
| ------------------------------------------ | ------------------------------------------------------------------------ |
| `path: NavigationPath`                     | The binding for the root `NavigationStack`.                              |
| `presentingSheet`                          | The route to be presented as a sheet.                                    |
| `register(RoutableType:)`                  | Registers a `Routable` view type with a string key.                      |
| `buildRoute(from:parameters:)`             | Constructs a route from a string key and parameters.                     |
| `navigate(to:)`                            | Pushes a route onto the navigation stack after validation.               |
| `navigateWithResult(to:)`                  | Pushes a route and returns a `Result` indicating success or failure.     |
| `presentSheet(for:)`                       | Presents a route as a sheet.                                             |
| `pop()`                                    | Removes the last route from the navigation stack.                        |

### `ValidationResult`

The enum returned from a `Routable`'s `validate` function.

| Case                    | Description                                                              |
| ----------------------- | ------------------------------------------------------------------------ |
| `.valid`                | The route is valid and navigation can proceed.                           |
| `.invalid(message:)`    | The route is invalid. Navigation is halted and an error is thrown.       |
| `.redirect(to:)`        | The route is invalid, but navigation should proceed to a different route.|

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
