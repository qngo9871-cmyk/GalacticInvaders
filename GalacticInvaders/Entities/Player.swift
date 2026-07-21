import SpriteKit

final class Player: SKSpriteNode {
    private(set) var isInvulnerable = false
    private let thruster = ThrusterEmitter.make()

    init() {
        let texture = SpriteLoader.texture("playerShip")
        super.init(texture: texture, color: .clear, size: CGSize(width: 48, height: 32))
        zPosition = 10

        thruster.position = CGPoint(x: 0, y: -size.height * 0.42)
        addChild(thruster)

        physicsBody = SKPhysicsBody(circleOfRadius: size.width * 0.36)
        physicsBody?.isDynamic = true
        physicsBody?.affectedByGravity = false
        physicsBody?.allowsRotation = false
        physicsBody?.categoryBitMask = PhysicsCategory.player
        physicsBody?.contactTestBitMask = PhysicsCategory.enemy | PhysicsCategory.enemyBullet
        physicsBody?.collisionBitMask = PhysicsCategory.none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Pulsing shield-bubble overlay while invulnerable, instead of a plain alpha flash.
    func startInvulnerability(duration: TimeInterval = GameConfig.invulnerabilityDuration) {
        isInvulnerable = true
        childNode(withName: "shieldBubble")?.removeFromParent()

        let shield = SKSpriteNode(texture: SpriteLoader.texture("shieldBubble"))
        shield.name = "shieldBubble"
        shield.size = CGSize(width: size.width * 1.7, height: size.width * 1.7)
        shield.alpha = 0.0
        shield.blendMode = .add
        shield.zPosition = -1
        addChild(shield)

        shield.run(.repeatForever(.sequence([
            .fadeAlpha(to: 0.75, duration: 0.25),
            .fadeAlpha(to: 0.35, duration: 0.25)
        ])))
        shield.run(.repeatForever(.sequence([
            .scale(to: 1.08, duration: 0.4),
            .scale(to: 1.0, duration: 0.4)
        ])))

        run(.sequence([
            .wait(forDuration: duration),
            .run { [weak self] in
                self?.isInvulnerable = false
                self?.childNode(withName: "shieldBubble")?.removeFromParent()
            }
        ]))
    }
}
