import Foundation
import SwiftData

@Model
public final class LeaderboardEntry: Codable {
    public var playerName: String
    public var score: Int
    public var timestamp: Date
    
    public init(playerName: String, score: Int, timestamp: Date = .now) {
        self.playerName = playerName
        self.score = score
        self.timestamp = timestamp
    }
    
    enum CodingKeys: String, CodingKey {
        case playerName, score, timestamp
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.playerName = try container.decode(String.self, forKey: .playerName)
        self.score = try container.decode(Int.self, forKey: .score)
        self.timestamp = try container.decode(Date.self, forKey: .timestamp)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(playerName, forKey: .playerName)
        try container.encode(score, forKey: .score)
        try container.encode(timestamp, forKey: .timestamp)
    }
}
