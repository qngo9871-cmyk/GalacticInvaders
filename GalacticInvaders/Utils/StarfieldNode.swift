import SpriteKit

/// Three-depth parallax starfield (slow/small, mid, fast/bright) with gentle
/// twinkle and additive blending — real depth instead of one flat scrolling tile.
final class StarfieldNode: SKNode {
    private struct Layer {
        let speed: CGFloat
        let node: SKNode
    }

    private var layers: [Layer] = []

    init(sceneSize: CGSize) {
        super.init()
        zPosition = -20
        setupLayer(texture: "starSmall", count: 40, speed: 18, scale: 0.5, alpha: 0.35, sceneSize: sceneSize)
        setupLayer(texture: "starMedium", count: 26, speed: 34, scale: 0.7, alpha: 0.55, sceneSize: sceneSize)
        setupLayer(texture: "starLarge", count: 14, speed: 58, scale: 1.0, alpha: 0.85, sceneSize: sceneSize)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupLayer(texture: String, count: Int, speed: CGFloat, scale: CGFloat, alpha: CGFloat, sceneSize: CGSize) {
        let layerNode = SKNode()
        addChild(layerNode)
        let tex = SpriteLoader.texture(texture)
        for _ in 0..<count {
            let star = SKSpriteNode(texture: tex)
            star.setScale(scale * CGFloat.random(in: 0.7...1.3))
            star.alpha = alpha * CGFloat.random(in: 0.6...1.0)
            star.blendMode = .add
            star.position = CGPoint(x: CGFloat.random(in: 0...sceneSize.width), y: CGFloat.random(in: 0...sceneSize.height))
            layerNode.addChild(star)

            let d = Double.random(in: 1.2...2.4)
            star.run(.repeatForever(.sequence([
                .fadeAlpha(to: star.alpha * 0.4, duration: d),
                .fadeAlpha(to: star.alpha, duration: d)
            ])))
        }
        layers.append(Layer(speed: speed, node: layerNode))
    }

    func update(dt: TimeInterval, sceneSize: CGSize) {
        for layer in layers {
            for case let star as SKSpriteNode in layer.node.children {
                star.position.y -= layer.speed * CGFloat(dt)
                if star.position.y < -10 {
                    star.position.y = sceneSize.height + 10
                    star.position.x = CGFloat.random(in: 0...sceneSize.width)
                }
            }
        }
    }
}
