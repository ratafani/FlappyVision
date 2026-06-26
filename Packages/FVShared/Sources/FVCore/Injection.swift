import SwiftUI
import Foundation
import FVDomain
import FVData

private struct LeaderboardRepositoryKey: EnvironmentKey {
    static let defaultValue: LeaderboardRepository = UserDefaultsLeaderboardRepository()
}

public extension EnvironmentValues {
    var leaderboardRepository: LeaderboardRepository {
        get { self[LeaderboardRepositoryKey.self] }
        set { self[LeaderboardRepositoryKey.self] = newValue }
    }
}
