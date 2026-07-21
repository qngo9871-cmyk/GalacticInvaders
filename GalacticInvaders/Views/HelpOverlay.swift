import SpriteKit

/// Reusable instructions panel — shown automatically on first launch and
/// reachable anytime after via a persistent "?" button (title screen + in-game HUD).
final class HelpOverlay: SKNode {
    init(sceneSize: CGSize, lines: [String]) {
        super.init()
        zPosition = 500

        let dim = SKShapeNode(rectOf: sceneSize)
        dim.fillColor = SKColor(white: 0, alpha: 0.9)
        dim.strokeColor = .clear
        dim.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)
        addChild(dim)

        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.text = "HOW TO PLAY"
        titleLabel.fontSize = 24
        titleLabel.fontColor = .white
        titleLabel.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height * 0.66)
        addChild(titleLabel)

        var y = sceneSize.height * 0.66 - 44
        for line in lines {
            let label = SKLabelNode(fontNamed: "AvenirNext-Medium")
            label.text = line
            label.fontSize = 16
            label.fontColor = SKColor(white: 1, alpha: 0.88)
            label.position = CGPoint(x: sceneSize.width / 2, y: y)
            addChild(label)
            y -= 28
        }

        let dismiss = SKLabelNode(fontNamed: "AvenirNext-Bold")
        dismiss.text = "TAP TO CLOSE"
        dismiss.fontSize = 16
        dismiss.fontColor = SKColor(white: 1, alpha: 0.65)
        dismiss.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height * 0.12)
        dismiss.run(.repeatForever(.sequence([.fadeAlpha(to: 0.35, duration: 0.6), .fadeAlpha(to: 0.65, duration: 0.6)])))
        addChild(dismiss)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

/// Small persistent "?" button — tap to open HelpOverlay.
final class HelpButton: SKLabelNode {
    override init() {
        super.init()
        fontName = "AvenirNext-Bold"
        text = "?"
        fontSize = 18
        fontColor = .white
        verticalAlignmentMode = .center
        horizontalAlignmentMode = .center
        zPosition = 400

        let bg = SKShapeNode(circleOfRadius: 16)
        bg.fillColor = SKColor(white: 1, alpha: 0.15)
        bg.strokeColor = SKColor(white: 1, alpha: 0.4)
        bg.lineWidth = 1
        bg.zPosition = -1
        addChild(bg)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Hit-test with a generous radius rather than relying on label glyph bounds.
    func contains(touchAt point: CGPoint, in parent: SKNode) -> Bool {
        let local = convert(point, from: parent)
        return hypot(local.x, local.y) <= 22
    }
}
