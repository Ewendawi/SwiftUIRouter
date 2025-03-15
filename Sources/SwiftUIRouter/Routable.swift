import SwiftUI

/// A protocol that defines a type as a navigable destination factory.
/// It is responsible for validating a route and building the corresponding view.
public protocol Routable {
    
    /// Validates a route before attempting to build the view.
    ///
    /// - Parameter route: The destination `Route` to validate.
    /// - Returns: A `ValidationResult` indicating success, failure, or redirection.
    static func validate(route: any Route) -> ValidationResult
    
    /// Builds the SwiftUI View for the given route.
    ///
    /// - Parameter route: The `Route` containing any necessary parameters.
    /// - Returns: A type-erased `AnyView` representing the destination screen.
    static func build(route: any Route) -> AnyView
}

// MARK: - Default Implementation
public extension Routable {
    /// By default, all routes are considered valid.
    static func validate(route: any Route) -> ValidationResult {
        return .valid
    }
    
}
