import Foundation

public protocol LeaderboardRepository {
    func getEntries() -> [LeaderboardEntry]
    func addEntry(_ entry: LeaderboardEntry)
}
