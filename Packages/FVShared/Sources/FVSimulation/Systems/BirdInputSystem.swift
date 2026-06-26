import RealityKit
import ILSHandTracking
import ILSFoundation
import FlappyRealityAssets
import Foundation

public struct BirdInputSystem: System {
    public static let birdQuery = EntityQuery(where: .has(FlappyBirdComponent.self) && .has(FlickGestureComponent.self))
    private let logger = ILLogger(subsystem: .app, category: "BirdInput")
    
    private let flapSound: AudioFileResource?
    private var lastHandledFlickTime: TimeInterval = 0
    
    public init(scene: RealityKit.Scene) {
        flapSound = try? AudioFileResource.load(named: "kicau.wav", in: flappyRealityAssetsBundle)
    }

    public mutating func update(context: SceneUpdateContext) {
        for entity in context.scene.performQuery(Self.birdQuery) {
            var bird = entity.components[FlappyBirdComponent.self]!
            let flick = entity.components[FlickGestureComponent.self]!
            
            if bird.isAlive && flick.lastFlickTime > lastHandledFlickTime {
                lastHandledFlickTime = flick.lastFlickTime
                
                var shouldJump = false
                var moveLeft = false
                var moveRight = false
                
                // Prioritize right hand down flick for jump
                if flick.lastRightFlick == .down || flick.lastLeftFlick == .down {
                    shouldJump = true
                } else if flick.lastRightFlick == .left || flick.lastLeftFlick == .left {
                    moveLeft = true
                } else if flick.lastRightFlick == .right || flick.lastLeftFlick == .right {
                    moveRight = true
                }
                
                if shouldJump {
                    bird.velocity = bird.jumpForce
                    logger.info("Flap Down -> Go Up")
                    if let sound = flapSound {
                        if entity.components[SpatialAudioComponent.self] == nil {
                            entity.components.set(SpatialAudioComponent(directivity: .beam(focus: 1)))
                        }
                        let audioController = entity.playAudio(sound)
                        audioController.gain = 12.0 // Boost by 12 dB
                    }
                } else if moveLeft {
                    bird.lane = max(-1, bird.lane - 1)
                    logger.info("Flap Left -> Go Left (No Jump)")
                } else if moveRight {
                    bird.lane = min(1, bird.lane + 1)
                    logger.info("Flap Right -> Go Right (No Jump)")
                }
                
                bird.targetX = Float(bird.lane) * bird.laneWidth
                entity.components.set(bird)
            }
        }
    }
}
