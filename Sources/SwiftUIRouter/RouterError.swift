import Foundation

/// Errors that can be thrown by the Router during navigation.
public enum RouterError: Error, LocalizedError {
    
    /// The `Routable` factory's validation logic failed.
    case validationFailed(message: String)
    
    /// The number of redirects exceeded the safety limit, indicating a possible loop.
    case maxRedirectsExceeded
    
    /// The provided `Route` type did not match the Router's generic constraint.
    /// This is a programmer error and should ideally never be thrown.
    case mismatchedRouteType
    
    public var errorDescription: String? {
        switch self {
        case .validationFailed(let message):
            return message
        case .maxRedirectsExceeded:
            return "Exceeded the maximum number of validation redirects."
        case .mismatchedRouteType:
            return "A route of an incorrect type was provided during a redirect."
        }
    }
}
