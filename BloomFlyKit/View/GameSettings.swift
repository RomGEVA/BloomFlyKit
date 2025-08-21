import Foundation
import SwiftUI

class GameSettings: ObservableObject {
    static let shared = GameSettings()
    
    @Published var soundEnabled: Bool {
        didSet {
            UserDefaults.standard.set(soundEnabled, forKey: "soundEnabled")
        }
    }
    
    @Published var vibrationEnabled: Bool {
        didSet {
            UserDefaults.standard.set(vibrationEnabled, forKey: "vibrationEnabled")
        }
    }
    
    @Published var difficultyLevel: DifficultyLevel {
        didSet {
            UserDefaults.standard.set(difficultyLevel.rawValue, forKey: "difficultyLevel")
        }
    }
    
    enum DifficultyLevel: Int {
        case easy = 0
        case medium = 1
        case hard = 2
        
        var scoreMultiplier: Double {
            switch self {
            case .easy: return 1.0
            case .medium: return 1.5
            case .hard: return 2.0
            }
        }
        
        var timeMultiplier: Double {
            switch self {
            case .easy: return 1.2
            case .medium: return 1.0
            case .hard: return 0.8
            }
        }
    }
    
    private init() {
        self.soundEnabled = UserDefaults.standard.bool(forKey: "soundEnabled")
        self.vibrationEnabled = UserDefaults.standard.bool(forKey: "vibrationEnabled")
        
        if let savedDifficulty = UserDefaults.standard.object(forKey: "difficultyLevel") as? Int,
           let difficulty = DifficultyLevel(rawValue: savedDifficulty) {
            self.difficultyLevel = difficulty
        } else {
            self.difficultyLevel = .medium
        }
    }
    
    func resetAllData() {
        // Reset game progress
        let domain = Bundle.main.bundleIdentifier!
        UserDefaults.standard.removePersistentDomain(forName: domain)
        UserDefaults.standard.synchronize()
        
        // Reset settings to defaults
        self.soundEnabled = false
        self.vibrationEnabled = false
        self.difficultyLevel = .medium
        
        // Reset level progress
        LevelManager().resetProgress()
        
        // Reset achievements
        AchievementSystem.shared.resetProgress()
    }
} 
