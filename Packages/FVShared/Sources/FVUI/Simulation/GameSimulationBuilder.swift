import RealityKit
import SwiftUI
import FVSimulation
import ILSEngine
import ILSHandTracking

@MainActor
public enum GameSimulationBuilder {
    public static func setupWorld(content: RealityViewContent, viewModel: GameViewModel) async -> EventSubscription {
        // 1. Register Components & Systems
        BirdPhysicsSystem.registerSystem()
        PipeSystem.registerSystem()
        DirectionalFlickGestureSystem.registerSystem()
        BirdInputSystem.registerSystem()
        CollisionSystem.registerSystem()
        AnimationSystem.registerSystem()
        ScrollSystem.registerSystem()
        
        FlappyBirdComponent.registerComponent()
        PipeComponent.registerComponent()
        FlickGestureComponent.registerComponent()
        GameStateComponent.registerComponent()
        BirdAnimationComponent.registerComponent()
        HoverAnimationComponent.registerComponent()
        ScrollComponent.registerComponent()
        
        // 2. Create World Anchor and Load RCP Scene
        let worldAnchor = await EntityFactory.createWorldAnchor()
        content.add(worldAnchor)
        
        // 3. Create Avatar (Bird)
        let bird = EntityFactory.createBird()
        content.add(bird)
        
        // 4. Sync ECS State to SwiftUI ViewModel
        let subscription = content.subscribe(to: SceneEvents.Update.self) { event in
            if let gameState = worldAnchor.components[GameStateComponent.self] {
                viewModel.score = gameState.score
                viewModel.isGameOver = gameState.isGameOver
            }
        }
        
        return subscription
    }
    
    public static func updateScoreBoard(entity: Entity, isGameOver: Bool) {
        let targetPosition: SIMD3<Float> = isGameOver ? [0.0, 0.0, -1.0] : [0.25, 0.25, -1.0]
        let transform = Transform(scale: entity.scale, rotation: entity.orientation, translation: targetPosition)
        entity.move(to: transform, relativeTo: entity.parent, duration: 0.5, timingFunction: .easeInOut)
    }
}

