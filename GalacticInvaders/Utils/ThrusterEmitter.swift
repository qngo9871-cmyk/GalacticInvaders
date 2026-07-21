import SpriteKit

/// Soft additive glow trail attached behind the player ship — a real particle
/// system rather than a static sprite, for a livelier engine-on feel than a
/// plain flat ship graphic.
enum ThrusterEmitter {
    static func make() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = SpriteLoader.texture("starLarge")
        emitter.particleBirthRate = 90
        emitter.particleLifetime = 0.32
        emitter.particleLifetimeRange = 0.14
        emitter.particlePositionRange = CGVector(dx: 8, dy: 2)
        emitter.emissionAngle = -.pi / 2
        emitter.emissionAngleRange = 0.35
        emitter.particleSpeed = 90
        emitter.particleSpeedRange = 30
        emitter.particleScale = 0.45
        emitter.particleScaleRange = 0.2
        emitter.particleScaleSpeed = -1.1
        emitter.particleAlpha = 0.8
        emitter.particleAlphaSpeed = -2.4
        emitter.particleColor = SKColor(red: 0.35, green: 0.75, blue: 1.0, alpha: 1.0)
        emitter.particleColorBlendFactor = 1.0
        emitter.particleBlendMode = .add
        emitter.zPosition = -1
        return emitter
    }
}
