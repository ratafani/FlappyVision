import SwiftUI
import SwiftData
import FVDomain
import FVData

public struct MenuView: View {
    @Environment(GameCoordinator.self) private var coordinator
    @Environment(\.modelContext) private var modelContext
    
    @State private var viewModel = MenuViewModel()
    
    public init() {}
    
    public var body: some View {
        HStack(spacing: 50) {
            // Left Side: Title and Start Button
            VStack(spacing: 30) {
                Text("Flappy Vision")
                    .font(.extraLargeTitle)
                    .bold()
                
                Text("Flap your arms to fly!")
                    .font(.title)
                
                Button {
                    coordinator.startNewGame()
                } label: {
                    Text("Start Game")
                        .font(.title)
                        .padding()
                }
            }
            .padding(50)
            
            // Right Side: Leaderboard
            VStack(alignment: .leading, spacing: 20) {
                Text("Top Scores")
                    .font(.largeTitle)
                    .bold()
                
                if viewModel.leaderboard.isEmpty {
                    Text("No scores yet. Be the first!")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(Array(viewModel.leaderboard.prefix(5).enumerated()), id: \.element.id) { index, entry in
                                HStack {
                                    Text("\(index + 1).")
                                        .font(.title2)
                                        .bold()
                                        .frame(width: 40, alignment: .leading)
                                    
                                    Text(entry.playerName)
                                        .font(.title2)
                                        .lineLimit(1)
                                    
                                    Spacer()
                                    
                                    Text("\(entry.score)")
                                        .font(.title)
                                        .bold()
                                        .foregroundStyle(.yellow)
                                }
                                .padding()
                                .background(Color.black.opacity(0.2))
                                .cornerRadius(10)
                            }
                        }
                    }
                    .frame(width: 350, height: 400)
                }
            }
            .padding(50)
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
        }
        .padding(50)
        .onAppear {
            let repository = SwiftDataLeaderboardRepository(modelContext: modelContext)
            viewModel.fetchLeaderboard(repository: repository)
        }
    }
}

