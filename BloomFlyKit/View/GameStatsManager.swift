import Foundation

struct GameStatistics: Codable {
    var totalTaps: Int
    var totalScore: Int
}

class GameStatsManager {
    static let shared = GameStatsManager()
    private let key = "GameStatistics"

    private init() {}

    func load() -> GameStatistics {
        if let data = UserDefaults.standard.data(forKey: key),
           let stats = try? JSONDecoder().decode(GameStatistics.self, from: data) {
            return stats
        }
        
        return GameStatistics(totalTaps: 0, totalScore: 0)
    }

    func save(_ stats: GameStatistics) {
        if let data = try? JSONEncoder().encode(stats) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func update(taps: Int = 0, steps: Int = 0, score: Int = 0, entries: Int = 0) {
        var stats = load()
        stats.totalTaps += taps
        stats.totalScore += score
        save(stats)
    }
}
