import Foundation
import SwiftData
import FVDomain

public class SwiftDataLeaderboardRepository: LeaderboardRepository {
    private let modelContext: ModelContext
    
    public init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    public func getEntries() -> [LeaderboardEntry] {
        let descriptor = FetchDescriptor<LeaderboardEntry>(sortBy: [SortDescriptor(\.score, order: .reverse)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    public func addEntry(_ entry: LeaderboardEntry) {
        modelContext.insert(entry)
        try? modelContext.save()
    }
}
