import CoreGraphics

/// Tracks the current wave's grid of invaders and their fixed home (sway-free)
/// slot positions. Not an SKNode — GameScene owns and positions the actual
/// Invader nodes; this is pure bookkeeping so a wave-clear check is a simple count.
final class FormationGrid {
    let rows: Int
    let columns: Int
    let basePositions: [[CGPoint]]
    private(set) var slots: [[Invader?]]

    init(rows: Int, columns: Int, sceneSize: CGSize) {
        self.rows = rows
        self.columns = columns

        var positions = [[CGPoint]](repeating: [CGPoint](repeating: .zero, count: columns), count: rows)
        let totalWidth = CGFloat(columns - 1) * FormationConfig.columnSpacing
        let startX = (sceneSize.width - totalWidth) / 2
        for row in 0..<rows {
            let y = sceneSize.height - FormationConfig.topMargin - CGFloat(row) * FormationConfig.rowSpacing
            for col in 0..<columns {
                let x = startX + CGFloat(col) * FormationConfig.columnSpacing
                positions[row][col] = CGPoint(x: x, y: y)
            }
        }
        self.basePositions = positions
        self.slots = [[Invader?]](repeating: [Invader?](repeating: nil, count: columns), count: rows)
    }

    var remaining: Int {
        slots.reduce(0) { $0 + $1.compactMap { $0 }.count }
    }

    func set(_ invader: Invader, row: Int, col: Int) {
        slots[row][col] = invader
    }

    func remove(_ invader: Invader) {
        guard invader.row < rows, invader.col < columns else { return }
        if slots[invader.row][invader.col] === invader {
            slots[invader.row][invader.col] = nil
        }
    }

    func allInvaders() -> [Invader] {
        slots.flatMap { $0 }.compactMap { $0 }
    }

    /// A random idle (not entering/diving) invader eligible to start a new dive.
    func pickDiveCandidate() -> Invader? {
        allInvaders().filter { !$0.isBusy }.randomElement()
    }
}
