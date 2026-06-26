import RealityKit
import ILSFoundation

public struct CollisionSystem: System {
    public static let birdQuery = EntityQuery(where: .has(FlappyBirdComponent.self))
    public static let pipeQuery = EntityQuery(where: .has(PipeComponent.self))
    public static let gameStateQuery = EntityQuery(where: .has(GameStateComponent.self))
    
    private let logger = ILLogger(subsystem: .app, category: "Collision")

    public init(scene: RealityKit.Scene) {}

    public mutating func update(context: SceneUpdateContext) {
        var birdPosWorld: SIMD3<Float>?
        var birdEntity: Entity?
        
        for entity in context.scene.performQuery(Self.birdQuery) {
            birdPosWorld = entity.position(relativeTo: nil)
            birdEntity = entity
            break
        }
        
        guard let bPos = birdPosWorld, let bEnt = birdEntity else { return }
        

        var hit = false
        var hitReason = ""
        
        for entity in context.scene.performQuery(Self.pipeQuery) {
            let pipePos = entity.position(relativeTo: nil) 
            
            // If pipe is near bird on Z axis
            if abs(pipePos.z - bPos.z) < 0.4 { // Pipe width (radius 0.2 means diameter 0.4)
                for child in entity.children {
                    let childWorldPos = child.position(relativeTo: nil)
                    
                    let dx = abs(childWorldPos.x - bPos.x)
                    let dy = abs(childWorldPos.y - bPos.y)
                    let dz = abs(childWorldPos.z - bPos.z)
                    
                    // Exact visual bounds matching the RealityKit meshes
                    let birdHalfX: Float = 0.225 // Wings extend to +/- 0.225
                    let birdHalfY: Float = 0.1   // Body sphere radius 0.1
                    let birdHalfZ: Float = 0.1   // Body sphere radius 0.1
                    
                    let pipeHalfXZ: Float = 0.2
                    let pipeHalfY: Float = child.name == "ClosedPipe" ? 2.5 : 1.0
                    
                    if dx < (pipeHalfXZ + birdHalfX) && dz < (pipeHalfXZ + birdHalfZ) && dy < (pipeHalfY + birdHalfY) {
                        hit = true
                        hitReason = "Hit \(child.name) at Z:\(String(format: "%.2f", childWorldPos.z))"
                    }
                }
            }
        }
        
        if hit {
            var birdComp = bEnt.components[FlappyBirdComponent.self]!
            if birdComp.isAlive {
                logger.error("BIRD KILLED! Reason: \(hitReason)")
                birdComp.isAlive = false
                bEnt.components.set(birdComp)
                
                for entity in context.scene.performQuery(Self.gameStateQuery) {
                    var state = entity.components[GameStateComponent.self]!
                    state.isGameOver = true
                    entity.components.set(state)
                }
            }
        }
    }
}
