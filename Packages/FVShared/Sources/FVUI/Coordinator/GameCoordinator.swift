import SwiftUI

@Observable
public final class GameCoordinator {
    public enum Route {
        case menu
        case game
    }
    
    public var currentRoute: Route = .menu
    
    public init() {}
    
    public func startNewGame() {
        currentRoute = .game
    }
    
    public func returnToMenu() {
        currentRoute = .menu
    }
}
