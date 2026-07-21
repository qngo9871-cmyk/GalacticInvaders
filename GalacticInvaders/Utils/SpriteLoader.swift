import SpriteKit

/// Every entity texture in Galactic Invaders resolves through here to a real imported
/// sprite (Kenney Space Shooter Redux). There is no procedural Core Graphics
/// fallback for anything the player looks at during play.
enum SpriteLoader {
    private static var cache: [String: SKTexture] = [:]

    static func texture(_ name: String) -> SKTexture {
        if let cached = cache[name] { return cached }
        let texture = SKTexture(imageNamed: name)
        // These are smooth-shaded vector-style sprites, not pixel art — linear
        // filtering keeps their gradients and edges crisp instead of blocky.
        texture.filteringMode = .linear
        cache[name] = texture
        return texture
    }
}
