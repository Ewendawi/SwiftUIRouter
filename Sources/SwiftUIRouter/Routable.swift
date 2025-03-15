import SwiftUI

/// A protocol that defines a type as a navigable destination factory.
///
/// Conforming types are responsible for validating a route and building the corresponding
/// SwiftUI `View`.
public protocol Routable {
    
    static var RoutableKey: String { get }
    
    static func buildRoute(params: [String: String]) -> any ViewRoute

    /// Validates a route before attempting to build the view.
    /// - Parameter route: The destination `Route` to validate.
    /// - Returns: A `ValidationResult` indicating success, failure, or redirection.
    static func validate(route: some ViewRoute) -> ValidationResult
}

// Default implementation
public extension Routable {
    static var RoutableKey: String {
        return String(describing: Self.self)
    }
    
    static func validate(route: some ViewRoute) -> ValidationResult {
        return .valid
    }
}
