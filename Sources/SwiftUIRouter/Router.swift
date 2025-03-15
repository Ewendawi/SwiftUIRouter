import SwiftUI
import Combine

@MainActor
public class Router<R: Route>: ObservableObject {
    
    /// The navigation path for the root `NavigationStack`.
    @Published public var path = NavigationPath()
    
    /// The route to be presented as a sheet.
    @Published public var presentingSheet: R?
    
    /// The dictionary mapping route keys to their view-building factories.
    private var registrations: [AnyHashable: Routable.Type] = [:]
    
    public init() {}

    // MARK: - Registration
    
    public func register(key: AnyHashable, routableType: Routable.Type) {
        registrations[key] = routableType
    }

    // MARK: - View Factory
    
    /// Builds the view for a given route, handling validation and redirection.
    ///
    /// This method is now the single point of truth for view creation. It resolves
    /// the final, valid route and then builds the view. If at any point a
    /// validation fails or a route is not registered, it throws a `RouterError`.
    ///
    /// - Parameter route: The initial route to navigate to.
    /// - Returns: The SwiftUI `View` for the resolved, valid route.
    /// - Throws: `RouterError` if resolution or building fails.
    public func view(for route: R) throws -> some View {
        let finalRoute = try resolve(route: route)
        
        guard let routableType = registrations[finalRoute.key] else {
            // This should technically be caught by `resolve`, but we check again for safety.
            throw RouterError.routeNotRegistered(key: finalRoute.key)
        }
        
        return routableType.build(route: finalRoute)
    }
    
    /// Resolves an initial route by following any validation redirects.
    /// - Throws: A `RouterError` if validation fails or a loop is detected.
    /// - Returns: The final, validated route.
    private func resolve(route initialRoute: R) throws -> R {
        var currentRoute = initialRoute
        let maxRedirects = 5 // Safety break

        for _ in 0..<maxRedirects {
            guard let routableType = registrations[currentRoute.key] else {
                throw RouterError.routeNotRegistered(key: currentRoute.key)
            }
            
            switch routableType.validate(route: currentRoute) {
            case .valid:
                // This is the final, valid route.
                return currentRoute
                
            case .redirect(let newRoute):
                // Ensure the redirected route is of the correct type for our router.
                guard let redirectedRoute = newRoute as? R else {
                    throw RouterError.mismatchedRouteType
                }
                currentRoute = redirectedRoute // Follow the redirect and loop again.
            
            case .invalid(let message):
                // Validation failed with a hard stop.
                throw RouterError.validationFailed(message: message)
            }
        }
        
        // If the loop finishes, we've exceeded the redirect limit.
        throw RouterError.maxRedirectsExceeded
    }

    // MARK: - Navigation Methods
    
    public func navigate(to route: R) {
        path.append(route)
    }

    public func presentSheet(for route: R) {
        presentingSheet = route
    }
    
    public func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
    
    func popToRoot() {
//        path.removeAll()
    }
}
