import Foundation
import FVDomain

public class UserDefaultsLeaderboardRepository: LeaderboardRepository {
    private let defaults = UserDefaults.standard
    private let key = "fv_leaderboard"
    
    public init() {}
    
    public func getEntries() -> [LeaderboardEntry] {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([LeaderboardEntry].self, from: data) else {
            return []
        }
        return decoded
    }
    
    public func addEntry(_ entry: LeaderboardEntry) {
        var entries = getEntries()
        entries.append(entry)
        entries.sort { $0.score > $1.score }
        if entries.count > 10 {
            entries = Array(entries.prefix(10))
        }
        if let data = try? JSONEncoder().encode(entries) {
            defaults.set(data, forKey: key)
        }
    }
}
