import SwiftUI

struct HomeView: View {
    @ObservedObject private var settings = GameSettings.shared
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var achievementSystem = AchievementSystem.shared
    @State private var showingSettings = false
    @State private var showingThemeSelector = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient using current theme
                LinearGradient(gradient: Gradient(colors: themeManager.currentTheme.gradientColors), startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                // Content
                VStack(spacing: 30) {
                    // Header with theme selector
                    HStack {
                        Spacer()
                        
                        Button(action: { showingThemeSelector = true }) {
                            Image(systemName: themeManager.currentTheme.iconName)
                                .font(.title2)
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal)
                    
                    // Title
                    Text("Bloomify")
                        .font(.custom("Arial Rounded MT Bold", size: 50))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                    
                    // Stats preview
                    HStack(spacing: 20) {
                        StatPreviewCard(title: "Score", value: "\(achievementSystem.totalScore)", icon: "target")
                        StatPreviewCard(title: "Games", value: "\(achievementSystem.gamesPlayed)", icon: "gamecontroller")
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // Buttons
                    VStack(spacing: 25) {
                        NavigationLink(destination: MiniGameView()) {
                            ButtonView(text: "Mini Game", color: themeManager.currentTheme.primaryColor)
                        }
                        
                        NavigationLink(destination: LevelsView()) {
                            ButtonView(text: "Play", color: themeManager.currentTheme.secondaryColor)
                        }
                        
                        NavigationLink(destination: AchievementsView()) {
                            ButtonView(text: "Achievements", color: themeManager.currentTheme.accentColor)
                        }
                        
                        NavigationLink(destination: StatisticsView()) {
                            ButtonView(text: "Statistics", color: Color(#colorLiteral(red: 0.9372549057, green: 0.3490196168, blue: 0.1921568662, alpha: 1)))
                        }
                        
                        NavigationLink(destination: GuideView()) {
                            ButtonView(text: "Guide", color: Color(#colorLiteral(red: 0.9529411793, green: 0.6862745285, blue: 0.1333333403, alpha: 1)))
                        }
                        
                        Button(action: { showingSettings = true }) {
                            ButtonView(text: "Settings", color: Color(#colorLiteral(red: 0.5568627715, green: 0.3882352941, blue: 0.9764705896, alpha: 1)))
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingThemeSelector) {
                ThemeSelectorView()
            }
        }
    }
}

struct StatPreviewCard: View {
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
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(15)
    }
}

struct ButtonView: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.custom("Arial Rounded MT Bold", size: 24))
            .foregroundColor(.white)
            .frame(width: 250, height: 60)
            .background(
                ZStack {
                    color
                    
                    RoundedRectangle(cornerRadius: 30)
                        .stroke(Color.white, lineWidth: 2)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 30))
            .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
            .scaleEffect(1.0)
            .animation(.spring(), value: true)
    }
}

// Preview
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
} 