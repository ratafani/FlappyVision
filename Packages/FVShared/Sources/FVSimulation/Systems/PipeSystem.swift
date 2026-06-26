import RealityKit
import Foundation

public struct PipeSystem: System {
    public static let query = EntityQuery(where: .has(PipeComponent.self))
    public static let gameStateQuery = EntityQuery(where: .has(GameStateComponent.self))

    public init(scene: RealityKit.Scene) {}

    public mutating func update(context: SceneUpdateContext) {
        let deltaTime = context.deltaTime
        
        // 1. Update GameState for spawning
        var gameStateEntity: Entity?
        var gameState: GameStateComponent?
        
        for entity in context.scene.performQuery(Self.gameStateQuery) {
            gameStateEntity = entity
            gameState = entity.components[GameStateComponent.self]
            break
        }
        
        guard var state = gameState, !state.isGameOver else { return }
        
        state.timeSinceLastPipe += deltaTime
        if state.timeSinceLastPipe >= state.pipeSpawnInterval {
            state.timeSinceLastPipe = 0
            spawnPipe(in: context.scene)
        }
        
        // 2. Move Pipes
        for entity in context.scene.performQuery(Self.query) {
            guard var pipe = entity.components[PipeComponent.self] else { continue }
            
            var transform = entity.transform
            transform.translation.z += pipe.speed * state.speedMultiplier * Float(deltaTime) // Move towards the user
            
            // Animation logic
            if pipe.animationTime < pipe.animationDuration {
                pipe.animationTime += Float(deltaTime)
                let t = min(pipe.animationTime / pipe.animationDuration, 1.0)
                
                // Ease Out Back
                let c1: Float = 1.70158
                let c3: Float = c1 + 1.0
                let easeOut = 1.0 + c3 * pow(t - 1.0, 3.0) + c1 * pow(t - 1.0, 2.0)
                
                transform.translation.y = pipe.spawnYOffset * (1.0 - easeOut) + pipe.targetY * easeOut
            } else {
                transform.translation.y = pipe.targetY
            }
            
            // Check if pipe passed the bird (assuming bird is around z = -1.0)
            if transform.translation.z > -1.0 && !pipe.hasPassed {
                pipe.hasPassed = true
                state.score += 1
                print("Score: \(state.score)")
            }
            
            // Despawn if passed behind user
            if transform.translation.z > 1.5 {
                entity.removeFromParent()
            } else {
                entity.transform = transform
                entity.components.set(pipe)
            }
        }
        
        gameStateEntity?.components.set(state)
    }
    
    private func spawnPipe(in scene: RealityKit.Scene) {
        let worldAnchor = scene.findEntity(named: "WorldAnchor")
        guard let parent = worldAnchor else { return }
        
        let rowParent = Entity()
        // Component will be set at the end after calculating spawn offset
        
        let lanePositions: [Float] = [-1.5, 0.0, 1.5]
        
        // Randomly pick 0, 1, or 2 lanes to be completely closed
        let numClosedLanes = Int.random(in: 0...2)
        var closedIndices = Set<Int>()
        if numClosedLanes > 0 {
            var indices = [0, 1, 2]
            indices.shuffle()
            for i in 0..<numClosedLanes {
                closedIndices.insert(indices[i])
            }
        }
        
        let pipeRadius: Float = 0.2
        let pipeMaterial = SimpleMaterial(color: .green, isMetallic: false)
        
        for (index, xPos) in lanePositions.enumerated() {
            if closedIndices.contains(index) {
                // Fully closed lane
                let closedPipe = ModelEntity(mesh: .generateCylinder(height: 5.0, radius: pipeRadius), materials: [pipeMaterial])
                closedPipe.name = "ClosedPipe"
                closedPipe.position = [xPos, 1.5, 0] // Centered vertically
                rowParent.addChild(closedPipe)
            } else {
                // Open lane
                let gapHeight: Float = Float.random(in: 1.0...2.0)
                let gapSize: Float = 0.5
                
                // Top pipe
                let topPipe = ModelEntity(mesh: .generateCylinder(height: 2.0, radius: pipeRadius), materials: [pipeMaterial])
                topPipe.name = "TopPipe"
                topPipe.position = [xPos, gapHeight + gapSize + 1.0, 0] // 1.0 is half height
                
                // Bottom pipe
                let bottomPipe = ModelEntity(mesh: .generateCylinder(height: 2.0, radius: pipeRadius), materials: [pipeMaterial])
                bottomPipe.name = "BottomPipe"
                bottomPipe.position = [xPos, gapHeight - gapSize - 1.0, 0]
                
                rowParent.addChild(topPipe)
                rowParent.addChild(bottomPipe)
            }
        }
        
        // Animate from either above or below
        let startYOffset: Float = Bool.random() ? -8.0 : 8.0 
        rowParent.position = [0, startYOffset, -15.0]
        
        var pipeComp = PipeComponent(speed: 1.5)
        pipeComp.spawnYOffset = startYOffset
        pipeComp.targetY = 0.0
        pipeComp.animationDuration = 1.2
        rowParent.components.set(pipeComp)
        
        parent.addChild(rowParent)
    }
}
