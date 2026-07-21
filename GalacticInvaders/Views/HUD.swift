import SpriteKit

final class HUD: SKNode {
    private let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let highScoreLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
    private let waveLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
    private let livesNode = SKNode()
    private var gameOverOverlay: SKNode?
    private var helpOverlay: HelpOverlay?
    private let helpButton = HelpButton()
    private let sceneSize: CGSize
    private var lastLivesDrawn = -1

    var helpButtonPosition: CGPoint { helpButton.position }
    var isHelpVisible: Bool { helpOverlay != nil }

    init(sceneSize: CGSize) {
        self.sceneSize = sceneSize
        super.init()

        scoreLabel.fontSize = 30
        scoreLabel.fontColor = .white
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.position = CGPoint(x: -sceneSize.width / 2 + 18, y: sceneSize.height / 2 - 56)
        scoreLabel.text = "0"
        addChild(scoreLabel)

        waveLabel.fontSize = 14
        waveLabel.fontColor = SKColor(white: 1, alpha: 0.6)
        waveLabel.horizontalAlignmentMode = .left
        waveLabel.position = CGPoint(x: -sceneSize.width / 2 + 18, y: sceneSize.height / 2 - 76)
        waveLabel.text = "WAVE 1"
        addChild(waveLabel)

        highScoreLabel.fontSize = 14
        highScoreLabel.fontColor = SKColor(white: 1, alpha: 0.65)
        highScoreLabel.horizontalAlignmentMode = .right
        highScoreLabel.position = CGPoint(x: sceneSize.width / 2 - 18, y: sceneSize.height / 2 - 50)
        highScoreLabel.text = "BEST 0"
        addChild(highScoreLabel)

        livesNode.position = CGPoint(x: sceneSize.width / 2 - 18, y: sceneSize.height / 2 - 76)
        addChild(livesNode)

        helpButton.position = CGPoint(x: 0, y: sceneSize.height / 2 - 56)
        addChild(helpButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showHelp(lines: [String]) {
        guard helpOverlay == nil else { return }
        let overlay = HelpOverlay(sceneSize: sceneSize, lines: lines)
        addChild(overlay)
        helpOverlay = overlay
    }

    func hideHelp() {
        helpOverlay?.removeFromParent()
        helpOverlay = nil
    }

    func update(score: Int, highScore: Int, wave: Int, lives: Int) {
        scoreLabel.text = "\(score)"
        highScoreLabel.text = "BEST \(highScore)"
        waveLabel.text = "WAVE \(wave)"
        redrawLives(lives)
    }

    private func redrawLives(_ lives: Int) {
        guard lives != lastLivesDrawn else { return }
        lastLivesDrawn = lives
        livesNode.removeAllChildren()
        let count = max(0, lives)
        for i in 0..<count {
            let icon = SKSpriteNode(texture: SpriteLoader.texture("playerShip"))
            icon.size = CGSize(width: 18, height: 18)
            icon.position = CGPoint(x: -CGFloat(i) * 22, y: 0)
            livesNode.addChild(icon)
        }
    }

    /// Brief "WAVE N" banner shown when a new wave's formation finishes entering.
    func showWaveBanner(_ wave: Int) {
        hideWaveBanner()
        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.name = "waveBanner"
        label.text = "WAVE \(wave)"
        label.fontSize = 32
        label.fontColor = .white
        label.alpha = 0
        label.zPosition = 200
        // Below the formation's lowest row, comfortably clear of it — not a
        // fraction of screen height near the top (that crowded the bottom row).
        label.position = CGPoint(x: 0, y: 0)
        addChild(label)
        label.run(.sequence([
            .fadeIn(withDuration: 0.25),
            .wait(forDuration: 0.9),
            .fadeOut(withDuration: 0.4),
            .removeFromParent()
        ]))
    }

    /// Cancels any still-fading "WAVE N" banner — needed because game over (or a
    /// wave clear) can happen while it's mid-animation, otherwise it lingers and
    /// overlaps whatever's shown next.
    func hideWaveBanner() {
        childNode(withName: "waveBanner")?.removeAllActions()
        childNode(withName: "waveBanner")?.removeFromParent()
    }

    /// "WAVE CLEAR" banner with a bonus-score callout, shown between waves.
    func showWaveClear(wave: Int, bonus: Int) {
        hideWaveBanner()
        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = "WAVE \(wave) CLEAR!"
        label.fontSize = 30
        label.fontColor = SKColor(red: 0.3, green: 1.0, blue: 0.7, alpha: 1.0)
        label.alpha = 0
        label.zPosition = 200
        label.position = CGPoint(x: 0, y: 0)
        addChild(label)

        let bonusLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        bonusLabel.text = "+\(bonus) BONUS"
        bonusLabel.fontSize = 16
        bonusLabel.fontColor = SKColor(white: 1, alpha: 0.85)
        bonusLabel.alpha = 0
        bonusLabel.zPosition = 200
        bonusLabel.position = CGPoint(x: 0, y: sceneSize.height * 0.12 - 34)
        addChild(bonusLabel)

        for node in [label, bonusLabel] {
            node.run(.sequence([
                .fadeIn(withDuration: 0.25),
                .wait(forDuration: 1.0),
                .fadeOut(withDuration: 0.35),
                .removeFromParent()
            ]))
        }
    }

    func showGameOver(score: Int, highScore: Int, wave: Int, isNewHigh: Bool) {
        hideWaveBanner()
        let overlay = SKNode()
        overlay.zPosition = 100

        let dim = SKShapeNode(rectOf: CGSize(width: sceneSize.width, height: sceneSize.height))
        dim.fillColor = SKColor(white: 0, alpha: 0.72)
        dim.strokeColor = .clear
        overlay.addChild(dim)

        let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
        title.text = "GAME OVER"
        title.fontSize = 34
        title.fontColor = .white
        title.position = CGPoint(x: 0, y: 84)
        overlay.addChild(title)

        let scoreText = SKLabelNode(fontNamed: "AvenirNext-Medium")
        scoreText.text = "Score: \(score)"
        scoreText.fontSize = 20
        scoreText.fontColor = .white
        scoreText.position = CGPoint(x: 0, y: 40)
        overlay.addChild(scoreText)

        let waveText = SKLabelNode(fontNamed: "AvenirNext-Medium")
        waveText.text = "Wave Reached: \(wave)"
        waveText.fontSize = 16
        waveText.fontColor = SKColor(white: 1, alpha: 0.75)
        waveText.position = CGPoint(x: 0, y: 10)
        overlay.addChild(waveText)

        if isNewHigh {
            let banner = SKLabelNode(fontNamed: "AvenirNext-Bold")
            banner.text = "NEW HIGH SCORE!"
            banner.fontSize = 18
            banner.fontColor = SKColor(red: 0.3, green: 1.0, blue: 0.7, alpha: 1.0)
            banner.position = CGPoint(x: 0, y: -22)
            overlay.addChild(banner)
        } else {
            let best = SKLabelNode(fontNamed: "AvenirNext-Medium")
            best.text = "Best: \(highScore)"
            best.fontSize = 16
            best.fontColor = SKColor(white: 1, alpha: 0.7)
            best.position = CGPoint(x: 0, y: -22)
            overlay.addChild(best)
        }

        let restart = SKLabelNode(fontNamed: "AvenirNext-Bold")
        restart.text = "TAP TO RESTART"
        restart.fontSize = 16
        restart.fontColor = SKColor(white: 1, alpha: 0.85)
        restart.position = CGPoint(x: 0, y: -74)
        restart.run(.repeatForever(.sequence([.fadeAlpha(to: 0.3, duration: 0.6), .fadeAlpha(to: 0.85, duration: 0.6)])))
        overlay.addChild(restart)

        addChild(overlay)
        gameOverOverlay = overlay
    }

    func hideGameOver() {
        gameOverOverlay?.removeFromParent()
        gameOverOverlay = nil
    }
}
