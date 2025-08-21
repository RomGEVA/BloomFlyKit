import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings = GameSettings.shared
    @ObservedObject var themeManager = ThemeManager.shared
    @ObservedObject var achievementSystem = AchievementSystem.shared
    @Environment(\.presentationMode) var presentationMode
    @State private var showingDeleteConfirmation = false
    @State private var showingPrivacyPolicy = false
    @State private var showingThemeSelector = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Game Settings")) {
                    Picker("Difficulty", selection: $settings.difficultyLevel) {
                        Text("Easy").tag(GameSettings.DifficultyLevel.easy)
                        Text("Medium").tag(GameSettings.DifficultyLevel.medium)
                        Text("Hard").tag(GameSettings.DifficultyLevel.hard)
                    }
                    
                    Button {
                        showingThemeSelector = true
                    } label: {
                        HStack {
                            Text("Theme")
                            Spacer()
                            HStack(spacing: 8) {
                                Image(systemName: themeManager.currentTheme.iconName)
                                    .foregroundColor(themeManager.currentTheme.primaryColor)
                                Text(themeManager.currentTheme.displayName)
                                    .foregroundColor(.gray)
                            }
                        }
                        .foregroundColor(.black)
                    }
                }
                
                Section(header: Text("Haptics")) {
                    Toggle("Vibration", isOn: $settings.vibrationEnabled)
                }
                
                Section(header: Text("Privacy & Data")) {
                    Button {
                        openDeepLink(link: "https://telegra.ph/Privacy-Policy-for-Bloomfy-08-21")
                    } label: {
                        HStack {
                            Text("Privacy Policy")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundColor(.black)
                    }
                    
                    Button {
                        showingDeleteConfirmation = true
                    } label: {
                        HStack {
                            Text("Delete All Data")
                                .foregroundColor(.red)
                            Spacer()
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                    }
                    
                    Button {
                        achievementSystem.resetProgress()
                    } label: {
                        HStack {
                            Text("Reset Achievements")
                                .foregroundColor(.orange)
                            Spacer()
                            Image(systemName: "trophy")
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarItems(leading: Button("Close") {
                presentationMode.wrappedValue.dismiss()
            })
            .alert("Delete All Data?", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    settings.resetAllData()
                }
            } message: {
                Text("This will permanently delete all your game progress, high scores, and settings. This action cannot be undone.")
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showingThemeSelector) {
                ThemeSelectorView()
            }
        }
    }
    
    func openDeepLink(link: String) {
        guard let url = URL(string: link) else {
            return
        }
        
        UIApplication.shared.open(url)
    }
}

struct PrivacyPolicyView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Group {
                        Text("Privacy Policy")
                            .font(.title)
                            .bold()
                        
                        Text("Last updated: \(Date().formatted(date: .long, time: .omitted))")
                            .foregroundColor(.gray)
                        
                        Text("Data Collection")
                            .font(.headline)
                        Text("Bloomify does not collect any personal information. All game data, including scores and settings, is stored locally on your device.")
                        
                        Text("Data Storage")
                            .font(.headline)
                        Text("We store the following data locally on your device:")
                            .padding(.bottom, 5)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .top, spacing: 8) {
                                Text("•")
                                Text("Game progress and high scores")
                            }
                            HStack(alignment: .top, spacing: 8) {
                                Text("•")
                                Text("Game settings (difficulty, sound preferences)")
                            }
                            HStack(alignment: .top, spacing: 8) {
                                Text("•")
                                Text("Level completion status")
                            }
                        }
                        .padding(.leading)
                        
                        Text("Data Deletion")
                            .font(.headline)
                        Text("You can delete all locally stored data at any time through the Settings menu. This action will permanently remove all game progress and settings.")
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationBarItems(leading: Button("Close") {
                presentationMode.wrappedValue.dismiss()
            })
            .navigationTitle("Privacy Policy")
        }
    }
}

#Preview {
    SettingsView()
} 
