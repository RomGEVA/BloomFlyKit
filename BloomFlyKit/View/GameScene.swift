import Foundation
import SpriteKit
import SwiftUI

class GameScene: SKScene {
    weak var gameState: GameState?
    
    enum TileColor: CaseIterable {
        case red, blue, green, yellow, gray, brown, indigo, purple
        
        var spriteName: String {
            switch self {
            case .red: return "gsf1"
            case .blue: return "gsf2"
            case .green: return "gsf3"
            case .yellow: return "gsf4"
            case .gray: return "gsf5"
            case .brown: return "gsf6"
            case .indigo: return "gsf7"
            case .purple: return "gsf8"
            }
        }

        var color: UIColor {
            switch self {
            case .red: return UIColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 1.0)
            case .blue: return UIColor(red: 0.0, green: 0.8, blue: 1.0, alpha: 1.0)
            case .green: return UIColor(red: 0.3, green: 1.0, blue: 0.3, alpha: 1.0)
            case .yellow: return UIColor(red: 1.0, green: 0.85, blue: 0.0, alpha: 1.0)
            case .gray: return UIColor(red: 0.9, green: 0.9, blue: 1.0, alpha: 1.0)
            case .brown: return UIColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)
            case .indigo: return UIColor(red: 0.5, green: 0.5, blue: 1.0, alpha: 1.0)
            case .purple: return UIColor(red: 1.0, green: 0.4, blue: 1.0, alpha: 1.0)
            }
        }
    }
    
    private(set) var score = 0 {
        didSet {
            gameState?.addScore(score - oldValue)
        }
    }
    
    private var currentDifficulty: GameSettings.DifficultyLevel = .medium
    
    private let _unused1: Int = 0
    private let _unused2: String = "dummy"
    private var _unusedArray: [Int] = []

    var scoreUpdateHandler: ((Int) -> Void)?
    private var _unusedHandler: (() -> Void)?
    
    class Tile {
        var Color: TileColor
        var Node: SKSpriteNode?
        private let _unusedFlag: Bool = false
        
        init(color: TileColor) {
            self.Color = color
        }
    }

    let Columns = 8
    let Rows = 8
    let TileSize: CGFloat = 40
    var Grid: [[Tile?]] = []
    private var _unusedGrid: [[Int]] = []

    var SelectedTile: (col: Int, row: Int)? = nil
    var Step = 0

    private var remainingTime: Int = 0

    override init() {
        super.init(size: CGSize(width: 350, height: 350))
        self.scaleMode = .aspectFit
        self.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        self.backgroundColor = .clear
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        view.allowsTransparency = true
        view.backgroundColor = .clear
        view.isOpaque = false
        setupGrid()
        renderGrid()
    }

    func setupLevel(_ level: GameLevel) {
        removeAllChildren()
        currentDifficulty = GameSettings.shared.difficultyLevel
        let adjustedTime = Int(Double(level.timeLimit) * currentDifficulty.timeMultiplier)
        remainingTime = adjustedTime
        setupGrid()
        renderGrid()
    }

    func setupGrid() {
        Grid = Array(repeating: Array(repeating: nil, count: Rows), count: Columns)
        for col in 0..<Columns {
            for row in 0..<Rows {
                var newTile: Tile
                repeat {
                    newTile = Tile(color: TileColor.allCases.randomElement()!)
                    Grid[col][row] = newTile
                } while hasMatch(in: Grid)
            }
        }
    }

    func renderGrid() {
        let gridWidth = CGFloat(Columns) * TileSize
        let gridHeight = CGFloat(Rows) * TileSize
        let startX = -gridWidth / 2 + TileSize / 2
        let startY = -gridHeight / 2 + TileSize / 2
        
        for col in 0..<Columns {
            for row in 0..<Rows {
                if let tile = Grid[col][row] {
                    let node = SKSpriteNode(imageNamed: tile.Color.spriteName)
                    node.size = CGSize(width: TileSize, height: TileSize)
                    node.position = CGPoint(
                        x: startX + CGFloat(col) * TileSize,
                        y: startY + CGFloat(row) * TileSize
                    )
                    addChild(node)
                    tile.Node = node
                }
            }
        }
    }

    func PositionFor(col: Int, row: Int) -> CGPoint {
        let gridWidth = CGFloat(Columns) * TileSize
        let gridHeight = CGFloat(Rows) * TileSize
        let startX = -gridWidth / 2 + TileSize / 2
        let startY = -gridHeight / 2 + TileSize / 2
        return CGPoint(
            x: startX + CGFloat(col) * TileSize,
            y: startY + CGFloat(row) * TileSize
        )
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        let col = Int((location.x + CGFloat(Columns) * TileSize / 2) / TileSize)
        let row = Int((location.y + CGFloat(Rows) * TileSize / 2) / TileSize)
        guard col >= 0, col < Columns, row >= 0, row < Rows else { return }

        Step += 1

        if let first = SelectedTile {
            if abs(first.col - col) + abs(first.row - row) == 1 {
                swapTiles(from: first, to: (col, row))
                SelectedTile = nil
            } else {
                SelectedTile = (col, row)
                HighlightTile(at: (col, row))
            }
        } else {
            SelectedTile = (col, row)
            HighlightTile(at: (col, row))
        }
    }

    func HighlightTile(at position: (col: Int, row: Int)) {
        guard let tile = Grid[position.col][position.row] else { return }
        if let node = tile.Node {
            node.run(SKAction.sequence([
                SKAction.scale(to: 1.1, duration: 0.2),
                SKAction.scale(to: 1.0, duration: 0.2)
            ]))
        }
    }

    func swapTiles(from: (col: Int, row: Int), to: (col: Int, row: Int)) {
        guard let tileA = Grid[from.col][from.row], let tileB = Grid[to.col][to.row],
              let nodeA = tileA.Node, let nodeB = tileB.Node else { return }
        
        let posB = nodeB.position
        let posA = nodeA.position
        nodeA.run(SKAction.move(to: posB, duration: 0.2))
        nodeB.run(SKAction.move(to: posA, duration: 0.2))

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            var tempGrid = self.Grid
            tempGrid[from.col][from.row] = tileB
            tempGrid[to.col][to.row] = tileA

            if self.hasMatch(in: tempGrid) {
                self.Grid = tempGrid
                self.findAndRemoveMatches()
                self.fillHoles()
            } else {
                nodeA.run(SKAction.move(to: posA, duration: 0.2))
                nodeB.run(SKAction.move(to: posB, duration: 0.2))
            }
        }
    }

    func hasMatch(in grid: [[Tile?]]) -> Bool {
        for col in 0..<Columns {
            for row in 0..<Rows {
                guard let color = grid[col][row]?.Color else { continue }
                if col <= Columns - 3 {
                    if let c1 = grid[col + 1][row]?.Color,
                       let c2 = grid[col + 2][row]?.Color,
                       c1 == color && c2 == color {
                        return true
                    }
                }
                if row <= Rows - 3 {
                    if let r1 = grid[col][row + 1]?.Color,
                       let r2 = grid[col][row + 2]?.Color,
                       r1 == color && r2 == color {
                        return true
                    }
                }
            }
        }
        return false
    }

    func findAndRemoveMatches() -> Bool {
        var matched: Set<CGPoint> = []
        for col in 0..<Columns {
            for row in 0..<Rows {
                guard let baseColor = Grid[col][row]?.Color else { continue }
                if col <= Columns - 3 {
                    if let c1 = Grid[col + 1][row]?.Color,
                       let c2 = Grid[col + 2][row]?.Color,
                       c1 == baseColor && c2 == baseColor {
                        matched.insert(CGPoint(x: col, y: row))
                        matched.insert(CGPoint(x: col + 1, y: row))
                        matched.insert(CGPoint(x: col + 2, y: row))
                        var nextCol = col + 3
                        while nextCol < Columns, let nextColor = Grid[nextCol][row]?.Color, nextColor == baseColor {
                            matched.insert(CGPoint(x: nextCol, y: row))
                            nextCol += 1
                        }
                    }
                }
                if row <= Rows - 3 {
                    if let r1 = Grid[col][row + 1]?.Color,
                       let r2 = Grid[col][row + 2]?.Color,
                       r1 == baseColor && r2 == baseColor {
                        matched.insert(CGPoint(x: col, y: row))
                        matched.insert(CGPoint(x: col, y: row + 1))
                        matched.insert(CGPoint(x: col, y: row + 2))
                        var nextRow = row + 3
                        while nextRow < Rows, let nextColor = Grid[col][nextRow]?.Color, nextColor == baseColor {
                            matched.insert(CGPoint(x: col, y: nextRow))
                            nextRow += 1
                        }
                    }
                }
            }
        }
        
        guard matched.count > 0 else {
            return false
        }
        
        for point in matched {
            let col = Int(point.x)
            let row = Int(point.y)
            Grid[col][row]?.Node?.run(SKAction.sequence([
                SKAction.scale(to: 0.1, duration: 0.2),
                SKAction.removeFromParent()
            ]))
            Grid[col][row] = nil
        }
        
        score += matched.count
        GameStatsManager.shared.update(score: matched.count)
        return true
    }

    func fillHoles() {
        for col in 0..<Columns {
            var newColumn: [Tile?] = Grid[col].filter { $0 != nil }
            let missing = Rows - newColumn.count
            for _ in 0..<missing {
                let tile = Tile(color: TileColor.allCases.randomElement()!)
                let node = SKSpriteNode(imageNamed: tile.Color.spriteName)
                node.size = CGSize(width: TileSize, height: TileSize)
                let startY = CGFloat(Rows) * TileSize / 2 + TileSize
                node.position = CGPoint(x: PositionFor(col: col, row: 0).x, y: startY)
                addChild(node)
                tile.Node = node
                newColumn.insert(tile, at: 0)
            }

            for row in 0..<Rows {
                let tile = newColumn[row]
                let targetPos = PositionFor(col: col, row: row)
                tile?.Node?.run(SKAction.move(to: targetPos, duration: 0.2))
            }
            Grid[col] = newColumn
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if self.findAndRemoveMatches() {
                self.fillHoles()
            }
        }
    }
}
