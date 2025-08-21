import Foundation

class LevelManager: ObservableObject {
    @Published private(set) var levels: [GameLevel] = []
    
    init() {
        loadLevels()
    }
    
    private func loadLevels() {
        levels = [
            GameLevel(id: 1, targetScore: 100, timeLimit: 90, isUnlocked: true),
            GameLevel(id: 2, targetScore: 150, timeLimit: 80),
            GameLevel(id: 3, targetScore: 200, timeLimit: 70),
            GameLevel(id: 4, targetScore: 250, timeLimit: 60),
            GameLevel(id: 5, targetScore: 300, timeLimit: 50),
            GameLevel(id: 6, targetScore: 350, timeLimit: 40),
            GameLevel(id: 7, targetScore: 400, timeLimit: 30),
            GameLevel(id: 8, targetScore: 450, timeLimit: 20)
        ]
    }
    
    func getNextLevel(after currentId: Int) -> GameLevel? {
        guard let currentIndex = levels.firstIndex(where: { $0.id == currentId }) else { return nil }
        let nextIndex = currentIndex + 1
        guard nextIndex < levels.count else { return nil }
        return levels[nextIndex]
    }
    
    func unlockLevel(_ levelId: Int) {
        if let index = levels.firstIndex(where: { $0.id == levelId }) {
            var updatedLevel = levels[index]
            updatedLevel.isUnlocked = true
            levels[index] = updatedLevel
        }
    }
    
    func setHighScore(for levelId: Int, score: Int) {
        if let index = levels.firstIndex(where: { $0.id == levelId }) {
            var updatedLevel = levels[index]
            updatedLevel.highScore = max(updatedLevel.highScore, score)
            levels[index] = updatedLevel
        }
    }
    
    func resetProgress() {
        loadLevels() // This will reset all levels to their initial state
    }
}

struct GameLevel: Identifiable {
    let id: Int
    let targetScore: Int
    let timeLimit: Int
    var isUnlocked: Bool
    var highScore: Int
    
    init(id: Int, targetScore: Int, timeLimit: Int, isUnlocked: Bool = false, highScore: Int = 0) {
        self.id = id
        self.targetScore = targetScore
        self.timeLimit = timeLimit
        self.isUnlocked = isUnlocked
        self.highScore = highScore
    }
} 