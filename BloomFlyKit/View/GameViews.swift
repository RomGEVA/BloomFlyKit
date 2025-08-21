import SwiftUI
import SpriteKit

struct GameViews: View {
    let level: GameLevel
    @ObservedObject var levelManager: LevelManager
    @StateObject private var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    @State private var isGameActive = false
    
    init(level: GameLevel, levelManager: LevelManager) {
        self.level = level
        self.levelManager = levelManager
        _gameState = StateObject(wrappedValue: GameState(levelManager: levelManager))
    }
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [
                Color(#colorLiteral(red: 0.4745098054, green: 0.8392156959, blue: 0.9764705896, alpha: 1)),
                Color(#colorLiteral(red: 0.5568627715, green: 0.3882352941, blue: 0.9764705896, alpha: 1))
            ]), startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
            
            if isGameActive {
                SpriteView(scene: gameState.scene)
                    .frame(width: 350, height: 350)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    .ignoresSafeArea()
            }
            
            VStack {
                HStack {
                    CustomBackButton()
                    Spacer()
                    HStack(spacing: 20) {
                        HStack {
                            Image(systemName: "star.fill")
                            Text("\(gameState.currentScore)/\(level.targetScore)")
                        }
                        .font(.custom("Arial Rounded MT Bold", size: 18))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.2))
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white, lineWidth: 1)
                                )
                        )
                        
                        HStack {
                            Image(systemName: "clock.fill")
                            Text("\(gameState.timeRemaining)s")
                        }
                        .font(.custom("Arial Rounded MT Bold", size: 18))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.2))
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white, lineWidth: 1)
                                )
                        )
                    }
                    .padding(.trailing, 16)
                }
                .padding(.top, 8)
                Spacer()
            }
            
            if gameState.isGameOver {
                GameOverView(
                    score: gameState.currentScore,
                    targetScore: level.targetScore,
                    isLevelComplete: gameState.currentScore >= level.targetScore,
                    onDismiss: {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
        }
        .navigationBarTitle("", displayMode: .inline)
        .navigationBarBackButtonHidden()
        .onAppear {
            print("GameViews onAppear")
            isGameActive = true
            gameState.startGame(level: level)
        }
        .onDisappear {
            print("GameViews onDisappear")
            if isGameActive {
                gameState.endGame(success: false)
                isGameActive = false
            }
        }
    }
}

class GameState: ObservableObject {
    @Published var currentScore = 0
    @Published var timeRemaining = 0
    @Published var isGameOver = false
    
    let scene: GameScene
    private var timer: Timer?
    private var currentLevel: GameLevel?
    private var levelManager: LevelManager
    
    init(levelManager: LevelManager) {
        self.levelManager = levelManager
        scene = GameScene()
        scene.gameState = self
    }
    
    func startGame(level: GameLevel) {
        print("START GAME: timeRemaining = \(level.timeLimit), currentScore = 0")
        currentLevel = level
        isGameOver = false
        currentScore = 0
        timeRemaining = level.timeLimit
        scene.setupLevel(level)
        
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
                if self.timeRemaining <= 0 {
                    self.endGame(success: false)
                }
            }
        }
    }
    
    func endGame(success: Bool) {
        guard !isGameOver else { return }
        print("END GAME: success = \(success), currentScore = \(currentScore), timeRemaining = \(timeRemaining)")
        isGameOver = true
        timer?.invalidate()
        timer = nil
        
        if success, let level = currentLevel {
            levelManager.setHighScore(for: level.id, score: currentScore)
            if let nextLevel = levelManager.getNextLevel(after: level.id) {
                levelManager.unlockLevel(nextLevel.id)
            }
        }
    }
    
    func addScore(_ points: Int) {
        currentScore += points
        if let level = currentLevel, currentScore >= level.targetScore {
            endGame(success: true)
        }
    }
}

struct GameOverView: View {
    let score: Int
    let targetScore: Int
    let isLevelComplete: Bool
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text(isLevelComplete ? "Level Complete!" : "Time's Up!")
                    .font(.custom("Arial Rounded MT Bold", size: 32))
                    .foregroundColor(.white)
                
                Text("Score: \(score)")
                    .font(.custom("Arial Rounded MT Bold", size: 24))
                    .foregroundColor(.white)
                
                if isLevelComplete {
                    Text("New Level Unlocked!")
                        .font(.custom("Arial Rounded MT Bold", size: 20))
                        .foregroundColor(.yellow)
                        .padding(.top, 10)
                }
                
                Button(action: onDismiss) {
                    Text(isLevelComplete ? "Next Level" : "Try Again")
                        .font(.custom("Arial Rounded MT Bold", size: 20))
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.2))
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white, lineWidth: 1)
                                )
                        )
                }
                .padding(.top, 20)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(#colorLiteral(red: 0.5568627715, green: 0.3882352941, blue: 0.9764705896, alpha: 1)))
                    .opacity(0.95)
            )
            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
        }
    }
}

