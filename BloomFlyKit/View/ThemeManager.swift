import SwiftUI

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }
    
    enum AppTheme: String, CaseIterable {
        case blue = "blue"
        case gold = "gold"
        case red = "red"
        
        var primaryColor: Color {
            switch self {
            case .blue:
                return Color("bluApp")
            case .gold:
                return Color("goldApp")
            case .red:
                return Color("redApp")
            }
        }
        
        var secondaryColor: Color {
            switch self {
            case .blue:
                return Color.blue.opacity(0.3)
            case .gold:
                return Color.orange.opacity(0.3)
            case .red:
                return Color.pink.opacity(0.3)
            }
        }
        
        var accentColor: Color {
            switch self {
            case .blue:
                return Color.cyan
            case .gold:
                return Color.yellow
            case .red:
                return Color.red
            }
        }
        
        var gradientColors: [Color] {
            switch self {
            case .blue:
                return [Color("bluApp"), Color.blue.opacity(0.7)]
            case .gold:
                return [Color("goldApp"), Color.orange.opacity(0.7)]
            case .red:
                return [Color("redApp"), Color.pink.opacity(0.7)]
            }
        }
        
        var displayName: String {
            switch self {
            case .blue: return "Blue Theme"
            case .gold: return "Gold Theme"
            case .red: return "Red Theme"
            }
        }
        
        var iconName: String {
            switch self {
            case .blue: return "drop.fill"
            case .gold: return "star.fill"
            case .red: return "flame.fill"
            }
        }
    }
    
    private init() {
        if let savedTheme = UserDefaults.standard.string(forKey: "selectedTheme"),
           let theme = AppTheme(rawValue: savedTheme) {
            self.currentTheme = theme
        } else {
            self.currentTheme = .blue
        }
    }
    
    func setTheme(_ theme: AppTheme) {
        currentTheme = theme
    }
}
