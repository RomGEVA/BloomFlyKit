import Foundation
import SwiftUI

class AchievementSystem: ObservableObject {
    static let shared = AchievementSystem()
    
    @Published var achievements: [Achievement] = []
    @Published var totalScore: Int = 0
    @Published var gamesPlayed: Int = 0
    @Published var perfectGames: Int = 0
    
    struct Achievement: Identifiable, Codable {
        let id = UUID()
        let title: String
        let description: String
        let iconName: String
        let requirement: Int
        let type: AchievementType
        var isUnlocked: Bool = false
        let reward: Int
        
        enum AchievementType: String, Codable, CaseIterable {
            case gamesPlayed = "gamesPlayed"
            case perfectScore = "perfectScore"
            case totalScore = "totalScore"
            case consecutiveWins = "consecutiveWins"
            case themeCollector = "themeCollector"
        }
    }
    
    private init() {
        setupAchievements()
        loadProgress()
    }
    
    private func setupAchievements() {
        achievements = [
            Achievement(title: "First Steps", description: "Play your first game", iconName: "gamecontroller.fill", requirement: 1, type: .gamesPlayed, reward: 100),
            Achievement(title: "Gamer", description: "Play 10 games", iconName: "gamecontroller", requirement: 10, type: .gamesPlayed, reward: 250),
            Achievement(title: "Veteran", description: "Play 50 games", iconName: "trophy.fill", requirement: 50, type: .gamesPlayed, reward: 500),
            Achievement(title: "Perfect Player", description: "Get a perfect score", iconName: "star.fill", requirement: 1, type: .perfectScore, reward: 1000),
            Achievement(title: "Score Hunter", description: "Reach 1000 total score", iconName: "target", requirement: 1000, type: .totalScore, reward: 300),
            Achievement(title: "Master Scorer", description: "Reach 5000 total score", iconName: "crown.fill", requirement: 5000, type: .totalScore, reward: 750),
            Achievement(title: "Unstoppable", description: "Win 5 games in a row", iconName: "flame.fill", requirement: 5, type: .consecutiveWins, reward: 400),
            Achievement(title: "Theme Explorer", description: "Try all three themes", iconName: "paintbrush.fill", requirement: 3, type: .themeCollector, reward: 200)
        ]
    }
    
    func unlockAchievement(_ achievement: Achievement) {
        if let index = achievements.firstIndex(where: { $0.id == achievement.id }) {
            achievements[index].isUnlocked = true
            totalScore += achievement.reward
            saveProgress()
        }
    }
    
    func checkAchievements() {
        for achievement in achievements {
            if !achievement.isUnlocked {
                switch achievement.type {
                case .gamesPlayed:
                    if gamesPlayed >= achievement.requirement {
                        unlockAchievement(achievement)
                    }
                case .perfectScore:
                    if perfectGames >= achievement.requirement {
                        unlockAchievement(achievement)
                    }
                case .totalScore:
                    if totalScore >= achievement.requirement {
                        unlockAchievement(achievement)
                    }
                case .consecutiveWins:
                    // This would need to be implemented in the game logic
                    break
                case .themeCollector:
                    // This would need to be implemented in the theme system
                    break
                }
            }
        }
    }
    
    func addGamePlayed() {
        gamesPlayed += 1
        checkAchievements()
        saveProgress()
    }
    
    func addPerfectGame() {
        perfectGames += 1
        checkAchievements()
        saveProgress()
    }
    
    func addScore(_ score: Int) {
        totalScore += score
        checkAchievements()
        saveProgress()
    }
    
    private func saveProgress() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(achievements) {
            UserDefaults.standard.set(encoded, forKey: "achievements")
        }
        UserDefaults.standard.set(totalScore, forKey: "totalScore")
        UserDefaults.standard.set(gamesPlayed, forKey: "gamesPlayed")
        UserDefaults.standard.set(perfectGames, forKey: "perfectGames")
    }
    
    private func loadProgress() {
        if let data = UserDefaults.standard.data(forKey: "achievements"),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = decoded
        }
        
        totalScore = UserDefaults.standard.integer(forKey: "totalScore")
        gamesPlayed = UserDefaults.standard.integer(forKey: "gamesPlayed")
        perfectGames = UserDefaults.standard.integer(forKey: "perfectGames")
    }
    
    func resetProgress() {
        achievements = achievements.map { achievement in
            var newAchievement = achievement
            newAchievement.isUnlocked = false
            return newAchievement
        }
        totalScore = 0
        gamesPlayed = 0
        perfectGames = 0
        saveProgress()
    }
}
