import SwiftUI

struct LevelsView: View {
    @StateObject private var levelManager = LevelManager()
    @State private var selectedLevel: GameLevel? = nil
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(gradient: Gradient(colors: [
                Color(#colorLiteral(red: 0.4745098054, green: 0.8392156959, blue: 0.9764705896, alpha: 1)),
                Color(#colorLiteral(red: 0.5568627715, green: 0.3882352941, blue: 0.9764705896, alpha: 1))
            ]), startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
            
            // Content
            VStack {
                Text("Select Level")
                    .font(.custom("Arial Rounded MT Bold", size: 40))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                    .padding(.top, 50)
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(levelManager.levels) { level in
                            Button(action: {
                                selectedLevel = level
                            }) {
                                LevelCard(level: level)
                            }
                            .disabled(!level.isUnlocked)
                        }
                    }
                    .padding()
                }
            }
            
            NavigationLink(
                destination: Group {
                    if let level = selectedLevel {
                        GameViews(level: level, levelManager: levelManager)
                    }
                },
                isActive: Binding(
                    get: { selectedLevel != nil },
                    set: { if !$0 { selectedLevel = nil } }
                )
            ) {
                EmptyView()
            }
            .hidden()
            
            // Back Button
            VStack {
                HStack {
                    CustomBackButton()
                    Spacer()
                }
                Spacer()
            }
        }
        .navigationBarTitle("", displayMode: .inline)
        .navigationBarBackButtonHidden()
    }
}

struct LevelCard: View {
    let level: GameLevel
    
    var body: some View {
        VStack(spacing: 10) {
            Text("Level \(level.id)")
                .font(.custom("Arial Rounded MT Bold", size: 24))
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Image(systemName: "star.fill")
                    Text("\(level.targetScore)")
                }
                .font(.custom("Arial Rounded MT Bold", size: 16))
                
                HStack {
                    Image(systemName: "clock.fill")
                    Text("\(level.timeLimit)s")
                }
                .font(.custom("Arial Rounded MT Bold", size: 16))
                
                if level.highScore > 0 {
                    HStack {
                        Image(systemName: "trophy.fill")
                        Text("\(level.highScore)")
                    }
                    .font(.custom("Arial Rounded MT Bold", size: 16))
                }
            }
        }
        .foregroundColor(.white)
        .frame(width: 150, height: 150)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(level.isUnlocked ? Color.white.opacity(0.2) : Color.gray.opacity(0.3))
                
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white, lineWidth: 2)
            }
        )
        .overlay(
            Group {
                if !level.isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                }
            }
        )
        .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
    }
}

struct LevelsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            LevelsView()
        }
    }
} 
