import SpriteKit
import UIKit

final class GameScene: SKScene, SKPhysicsContactDelegate {

    /// Set by ContentView from the GI_CAPTURE debug env var — jumps the scene
    /// into a specific state for reliable, repeatable App Store screenshots.
    var debugCaptureMode: String?

    private var player: Player!
    private var cameraNode: SKCameraNode!
    private var hud: HUD!
    private var starfield: StarfieldNode!
    private var nebulaLayer: SKNode!
    private var formation: FormationGrid!

    private var score = 0
    private var wave = 1
    private var lives = GameConfig.startingLives
    private var lastUpdateTime: TimeInterval?
    private var isGameOver = false
    private var isWaveTransitioning = false
    /// GI_CAPTURE=preview: player can't be destroyed, for uninterrupted App
    /// Store preview-video recording (real gameplay, just no player death).
    private var isPreviewCapture = false

    private var moveTouch: UITouch?
    private var moveTargetX: CGFloat?

    private var fireTimer: TimeInterval = 0
    private var diveTimer: TimeInterval = 1.2
    private var formationTime: TimeInterval = 0

    private let helpLines = [
        "Drag left/right to move your ship.",
        "Your ship fires automatically —",
        "just focus on dodging.",
        "",
        "Aliens dive out of formation and",
        "shoot back — clear every alien",
        "to advance to the next wave.",
        "",
        "Diving aliens are worth double",
        "points when destroyed."
    ]

    override func didMove(to view: SKView) {
        anchorPoint = .zero
        backgroundColor = SKColor(red: 0.03, green: 0.02, blue: 0.05, alpha: 1.0)
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self
        view.isMultipleTouchEnabled = true

        setupBackground()
        setupCamera()

        player = Player()
        player.position = CGPoint(x: size.width / 2, y: size.height * GameConfig.playerFixedYFraction)
        addChild(player)
        player.startInvulnerability(duration: 1.2)

        spawnWave(wave)

        #if DEBUG
        if let mode = debugCaptureMode {
            applyDebugCapture(mode)
        }
        #endif
    }

    #if DEBUG
    private func applyDebugCapture(_ mode: String) {
        switch mode {
        case "action":
            // Snap the whole formation instantly into place (skip the entrance
            // swoop) and kick off a few dives immediately for an action-packed shot.
            for invader in formation.allInvaders() {
                invader.removeAllActions()
                invader.isBusy = false
                invader.position = formation.basePositions[invader.row][invader.col]
            }
            for invader in formation.allInvaders().prefix(3) {
                startDive(invader)
            }
            score = 480
            hud.update(score: score, highScore: GameManager.shared.highScore, wave: wave, lives: lives)
        case "waveclear":
            for invader in formation.allInvaders() {
                invader.removeAllActions()
                invader.isBusy = false
                invader.position = formation.basePositions[invader.row][invader.col]
            }
            // No stray bullets crossing the banner text — freeze fire for this shot.
            for case let bullet as Bullet in children { bullet.removeFromParent() }
            fireTimer = .greatestFiniteMagnitude
            score = 620
            hud.update(score: score, highScore: GameManager.shared.highScore, wave: wave, lives: lives)
            hud.showWaveClear(wave: 1, bonus: 100)
        case "gameover":
            score = 1240
            wave = 4
            hud.update(score: score, highScore: GameManager.shared.highScore, wave: wave, lives: lives)
            triggerGameOver()
        case "preview":
            // Real, unscripted wave-1 gameplay for App Store preview video
            // recording — only the player's invulnerability is different, so
            // a stationary (no-touch) ship doesn't die a few seconds in.
            isPreviewCapture = true
        default:
            break
        }
    }
    #endif

