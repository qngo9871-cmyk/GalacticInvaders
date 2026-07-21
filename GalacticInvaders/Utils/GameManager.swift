import Foundation

final class GameManager {
    static let shared = GameManager()
    private let defaults = UserDefaults.standard

    private init() {}

    var highScore: Int {
        get { defaults.integer(forKey: GameConfig.Persist.highScoreKey) }
        set { defaults.set(newValue, forKey: GameConfig.Persist.highScoreKey) }
    }

    /// Returns true if this score beat the previous high score.
    @discardableResult
    func submitScore(_ score: Int) -> Bool {
        guard score > highScore else { return false }
        highScore = score
        return true
    }
}
