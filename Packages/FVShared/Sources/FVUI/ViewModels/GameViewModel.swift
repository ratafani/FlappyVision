import SwiftUI
import FVDomain

@Observable
public final class GameViewModel {
    public var score: Int = 0
    public var isGameOver: Bool = false
    public var playerName: String = ""
    
    public init() {}
    
    public func saveScore(repository: LeaderboardRepository, coordinator: GameCoordinator) {
        if !playerName.isEmpty {
            let entry = LeaderboardEntry(playerName: playerName, score: score)
            repository.addEntry(entry)
        }
        coordinator.returnToMenu()
    }
}
