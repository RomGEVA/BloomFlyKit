import SwiftUI

/*
 Тестовый файл для проверки компиляции всех компонентов приложения.
 Этот файл можно удалить после успешной компиляции.
 */

struct TestCompilation: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var achievementSystem = AchievementSystem.shared
    @ObservedObject private var gameSettings = GameSettings.shared
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Test Compilation")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Current Theme: \(themeManager.currentTheme.displayName)")
                .foregroundColor(themeManager.currentTheme.primaryColor)
            
            Text("Total Score: \(achievementSystem.totalScore)")
            
            Text("Difficulty: \(gameSettings.difficultyLevel.rawValue)")
            
            // Test theme switching
            Button("Switch to Blue Theme") {
                themeManager.setTheme(.blue)
            }
            .padding()
            .background(themeManager.currentTheme.primaryColor)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            Button("Switch to Gold Theme") {
                themeManager.setTheme(.gold)
            }
            .padding()
            .background(themeManager.currentTheme.primaryColor)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            Button("Switch to Red Theme") {
                themeManager.setTheme(.red)
            }
            .padding()
            .background(themeManager.currentTheme.primaryColor)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding()
    }
}

#Preview {
    TestCompilation()
}
