import SpriteKit
import UIKit

final class TitleScene: SKScene {
    private var helpOverlay: HelpOverlay?
    private var helpButton: HelpButton!
    private var starfield: StarfieldNode!

    private static let onboardingKey = "galacticinvaders.hasSeenOnboarding"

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
        backgroundColor = SKColor(red: 0.03, green: 0.05, blue: 0.04, alpha: 1.0)

        starfield = StarfieldNode(sceneSize: size)
        addChild(starfield)

        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "GALACTIC INVADERS"
        title.fontSize = 34
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.66)
        addChild(title)

        let subtitle = SKLabelNode(fontNamed: "AvenirNext-Medium")
        subtitle.text = "Drag to move · Auto-fire · Clear the waves"
        subtitle.fontSize = 14
        subtitle.fontColor = SKColor(white: 1, alpha: 0.7)
        subtitle.position = CGPoint(x: size.width / 2, y: size.height * 0.66 - 30)
        addChild(subtitle)

        addFormationPreview()

        let ship = SKSpriteNode(texture: SpriteLoader.texture("playerShip"))
        ship.size = CGSize(width: 56, height: 56)
        ship.position = CGPoint(x: size.width / 2, y: size.height * 0.22)
        addChild(ship)

        let highScore = SKLabelNode(fontNamed: "AvenirNext-Medium")
        highScore.text = "BEST \(GameManager.shared.highScore)"
        highScore.fontSize = 16
        highScore.fontColor = SKColor(white: 1, alpha: 0.6)
        highScore.position = CGPoint(x: size.width / 2, y: size.height * 0.15)
        addChild(highScore)

        let start = SKLabelNode(fontNamed: "AvenirNext-Bold")
        start.text = "TAP TO START"
        start.fontSize = 18
        start.fontColor = .white
        start.position = CGPoint(x: size.width / 2, y: size.height * 0.08)
        start.run(.repeatForever(.sequence([.fadeAlpha(to: 0.35, duration: 0.7), .fadeAlpha(to: 1.0, duration: 0.7)])))
        addChild(start)

        helpButton = HelpButton()
        helpButton.position = CGPoint(x: size.width - 32, y: size.height - 44)
        addChild(helpButton)

        #if DEBUG
        if ProcessInfo.processInfo.environment["GI_SKIP_ONBOARDING"] != nil {
            UserDefaults.standard.set(true, forKey: Self.onboardingKey)
        }
        #endif
        if !UserDefaults.standard.bool(forKey: Self.onboardingKey) {
            showHelp()
            UserDefaults.standard.set(true, forKey: Self.onboardingKey)
        }
    }

    /// Small decorative preview of a formation grid — establishes the genre at a glance.
    private func addFormationPreview() {
        let previewRows = 3
        let previewCols = 7
        let spacing: CGFloat = 30
        let totalWidth = CGFloat(previewCols - 1) * spacing
        let startX = size.width / 2 - totalWidth / 2
        let topY = size.height * 0.66 - 62

        let ranks: [InvaderRank] = [.commander, .elite, .trooper]
        for row in 0..<previewRows {
            for col in 0..<previewCols {
                let icon = SKSpriteNode(texture: SpriteLoader.texture(ranks[row].spriteName))
                icon.size = CGSize(width: 20, height: 18)
                icon.zRotation = .pi
                icon.alpha = 0.9
                icon.position = CGPoint(x: startX + CGFloat(col) * spacing, y: topY - CGFloat(row) * 26)
                addChild(icon)
            }
        }
    }

    private func showHelp() {
        let overlay = HelpOverlay(sceneSize: size, lines: helpLines)
        addChild(overlay)
        helpOverlay = overlay
    }

    override func update(_ currentTime: TimeInterval) {
        starfield.update(dt: 1.0 / 60.0, sceneSize: size)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)

        if helpOverlay != nil {
            helpOverlay?.removeFromParent()
            helpOverlay = nil
            return
        }

        if helpButton.contains(touchAt: loc, in: self) {
            showHelp()
            return
        }

        guard let view else { return }
        let nextScene = GameScene(size: size)
        nextScene.scaleMode = scaleMode
        view.presentScene(nextScene, transition: .fade(withDuration: 0.4))
    }
}
