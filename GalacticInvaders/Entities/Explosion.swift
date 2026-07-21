import SpriteKit

enum Explosion {
    static func spawn(at position: CGPoint, in parent: SKNode, scale: CGFloat = 1.0) {
        spawnFlash(at: position, in: parent, scale: scale)
        spawnSparks(at: position, in: parent, scale: scale)
    }

    /// A round, orange-tinted flash that scales up and fades — built from the
    /// shield-ring sprite rather than Kenney's "fire" frames, which turned out
    /// to be tall thruster-flame tongues (not a radial burst) and animated
    /// into an ugly resizing sliver when used as a destroy effect.
    private static func spawnFlash(at position: CGPoint, in parent: SKNode, scale: CGFloat) {
        let node = SKSpriteNode(texture: SpriteLoader.texture("shieldBubble"))
        node.position = position
        node.zPosition = 12
        node.color = SKColor(red: 1.0, green: 0.55, blue: 0.2, alpha: 1.0)
        node.colorBlendFactor = 1.0
        node.blendMode = .add
        node.setScale(0.15 * scale)
        node.alpha = 0.95
        parent.addChild(node)

        node.run(.sequence([
            .group([
                .scale(to: 1.3 * scale, duration: 0.3),
                .fadeOut(withDuration: 0.3)
            ]),
            .removeFromParent()
        ]))
    }

    /// Radial particle debris layered on top of the frame animation, for a
    /// punchier hit feel than the sprite-sheet explosion alone.
    private static func spawnSparks(at position: CGPoint, in parent: SKNode, scale: CGFloat) {
        let emitter = SKEmitterNode()
        emitter.particleTexture = SpriteLoader.texture("starMedium")
        emitter.position = position
        emitter.zPosition = 13
        emitter.particleBirthRate = 0
        emitter.numParticlesToEmit = 14
        emitter.particleLifetime = 0.4
        emitter.particleLifetimeRange = 0.2
        emitter.particleSpeed = 140 * scale
        emitter.particleSpeedRange = 80
        emitter.emissionAngleRange = .pi * 2
        emitter.particleScale = 0.35 * scale
        emitter.particleScaleSpeed = -0.7
        emitter.particleAlpha = 0.9
        emitter.particleAlphaSpeed = -2.0
        emitter.particleColor = SKColor(red: 1.0, green: 0.75, blue: 0.35, alpha: 1.0)
        emitter.particleColorBlendFactor = 1.0
        emitter.particleBlendMode = .add
        parent.addChild(emitter)
        emitter.run(.sequence([.wait(forDuration: 0.6), .removeFromParent()]))
    }
}
