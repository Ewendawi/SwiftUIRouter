import Foundation

/// Describes the outcome of a route validation check.
public enum ValidationResult {
    /// The route and its parameters are valid for navigation.
    case valid
    
    /// The route is invalid, but navigation should be redirected to a new route.
    case redirect(to: ViewRoute)
    
    /// The route is invalid, and navigation should be halted with an error.
    case invalid(message: String)
}
