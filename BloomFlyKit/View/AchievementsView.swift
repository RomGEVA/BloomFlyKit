import SwiftUI

struct AchievementsView: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var achievementSystem = AchievementSystem.shared
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(gradient: Gradient(colors: themeManager.currentTheme.gradientColors), startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button("Back") {
                        // Navigation back logic
                    }
                    .foregroundColor(.white)
                    .font(.title2)
                    
                    Spacer()
                    
                    Text("Achievements")
                        .font(.title)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button("Reset") {
                        achievementSystem.resetProgress()
                    }
                    .foregroundColor(.white)
                    .font(.title2)
                }
                .padding()
                
                // Stats summary
                VStack(spacing: 15) {
                    HStack {
                        AchievementStatCard(title: "Total Score", value: "\(achievementSystem.totalScore)", icon: "target")
                        AchievementStatCard(title: "Games Played", value: "\(achievementSystem.gamesPlayed)", icon: "gamecontroller")
                    }
                    
                    HStack {
                        AchievementStatCard(title: "Perfect Games", value: "\(achievementSystem.perfectGames)", icon: "star.fill")
                        AchievementStatCard(title: "Unlocked", value: "\(achievementSystem.achievements.filter { $0.isUnlocked }.count)/\(achievementSystem.achievements.count)", icon: "trophy.fill")
                    }
                }
                .padding(.horizontal)
                
                // Achievements list
                ScrollView {
                    LazyVStack(spacing: 15) {
                        ForEach(achievementSystem.achievements) { achievement in
                            AchievementCard(achievement: achievement)
                        }
                    }
                    .padding()
                }
            }
        }
    }
}

struct AchievementStatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(15)
    }
}

struct AchievementCard: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    let achievement: AchievementSystem.Achievement
    
    var body: some View {
        HStack(spacing: 15) {
            // Icon
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? themeManager.currentTheme.accentColor : Color.gray.opacity(0.5))
                    .frame(width: 50, height: 50)
                
                Image(systemName: achievement.iconName)
                    .font(.title2)
                    .foregroundColor(achievement.isUnlocked ? .white : .gray)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(achievement.title)
                        .font(.headline)
                        .foregroundColor(achievement.isUnlocked ? .white : .white.opacity(0.7))
                    
                    Spacer()
                    
                    if achievement.isUnlocked {
                        Text("+\(achievement.reward)")
                            .font(.caption)
                            .foregroundColor(themeManager.currentTheme.accentColor)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(8)
                    }
                }
                
                Text(achievement.description)
                    .font(.caption)
                    .foregroundColor(achievement.isUnlocked ? .white.opacity(0.8) : .white.opacity(0.5))
                
                if !achievement.isUnlocked {
                    HStack {
                        Text("Requirement: \(achievement.requirement)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                        
                        Spacer()
                        
                        Text("Reward: \(achievement.reward)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(achievement.isUnlocked ? Color.white.opacity(0.15) : Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(
                    achievement.isUnlocked ? themeManager.currentTheme.accentColor : Color.clear,
                    lineWidth: 2
                )
        )
        .opacity(achievement.isUnlocked ? 1.0 : 0.7)
    }
}

#Preview {
    AchievementsView()
}