    private func setupBackground() {
        nebulaLayer = SKNode()
        nebulaLayer.zPosition = -30
        addChild(nebulaLayer)

        let texture = SpriteLoader.texture("nebulaBackground")
        for i in 0..<2 {
            let tile = SKSpriteNode(texture: texture)
            tile.size = CGSize(width: size.width, height: size.height)
            tile.anchorPoint = CGPoint(x: 0.5, y: 0)
            tile.position = CGPoint(x: size.width / 2, y: CGFloat(i) * size.height)
            tile.name = "bgTile"
            nebulaLayer.addChild(tile)
        }

        starfield = StarfieldNode(sceneSize: size)
        addChild(starfield)
    }

    private func setupCamera() {
        cameraNode = SKCameraNode()
        cameraNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(cameraNode)
        camera = cameraNode

        hud = HUD(sceneSize: size)
        cameraNode.addChild(hud)
    }

    // MARK: - Wave / formation setup

    private func spawnWave(_ wave: Int) {
        let grid = FormationGrid(rows: FormationConfig.rows, columns: FormationConfig.columns, sceneSize: size)
        formation = grid

        for row in 0..<FormationConfig.rows {
            for col in 0..<FormationConfig.columns {
                let rank = InvaderRank.forRow(row)
                let invader = Invader(rank: rank, row: row, col: col)
                let basePos = grid.basePositions[row][col]
                let side: CGFloat = (col % 2 == 0) ? -1 : 1
                let spawnPoint = CGPoint(x: size.width / 2 + side * size.width * 0.6, y: size.height + 60)
                invader.position = spawnPoint
                invader.isBusy = true
                addChild(invader)
                grid.set(invader, row: row, col: col)

                let delay = Double(row * FormationConfig.columns + col) * FormationConfig.entranceStagger
                let path = DivePaths.entrance(from: spawnPoint, to: basePos, side: side, sceneSize: size)
                let follow = SKAction.follow(path, asOffset: false, orientToPath: false, duration: FormationConfig.entranceDuration)
                invader.run(.sequence([
                    .wait(forDuration: delay),
                    follow,
                    .run { [weak invader] in
                        invader?.isBusy = false
                        invader?.zRotation = .pi
                    }
                ]))
            }
        }

        diveTimer = WaveConfig.diveInterval(wave)
        hud.showWaveBanner(wave)
    }

    // MARK: - Touch (drag-to-move horizontally; fire is fully automatic)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let firstTouch = touches.first else { return }
        let tapLoc = firstTouch.location(in: self)

        if hud.isHelpVisible {
            hud.hideHelp()
            return
        }
        let hudLocal = hud.convert(tapLoc, from: self)
        if hypot(hudLocal.x - hud.helpButtonPosition.x, hudLocal.y - hud.helpButtonPosition.y) <= 22 {
            hud.showHelp(lines: helpLines)
            return
        }

