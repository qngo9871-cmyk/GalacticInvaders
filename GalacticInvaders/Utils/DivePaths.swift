import CoreGraphics

/// Bezier paths used for formation entrance swoops and dive-bomb attacks.
enum DivePaths {
    /// Curved entrance from an off-screen spawn point into a formation slot,
    /// alternating curve direction by `side` (-1 left, +1 right) so entering
    /// columns don't all fly the same predictable line.
    static func entrance(from start: CGPoint, to end: CGPoint, side: CGFloat, sceneSize: CGSize) -> CGPath {
        let path = CGMutablePath()
        path.move(to: start)
        let control1 = CGPoint(x: start.x - side * sceneSize.width * 0.15, y: sceneSize.height * 0.78)
        let control2 = CGPoint(x: end.x + side * 40, y: end.y + sceneSize.height * 0.12)
        path.addCurve(to: end, control1: control1, control2: control2)
        return path
    }

    /// A down-and-back-up swoop: dives from the formation slot toward the player's
    /// current x, then loops back to the same slot. Survivors return to formation
    /// rather than vanishing, so a wave can only be cleared by shooting everyone.
    static func dive(from start: CGPoint, playerPosition: CGPoint, sceneSize: CGSize) -> CGPath {
        let path = CGMutablePath()
        path.move(to: start)

        let swoopX = playerPosition.x + CGFloat.random(in: -60...60)
        let bottomY = max(playerPosition.y + 70, sceneSize.height * 0.12)
        let bottom = CGPoint(x: swoopX, y: bottomY)

        let down1 = CGPoint(x: start.x + (swoopX - start.x) * 0.3, y: start.y - (start.y - bottomY) * 0.35)
        let down2 = CGPoint(x: swoopX - (swoopX - start.x) * 0.2, y: bottomY + (start.y - bottomY) * 0.25)
        path.addCurve(to: bottom, control1: down1, control2: down2)

        let up1 = CGPoint(x: bottom.x - (bottom.x - start.x) * 0.2, y: bottomY + (start.y - bottomY) * 0.35)
        let up2 = CGPoint(x: start.x + (bottom.x - start.x) * 0.15, y: start.y - (start.y - bottomY) * 0.15)
        path.addCurve(to: start, control1: up1, control2: up2)

        return path
    }
}
