import RealityKit

public struct ScrollSystem: System {
    public static let query = EntityQuery(where: .has(ScrollComponent.self))
    public static let gameStateQuery = EntityQuery(where: .has(GameStateComponent.self))
    
    public init(scene: RealityKit.Scene) {}
    
    public mutating func update(context: SceneUpdateContext) {
        // 1. Check GameState
        var isGameOver = false
        var speedMultiplier: Float = 1.0
        for entity in context.scene.performQuery(Self.gameStateQuery) {
            if let gameState = entity.components[GameStateComponent.self] {
                isGameOver = gameState.isGameOver
                speedMultiplier = gameState.speedMultiplier
            }
            break
        }
        
        if isGameOver { return }
        
        let deltaTime = Float(context.deltaTime)
        
        // 2. Scroll Entities
        for entity in context.scene.performQuery(Self.query) {
            guard let scroll = entity.components[ScrollComponent.self] else { continue }
            
            var transform = entity.transform
            transform.translation.z += scroll.speed * speedMultiplier * deltaTime
            
            if transform.translation.z > scroll.triggerZ {
                transform.translation.z -= (scroll.triggerZ - scroll.resetZ)
            }
            
            entity.transform = transform
        }
    }
}