        if isGameOver {
            restart()
            return
        }
        guard moveTouch == nil else { return }
        moveTouch = firstTouch
        moveTargetX = firstTouch.location(in: self).x
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first(where: { $0 === moveTouch }) else { return }
        moveTargetX = touch.location(in: self).x
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.contains(where: { $0 === moveTouch }) { moveTouch = nil }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.contains(where: { $0 === moveTouch }) { moveTouch = nil }
    }

    // MARK: - Update loop

    override func update(_ currentTime: TimeInterval) {
        let dt = min(lastUpdateTime.map { currentTime - $0 } ?? 0, 1.0 / 30.0)
        lastUpdateTime = currentTime
        guard !isGameOver, !hud.isHelpVisible else { return }

        formationTime += dt
        starfield.update(dt: dt, sceneSize: size)
        updateBackgroundScroll(dt: dt)
        updatePlayerMovement(dt: dt)
        updateAutoFire(dt: dt)
        updateFormationPositions()
        updateDiverFiring(dt: dt)
        updateDiveSpawning(dt: dt)
        updateBullets(dt: dt)
        hud.update(score: score, highScore: GameManager.shared.highScore, wave: wave, lives: lives)
    }

    private func updateBackgroundScroll(dt: TimeInterval) {
        let scrollSpeed: CGFloat = 12
        for case let tile as SKSpriteNode in nebulaLayer.children {
            tile.position.y -= scrollSpeed * CGFloat(dt)
            if tile.position.y <= -size.height {
                tile.position.y += size.height * 2
            }
        }
    }

    private func updatePlayerMovement(dt: TimeInterval) {
        if let targetX = moveTargetX {
            let dx = targetX - player.position.x
            if abs(dx) > 0.5 {
                let step = min(abs(dx), GameConfig.playerMaxSpeed * CGFloat(dt))
                player.position.x += dx > 0 ? step : -step
            }
        }
        let halfW = player.size.width / 2
        let minX = GameConfig.arenaMargin + halfW
        let maxX = size.width - GameConfig.arenaMargin - halfW
        player.position.x = min(max(player.position.x, minX), maxX)
        player.position.y = size.height * GameConfig.playerFixedYFraction
    }

    private func updateAutoFire(dt: TimeInterval) {
        fireTimer -= dt
        guard fireTimer <= 0 else { return }
        let bullet = Bullet(owner: .player, position: CGPoint(x: player.position.x, y: player.position.y + player.size.height * 0.5), angle: .pi / 2)
        addChild(bullet)
        run(.playSoundFileNamed(SoundName.playerFire, waitForCompletion: false))
        fireTimer = GameConfig.playerFireRate
    }

    private func updateFormationPositions() {
        let swayX = sin(formationTime * FormationConfig.swayFrequency) * FormationConfig.swayAmplitude
        for invader in formation.allInvaders() where !invader.isBusy {
            let base = formation.basePositions[invader.row][invader.col]
            invader.position = CGPoint(x: base.x + swayX, y: base.y)
        }
    }

    private func updateDiverFiring(dt: TimeInterval) {
        let interval = WaveConfig.diverFireInterval(wave)
        for invader in formation.allInvaders() where invader.isDiving {
            invader.diveFireTimer += dt
            guard invader.diveFireTimer >= interval else { continue }
            invader.diveFireTimer = 0
            let baseAngle = atan2(player.position.y - invader.position.y, player.position.x - invader.position.x)
            let angle = baseAngle + CGFloat.random(in: -GameConfig.aimSpreadRadians...GameConfig.aimSpreadRadians)
            let bullet = Bullet(owner: .enemy, position: invader.position, angle: angle)
            addChild(bullet)
            run(.playSoundFileNamed(SoundName.enemyFire, waitForCompletion: false))
        }
    }

    private func updateDiveSpawning(dt: TimeInterval) {
        diveTimer -= dt
        guard diveTimer <= 0 else { return }
        let activeDivers = formation.allInvaders().filter { $0.isDiving }.count
        if activeDivers < WaveConfig.maxSimultaneousDivers(wave), let candidate = formation.pickDiveCandidate() {
            startDive(candidate)
        }
        diveTimer = WaveConfig.diveInterval(wave) * Double.random(in: 0.8...1.3)
    }

    private func startDive(_ invader: Invader) {
        invader.isBusy = true
        invader.isDiving = true
        // Head start so the first shot lands well into the dive rather than
        // risking the dive ending before the fire interval ever elapses.
        invader.diveFireTimer = WaveConfig.diverFireInterval(wave) * 0.5

        let start = invader.position
        let path = DivePaths.dive(from: start, playerPosition: player.position, sceneSize: size)
        let duration = WaveConfig.diveDuration(wave)
        let follow = SKAction.follow(path, asOffset: false, orientToPath: false, duration: duration)
        invader.run(.sequence([
            follow,
            .run { [weak invader] in
                invader?.isDiving = false
                invader?.isBusy = false
                invader?.zRotation = .pi
            }
        ]))
    }

    private func updateBullets(dt: TimeInterval) {
        for case let bullet as Bullet in children {
            bullet.advance(dt: dt)
            if bullet.isOffScreen {
                bullet.removeFromParent()
            }
        }
    }

    // MARK: - Contacts

    func didBegin(_ contact: SKPhysicsContact) {
        let mask = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask

        if mask == (PhysicsCategory.playerBullet | PhysicsCategory.enemy) {
            let bulletBody = contact.bodyA.categoryBitMask == PhysicsCategory.playerBullet ? contact.bodyA : contact.bodyB
            let invaderBody = contact.bodyA.categoryBitMask == PhysicsCategory.enemy ? contact.bodyA : contact.bodyB
            guard let bullet = bulletBody.node as? Bullet, let invader = invaderBody.node as? Invader, invader.parent != nil else { return }
            bullet.removeFromParent()
            destroyInvader(invader, awardScore: true)
            return
        }

        if mask == (PhysicsCategory.player | PhysicsCategory.enemy) {
            guard !player.isInvulnerable, !isGameOver else { return }
            let invaderBody = contact.bodyA.categoryBitMask == PhysicsCategory.enemy ? contact.bodyA : contact.bodyB
            if let invader = invaderBody.node as? Invader, invader.parent != nil {
                destroyInvader(invader, awardScore: false)
            }
            if !isPreviewCapture { loseLife() }
            return
        }

        if mask == (PhysicsCategory.player | PhysicsCategory.enemyBullet) {
            guard !player.isInvulnerable, !isGameOver else { return }
            let bulletBody = contact.bodyA.categoryBitMask == PhysicsCategory.enemyBullet ? contact.bodyA : contact.bodyB
            bulletBody.node?.removeFromParent()
            if !isPreviewCapture { loseLife() }
        }
    }

    private func destroyInvader(_ invader: Invader, awardScore: Bool) {
        if awardScore {
            let multiplier = invader.isDiving ? 2 : 1
            score += invader.rank.baseScore * multiplier
        }
        Explosion.spawn(at: invader.position, in: self, scale: invader.size.width / 42)
        run(.playSoundFileNamed(SoundName.invaderKilled, waitForCompletion: false))
        formation.remove(invader)
        invader.removeFromParent()
        checkWaveClear()
    }

    private func checkWaveClear() {
        guard formation.remaining == 0, !isWaveTransitioning, !isGameOver else { return }
        isWaveTransitioning = true
        let bonus = wave * 100
        score += bonus
        hud.hideWaveBanner()
        run(.playSoundFileNamed(SoundName.waveClear, waitForCompletion: false))
        hud.showWaveClear(wave: wave, bonus: bonus)
        run(.sequence([
            .wait(forDuration: 1.6),
            .run { [weak self] in
                guard let self else { return }
                self.wave += 1
                self.spawnWave(self.wave)
                self.isWaveTransitioning = false
            }
        ]))
    }

    private func loseLife() {
        lives -= 1
        Explosion.spawn(at: player.position, in: self, scale: 1.0)
        shakeCamera()

        if lives <= 0 {
            triggerGameOver()
        } else {
            run(.playSoundFileNamed(SoundName.playerHit, waitForCompletion: false))
            player.position = CGPoint(x: size.width / 2, y: size.height * GameConfig.playerFixedYFraction)
            moveTargetX = nil
            player.startInvulnerability()
        }
    }

    private func triggerGameOver() {
        isGameOver = true
        hud.hideWaveBanner()
        Explosion.spawn(at: player.position, in: self, scale: 1.4)
        player.removeFromParent()
        run(.playSoundFileNamed(SoundName.shipExplosion, waitForCompletion: false))

        let isNewHigh = GameManager.shared.submitScore(score)
        hud.showGameOver(score: score, highScore: GameManager.shared.highScore, wave: wave, isNewHigh: isNewHigh)
        shakeCamera()
    }

    private func shakeCamera() {
        let original = cameraNode.position
        let shake = SKAction.sequence([
            .moveBy(x: 10, y: -6, duration: 0.04),
            .moveBy(x: -18, y: 10, duration: 0.05),
            .moveBy(x: 14, y: -8, duration: 0.05),
            .move(to: original, duration: 0.05)
        ])
        cameraNode.run(shake)
    }

    private func restart() {
        guard let view else { return }
        let nextScene = GameScene(size: size)
        nextScene.scaleMode = scaleMode
        view.presentScene(nextScene, transition: .fade(withDuration: 0.3))
    }
}
