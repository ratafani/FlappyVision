import RealityKit
import simd

public struct AnimationSystem: System {
    public static let birdQuery = EntityQuery(where: .has(FlappyBirdComponent.self) && .has(BirdAnimationComponent.self))
    public static let hoverQuery = EntityQuery(where: .has(HoverAnimationComponent.self))
    
    private var globalTime: Float = 0.0
    
    public init(scene: RealityKit.Scene) {}
    
    public mutating func update(context: SceneUpdateContext) {
        globalTime += Float(context.deltaTime)
        
        // Bird Animation
        for entity in context.scene.performQuery(Self.birdQuery) {
            guard let birdComp = entity.components[FlappyBirdComponent.self],
                  let animComp = entity.components[BirdAnimationComponent.self] else { continue }
            
            // Calculate angle based on velocity
            let angle = Float(birdComp.velocity * 0.2)
            
            // Apply rotation to wings if they exist
            if let leftWing = animComp.leftWing {
                leftWing.transform.rotation = simd_quatf(angle: -angle, axis: [0, 0, 1])
            }
            if let rightWing = animComp.rightWing {
                rightWing.transform.rotation = simd_quatf(angle: angle, axis: [0, 0, 1])
            }
        }
        
        // Hover Animation (Clouds)
        for entity in context.scene.performQuery(Self.hoverQuery) {
            guard let hover = entity.components[HoverAnimationComponent.self] else { continue }
            var transform = entity.transform
            transform.translation.y = hover.baseY + sin(globalTime * hover.speed + hover.timeOffset) * hover.amplitude
            entity.transform = transform
        }
    }
}
