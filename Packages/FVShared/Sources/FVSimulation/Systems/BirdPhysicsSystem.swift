import RealityKit
import Foundation
import ILSFoundation

public struct BirdPhysicsSystem: System {
    public static let query = EntityQuery(where: .has(FlappyBirdComponent.self))
    public static let gameStateQuery = EntityQuery(where: .has(GameStateComponent.self))
    
    private let logger = ILLogger(subsystem: .app, category: "BirdPhysics")
    
    // Static material/mesh for performance
    private let blockMesh = MeshResource.generateBox(size: 0.04)
    private let blockMat = SimpleMaterial(color: .yellow, isMetallic: false)

    public init(scene: RealityKit.Scene) {}

    public mutating func update(context: SceneUpdateContext) {
        let deltaTime = Float(context.deltaTime)
        
        for entity in context.scene.performQuery(Self.query) {
            guard var bird = entity.components[FlappyBirdComponent.self] else { continue }
            
            if !bird.isAlive && !bird.hasExploded {
                bird.hasExploded = true
                spawnDeathBlocks(for: entity, in: context.scene)
            }
            
            if bird.isAlive {
                let transform = entity.transform
                
                // Check physical wall collision visually (wall is at +/- 2.5, bird radius 0.225)
                if transform.translation.x < -2.25 {
                    logger.error("BIRD KILLED! Reason: Hit Left Wall at x=\(transform.translation.x)")
                    bird.isAlive = false
                } else if transform.translation.x > 2.25 {
                    logger.error("BIRD KILLED! Reason: Hit Right Wall at x=\(transform.translation.x)")
                    bird.isAlive = false
                }
                
                if !bird.isAlive {
                    if !bird.hasExploded {
                        bird.hasExploded = true
                        spawnDeathBlocks(for: entity, in: context.scene)
                    }
                    for stateEntity in context.scene.performQuery(Self.gameStateQuery) {
                        var state = stateEntity.components[GameStateComponent.self]!
                        state.isGameOver = true
                        stateEntity.components.set(state)
                    }
                }
            }
            
            if bird.isAlive {
                // Apply gravity
                bird.velocity += bird.gravity * deltaTime
                
                var transform = entity.transform
                
                // Vertical movement
                transform.translation.y += bird.velocity * deltaTime
                
                // Horizontal Interpolation towards targetX
                let diffX = bird.targetX - transform.translation.x
                // Simple exponential smoothing or linear step
                transform.translation.x += diffX * 10.0 * deltaTime
                
                // Prevent falling too far below (Ground collision)
                if transform.translation.y < -0.85 { // Visual ground is -1.0, bird bottom is -0.15
                    logger.error("BIRD KILLED! Reason: Hit Ground at y=\(transform.translation.y)")
                    transform.translation.y = -0.85
                    bird.velocity = 0
                    bird.isAlive = false
                    
                    if !bird.hasExploded {
                        bird.hasExploded = true
                        spawnDeathBlocks(for: entity, in: context.scene)
                    }
                    for stateEntity in context.scene.performQuery(Self.gameStateQuery) {
                        var state = stateEntity.components[GameStateComponent.self]!
                        state.isGameOver = true
                        stateEntity.components.set(state)
                    }
                }
                // Prevent flying too high (Ceiling)
                if transform.translation.y > 3.0 {
                    transform.translation.y = 3.0
                    bird.velocity = 0
                }
                
                entity.transform = transform
            } else {
                // Dead bird physics (fall straight down fast)
                bird.velocity += (bird.gravity * 2.0) * deltaTime
                var transform = entity.transform
                transform.translation.y += bird.velocity * deltaTime
                if transform.translation.y < -0.85 {
                    transform.translation.y = -0.85
                }
                entity.transform = transform
            }
            
            entity.components.set(bird)
        }
    }
    
    private func spawnDeathBlocks(for entity: Entity, in scene: RealityKit.Scene) {
        guard let parent = scene.findEntity(named: "WorldAnchor") ?? entity.parent else { return }
        
        // Hide original visuals
        for child in entity.children {
            child.isEnabled = false
        }
        
        let pos = entity.position(relativeTo: parent)
        
        for _ in 0..<30 {
            let block = ModelEntity(mesh: blockMesh, materials: [blockMat])
            block.position = pos + SIMD3<Float>(
                Float.random(in: -0.1...0.1),
                Float.random(in: -0.1...0.1),
                Float.random(in: -0.1...0.1)
            )
            block.components.set(PhysicsBodyComponent(massProperties: .default, material: .default, mode: .dynamic))
            block.components.set(CollisionComponent(shapes: [.generateBox(size: SIMD3<Float>(repeating: 0.04))]))
            
            var physics = PhysicsMotionComponent()
            physics.linearVelocity = SIMD3<Float>(
                Float.random(in: -3...3),
                Float.random(in: 2...6),
                Float.random(in: -3...3)
            )
            physics.angularVelocity = SIMD3<Float>(
                Float.random(in: -10...10),
                Float.random(in: -10...10),
                Float.random(in: -10...10)
            )
            block.components.set(physics)
            
            parent.addChild(block)
        }
    }
}
