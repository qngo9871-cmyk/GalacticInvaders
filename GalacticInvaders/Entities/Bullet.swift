import SpriteKit

enum BulletOwner {
    case player
    case enemy
}

final class Bullet: SKSpriteNode {
    let owner: BulletOwner
    let velocity: CGVector

    init(owner: BulletOwner, position: CGPoint, angle: CGFloat) {
        self.owner = owner
        let spriteName = owner == .player ? "laserPlayer" : "laserEnemy"
        let speed = owner == .player ? GameConfig.playerBulletSpeed : GameConfig.enemyBulletSpeed
        self.velocity = CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed)

        let texture = SpriteLoader.texture(spriteName)
        let size = owner == .player ? CGSize(width: 6, height: 22) : CGSize(width: 14, height: 14)
        super.init(texture: texture, color: .clear, size: size)
        self.position = position
        self.zPosition = 6
        // Player laser art points "up"; rotate to face the fire direction (up = angle 90°).
        self.zRotation = angle - .pi / 2

        // Soft additive halo behind the laser sprite for a brighter neon-arcade look.
        let glow = SKSpriteNode(texture: texture)
        glow.size = CGSize(width: size.width * 2.4, height: size.height * 1.4)
        glow.alpha = 0.4
        glow.blendMode = .add
        glow.zPosition = -0.1
        addChild(glow)

        physicsBody = SKPhysicsBody(circleOfRadius: max(size.width, size.height) * 0.4)
        physicsBody?.isDynamic = true
        physicsBody?.affectedByGravity = false
        physicsBody?.allowsRotation = false
        physicsBody?.categoryBitMask = owner == .player ? PhysicsCategory.playerBullet : PhysicsCategory.enemyBullet
        physicsBody?.contactTestBitMask = owner == .player ? PhysicsCategory.enemy : PhysicsCategory.player
        physicsBody?.collisionBitMask = PhysicsCategory.none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func advance(dt: TimeInterval) {
        position.x += velocity.dx * CGFloat(dt)
        position.y += velocity.dy * CGFloat(dt)
    }

    /// Generous fixed bound (exceeds any real iPhone portrait point size) rather than
    /// a specific scene size, since the scene sizes itself to the device viewport.
    var isOffScreen: Bool {
        position.x < -60 || position.x > 900 || position.y < -60 || position.y > 1400
    }
}
