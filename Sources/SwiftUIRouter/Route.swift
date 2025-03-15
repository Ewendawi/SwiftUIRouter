import Foundation

/// A protocol that defines a type as a destination identifier.
public protocol Route: Identifiable, Hashable {
    /// A type-erased key used for registering `Routable` factories.
    /// This allows different route enums to use the same factory if needed.
    var key: AnyHashable { get }
}
