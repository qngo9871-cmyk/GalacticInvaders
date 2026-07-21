import SpriteKit

final class Invader: SKSpriteNode {
    let rank: InvaderRank
    let row: Int
    let col: Int

    /// True whenever an SKAction path (entrance swoop or dive-and-return) is
    /// driving this node's position — GameScene must not also reposition it.
    var isBusy = false
    /// True only during an active dive attack (for scoring x2 and diver firing).
    var isDiving = false
    var diveFireTimer: TimeInterval = 0

    init(rank: InvaderRank, row: Int, col: Int) {
        self.rank = rank
        self.row = row
        self.col = col

        let texture = SpriteLoader.texture(rank.spriteName)
        super.init(texture: texture, color: .clear, size: rank.displaySize)
        zPosition = 8
        zRotation = .pi // Kenney enemy/ufo art faces "up"; flip to face the player.

        physicsBody = SKPhysicsBody(circleOfRadius: size.width * 0.42)
        physicsBody?.isDynamic = true
        physicsBody?.affectedByGravity = false
        physicsBody?.allowsRotation = false
        physicsBody?.categoryBitMask = PhysicsCategory.enemy
        physicsBody?.contactTestBitMask = PhysicsCategory.playerBullet | PhysicsCategory.player
        physicsBody?.collisionBitMask = PhysicsCategory.none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
