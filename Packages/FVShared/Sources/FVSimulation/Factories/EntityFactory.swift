import RealityKit
import Foundation
import FlappyRealityAssets
import ILSHandTracking

@MainActor
public struct EntityFactory {
    
    public static func createWorldAnchor() async -> Entity {
        let worldAnchor = Entity()
        worldAnchor.name = "WorldAnchor"
        worldAnchor.components.set(GameStateComponent())
        
        if let rcpScene = try? await Entity(named: "Scene", in: flappyRealityAssetsBundle) {
            worldAnchor.addChild(rcpScene)
        }
        
        // Ground (Green) - Seamless Loop
        let groundMat = SimpleMaterial(color: .green, isMetallic: false)
        let groundMesh = MeshResource.generatePlane(width: 20, depth: 40)
        
        for i in 0..<2 {
            let ground = ModelEntity(mesh: groundMesh, materials: [groundMat])
            ground.position = [0, -1.0, Float(-15.0 - (40.0 * Float(i)))]
            ground.components.set(ScrollComponent(speed: 1.5, resetZ: -55.0, triggerZ: 25.0))
            worldAnchor.addChild(ground)
        }
        
        // Trees (Replacing Walls)
        for z in stride(from: -35.0, through: 5.0, by: 4.0) {
            // Slight random offset for natural look
            let zOffset = Float.random(in: -1.0...1.0)
            
            let leftTree = createTree()
            leftTree.position = [-3.5, -1.0, Float(z) + zOffset]
            // Random rotation
            leftTree.transform.rotation = simd_quatf(angle: Float.random(in: 0...(2 * .pi)), axis: [0, 1, 0])
            leftTree.components.set(ScrollComponent(speed: 1.5, resetZ: -35.0, triggerZ: 5.0))
            worldAnchor.addChild(leftTree)
            
            let rightTree = createTree()
            rightTree.position = [3.5, -1.0, Float(z) + zOffset]
            rightTree.transform.rotation = simd_quatf(angle: Float.random(in: 0...(2 * .pi)), axis: [0, 1, 0])
            rightTree.components.set(ScrollComponent(speed: 1.5, resetZ: -35.0, triggerZ: 5.0))
            worldAnchor.addChild(rightTree)
        }
        
        // Clouds
        let cloudMat = SimpleMaterial(color: .white, isMetallic: false)
        let cloudMesh = MeshResource.generateSphere(radius: 0.5)
        
        for _ in 0..<8 {
            let cloud = Entity()
            let s1 = ModelEntity(mesh: cloudMesh, materials: [cloudMat])
            let s2 = ModelEntity(mesh: cloudMesh, materials: [cloudMat])
            s2.position = [0.5, 0.2, 0]
            let s3 = ModelEntity(mesh: cloudMesh, materials: [cloudMat])
            s3.position = [-0.5, 0.1, 0.2]
            let s4 = ModelEntity(mesh: cloudMesh, materials: [cloudMat])
            s4.position = [0, 0.4, -0.2]
            
            cloud.addChild(s1)
            cloud.addChild(s2)
            cloud.addChild(s3)
            cloud.addChild(s4)
            
            let x = Float.random(in: -10...10)
            let y = Float.random(in: 4...8)
            let z = Float.random(in: -30...(-10))
            cloud.position = [x, y, z]
            
            cloud.scale = SIMD3<Float>(repeating: Float.random(in: 1.0...2.5))
            
            // Add Hover Animation
            let timeOffset = Float.random(in: 0...(2 * .pi))
            cloud.components.set(HoverAnimationComponent(baseY: y, timeOffset: timeOffset, speed: Float.random(in: 0.5...1.5), amplitude: Float.random(in: 0.1...0.3)))
            
            // Add Scroll Animation
            cloud.components.set(ScrollComponent(speed: 2.1, resetZ: -35.0, triggerZ: 5.0))
            
            worldAnchor.addChild(cloud)
        }
        
        return worldAnchor
    }
    
    private static func createTree() -> Entity {
        let tree = Entity()
        tree.name = "Tree"
        
        let trunkMat = SimpleMaterial(color: .brown, isMetallic: false)
        let leavesMat = SimpleMaterial(color: .green, isMetallic: false)
        
        // Trunk
        let trunkHeight: Float = Float.random(in: 1.5...2.5)
        let trunk = ModelEntity(mesh: .generateCylinder(height: trunkHeight, radius: 0.2), materials: [trunkMat])
        trunk.position = [0, trunkHeight / 2.0, 0]
        
        // Leaves (Cone)
        let leavesHeight: Float = Float.random(in: 3.0...4.5)
        let leaves = ModelEntity(mesh: .generateCone(height: leavesHeight, radius: 1.5), materials: [leavesMat])
        leaves.position = [0, trunkHeight + (leavesHeight / 2.0) - 0.5, 0] // Overlap slightly
        
        tree.addChild(trunk)
        tree.addChild(leaves)
        return tree
    }
    
    public static func createBird() -> Entity {
        let bird = Entity()
        bird.name = "Bird"
        bird.components.set(FlappyBirdComponent())
        bird.components.set(FlickGestureComponent())
        
        // Ball body
        let bodyMesh = MeshResource.generateSphere(radius: 0.1)
        let bodyMat = SimpleMaterial(color: .yellow, isMetallic: false)
        let bodyEntity = ModelEntity(mesh: bodyMesh, materials: [bodyMat])
        bird.addChild(bodyEntity)
        
        // Left Wing (Triangle)
        let wingMesh = MeshResource.generateBox(width: 0.15, height: 0.02, depth: 0.1)
        let wingMat = SimpleMaterial(color: .orange, isMetallic: false)
        let leftWing = ModelEntity(mesh: wingMesh, materials: [wingMat])
        leftWing.position = [-0.15, 0, 0]
        leftWing.name = "LeftWing"
        bird.addChild(leftWing)
        
        // Right Wing (Triangle)
        let rightWing = ModelEntity(mesh: wingMesh, materials: [wingMat])
        rightWing.position = [0.15, 0, 0]
        rightWing.name = "RightWing"
        bird.addChild(rightWing)
        
        // Setup Animation Component
        bird.components.set(BirdAnimationComponent(leftWing: leftWing, rightWing: rightWing))
        
        // Position Bird slightly in front and further away
        bird.position = [0, 1.5, -2.0]
        
        return bird
    }
}
