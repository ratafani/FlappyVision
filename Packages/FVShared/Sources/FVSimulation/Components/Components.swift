import RealityKit
import Foundation

public struct FlappyBirdComponent: Component {
    public var velocity: Float = 0.0
    public var gravity: Float = -9.8 * 0.25 // Slightly more gravity for snappier fall
    public var jumpForce: Float = 1.2 // Reduced jump force for better control
    public var isAlive: Bool = true
    public var hasExploded: Bool = false
    
    // 3-Lane Mechanics
    public var lane: Int = 0 // -1: Left, 0: Center, 1: Right
    public var laneWidth: Float = 1.5
    public var targetX: Float = 0.0
    
    public init() {}
}

public struct PipeComponent: Component {
    public var speed: Float = 1.5 // units per second
    public var hasPassed: Bool = false
    
    // Spawn Animation Properties
    public var spawnYOffset: Float = 0.0
    public var targetY: Float = 0.0
    public var animationTime: Float = 0.0
    public var animationDuration: Float = 1.0
    
    public init(speed: Float = 1.5) {
        self.speed = speed
    }
}

public struct GameStateComponent: Component {
    public var score: Int = 0
    public var isGameOver: Bool = false
    public var timeSinceLastPipe: TimeInterval = 0
    public var basePipeSpawnInterval: TimeInterval = 2.0
    
    // Progressive difficulty
    public var speedMultiplier: Float {
        // Increases 5% every point, capped at 3x speed
        return min(3.0, 1.0 + (Float(score) * 0.05))
    }
    
    public var pipeSpawnInterval: TimeInterval {
        return basePipeSpawnInterval / TimeInterval(speedMultiplier)
    }
    
    public init() {}
}

public struct BirdAnimationComponent: Component {
    public var leftWing: Entity?
    public var rightWing: Entity?
    
    public init(leftWing: Entity? = nil, rightWing: Entity? = nil) {
        self.leftWing = leftWing
        self.rightWing = rightWing
    }
}

public struct HoverAnimationComponent: Component {
    public var baseY: Float
    public var timeOffset: Float
    public var speed: Float
    public var amplitude: Float
    
    public init(baseY: Float, timeOffset: Float, speed: Float = 1.0, amplitude: Float = 0.2) {
        self.baseY = baseY
        self.timeOffset = timeOffset
        self.speed = speed
        self.amplitude = amplitude
    }
}

public struct ScrollComponent: Component {
    public var speed: Float
    public var resetZ: Float
    public var triggerZ: Float
    
    public init(speed: Float = 1.5, resetZ: Float = -35.0, triggerZ: Float = 5.0) {
        self.speed = speed
        self.resetZ = resetZ
        self.triggerZ = triggerZ
    }
}
