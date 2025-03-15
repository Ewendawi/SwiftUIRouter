import SwiftUI

/// A protocol that defines a type as a self-contained, navigable route
/// that can produce its own view.
public protocol ViewRoute: Hashable, Identifiable {
    
    associatedtype BodyType: View
    /// The type of view produced by this route. Using `some View` ensures
    /// optimal SwiftUI performance without type erasure.
    @ViewBuilder var body: BodyType { get }
    
    var viewType: Routable.Type { get }
}

public extension ViewRoute {
    var id: Self { self }
}
