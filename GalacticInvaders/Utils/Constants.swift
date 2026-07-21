import CoreGraphics
import Foundation

struct PhysicsCategory {
    static let none: UInt32 = 0
    static let player: UInt32 = 1 << 0
    static let playerBullet: UInt32 = 1 << 1
    static let enemy: UInt32 = 1 << 2
    static let enemyBullet: UInt32 = 1 << 3
}

enum GameConfig {
    static let arenaMargin: CGFloat = 24
    // Kept well above where a dragging thumb naturally rests near the bottom
    // edge, so the finger doesn't sit directly over (and hide) the ship.
    static let playerFixedYFraction: CGFloat = 0.22
    static let playerMaxSpeed: CGFloat = 480
    static let playerBulletSpeed: CGFloat = 680
    static let playerFireRate: TimeInterval = 0.3
    static let enemyBulletSpeed: CGFloat = 360
    /// Random angle jitter so diver shots have a genuine miss chance.
    static let aimSpreadRadians: CGFloat = 0.12

    static let startingLives = 3
    static let invulnerabilityDuration: TimeInterval = 1.6

    enum Persist {
        static let highScoreKey = "galacticinvaders.highScore"
    }
}

enum FormationConfig {
    static let rows = 5
    static let columns = 6
    static let columnSpacing: CGFloat = 52
    static let rowSpacing: CGFloat = 46
    /// Distance from the top of the screen down to the first (commander) row.
    static let topMargin: CGFloat = 150
    static let entranceStagger: TimeInterval = 0.045
    static let entranceDuration: TimeInterval = 1.1
    /// Idle formation gently sways left-right as a group, classic Galaxian-style.
    static let swayAmplitude: CGFloat = 14
    static let swayFrequency: Double = 0.6
}

/// Wave-scaled difficulty knobs — everything ramps per cleared wave rather than
/// per elapsed time, since this is a wave-based game, not an endless survival one.
enum WaveConfig {
    static func diveInterval(_ wave: Int) -> TimeInterval { max(0.4, 1.2 - Double(wave - 1) * 0.1) }
    static func maxSimultaneousDivers(_ wave: Int) -> Int { min(4, 2 + (wave - 1) / 2) }
    static func diveDuration(_ wave: Int) -> TimeInterval { max(1.3, 2.6 - Double(wave - 1) * 0.12) }
    static func diverFireInterval(_ wave: Int) -> TimeInterval { max(0.45, 1.0 - Double(wave - 1) * 0.06) }
}

/// Row band (top to bottom) determines an invader's rank, sprite, and score value —
/// divers are worth 2x their base score when shot mid-dive (rewards targeting the threat).
enum InvaderRank: CaseIterable {
    case commander, elite, trooper, grunt

    static func forRow(_ row: Int) -> InvaderRank {
        switch row {
        case 0: return .commander
        case 1: return .elite
        case 2, 3: return .trooper
        default: return .grunt
        }
    }

    var spriteName: String {
        switch self {
        case .commander: return "invaderCommander"
        case .elite: return "invaderElite"
        case .trooper: return "invaderTrooper"
        case .grunt: return "invaderGrunt"
        }
    }

    var baseScore: Int {
        switch self {
        case .commander: return 60
        case .elite: return 40
        case .trooper: return 20
        case .grunt: return 10
        }
    }

    var displaySize: CGSize {
        switch self {
        case .commander: return CGSize(width: 46, height: 46)
        case .elite: return CGSize(width: 46, height: 40)
        case .trooper: return CGSize(width: 44, height: 38)
        case .grunt: return CGSize(width: 42, height: 36)
        }
    }
}
