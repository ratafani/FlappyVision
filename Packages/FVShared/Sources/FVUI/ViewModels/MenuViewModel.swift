import SwiftUI
import FVDomain

@Observable
public final class MenuViewModel {
    public var leaderboard: [LeaderboardEntry] = []
    
    public init() {}
    
    public func fetchLeaderboard(repository: LeaderboardRepository) {
        self.leaderboard = repository.getEntries()
    }
}
