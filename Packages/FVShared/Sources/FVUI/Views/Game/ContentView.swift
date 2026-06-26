import SwiftUI
import RealityKit
import ILSEngine
import ILSHandTracking
import SwiftData
import FVDomain
import FVSimulation
import FVData

public struct ContentView: View {
    @Environment(GameCoordinator.self) private var coordinator
    @Environment(\.modelContext) private var modelContext
    
    @State private var viewModel = GameViewModel()
    @State private var updateSubscription: EventSubscription?
    
    public init() {}
    
    public var body: some View {
        RealityView { content, attachments in
            // 1. Setup World via Simulation Builder & Sync ViewModel
            updateSubscription = await GameSimulationBuilder.setupWorld(content: content, viewModel: viewModel)
            
            // 2. Add UI Attachment
            if let scoreUI = attachments.entity(for: "ScoreBoard") {
                let headAnchor = AnchorEntity(.head)
                scoreUI.position = [0.25, 0.25, -1.0] 
                headAnchor.addChild(scoreUI)
                content.add(headAnchor)
            }
            
            // 3. Start Hand Tracking
            Task {
                try? await HandTrackingService.shared.start()
            }
        } update: { content, attachments in
            if let scoreUI = attachments.entity(for: "ScoreBoard") {
                GameSimulationBuilder.updateScoreBoard(entity: scoreUI, isGameOver: viewModel.isGameOver)
            }
        } attachments: {
            Attachment(id: "ScoreBoard") {
                VStack(spacing: 20) {
                    ScoreOverlayView(score: viewModel.score)
                    
                    if viewModel.isGameOver {
                        GameOverOverlayView(viewModel: viewModel) {
                            let repository = SwiftDataLeaderboardRepository(modelContext: modelContext)
                            viewModel.saveScore(repository: repository, coordinator: coordinator)
                        }
                    }
                }
            }
        }
    }
}

