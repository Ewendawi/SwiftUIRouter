import SwiftUI
import Combine

@MainActor
public class Router<R: ViewRoute> : ObservableObject {
    /// The navigation path for the root `NavigationStack`.
    @Published public var path = NavigationPath()
    
    private var registrations = [String: Routable.Type]()
    
    /// The route to be presented as a sheet.
    @Published public var presentingSheet: R?
    
    public init() {}
    
    public func register<T: Routable>(RoutableType: T.Type) {
        let key = T.RoutableKey
        registrations[key] = RoutableType
    }
    
    public func buildRoute(from key: String, parameters: [String: String] = [:]) -> R? {
        let RoutableType = registrations[key]
        let route = RoutableType?.buildRoute(params: parameters)
        return route as? R
    }

    // MARK: - View Factory
    public func view(for route: R) -> some View {
        return route.body
    }
    
    /// Resolves an initial route by following any validation redirects.
    /// - Throws: A `RouterError` if validation fails or a loop is detected.
    /// - Returns: The final, validated route.
    private func resolve(route initialVRoute: R) throws -> R {
        var currentRoute = initialVRoute
        let maxRedirects = 5 // Safety break

        for _ in 0..<maxRedirects {
            let routableType = currentRoute.viewType
            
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
        _ = _navigate(to: route)
    }
    
    public func navigateWithResult(to route: R) -> Result<Void, Error> {
        return _navigate(to: route)
    }
    
    private func _navigate(to route: R) -> Result<Void, Error> {
        do {
            let finalRoute = try resolve(route: route)
            path.append(finalRoute)
            return .success(())
        } catch {
            return .failure(error)
        }
    }

    public func presentSheet(for route: R) {
        presentingSheet = route
    }
    
    public func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
}
