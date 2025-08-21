import SwiftUI

struct MiniGameView: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var achievementSystem = AchievementSystem.shared
    @State private var gameState: GameState = .ready
    @State private var score: Int = 0
    @State private var timeRemaining: Int = 30
    @State private var targetPosition = CGPoint.zero
    @State private var targetColor: Color = .blue
    @State private var isGameActive = false
    @State private var showingGameOver = false
    @State private var consecutiveHits = 0
    @State private var showHitEffect = false
    @State private var hitEffectPosition = CGPoint.zero
    @State private var gameAreaSize = CGSize(width: 300, height: 400) // Размер по умолчанию
    
    enum GameState {
        case ready, playing, paused, gameOver
    }
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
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
                    
                    Text("Mini Game")
                        .font(.title)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button("Pause") {
                        if gameState == .playing {
                            gameState = .paused
                        } else if gameState == .paused {
                            gameState = .playing
                        }
                    }
                    .foregroundColor(.white)
                    .font(.title2)
                }
                .padding()
                
                                    // Game stats
                    HStack {
                        VStack {
                            Text("Score")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                            Text("\(score)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack {
                            Text("Time")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                            Text("\(timeRemaining)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack {
                            Text("Streak")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                            Text("\(consecutiveHits)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack {
                            Text("Target")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                            Circle()
                                .fill(targetColor)
                                .frame(width: 20, height: 20)
                                .shadow(color: targetColor.opacity(0.5), radius: 5, x: 0, y: 0)
                        }
                        
                        // Debug info (можно убрать в финальной версии)
                        VStack {
                            Text("Pos")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                            Text("(\(Int(targetPosition.x)), \(Int(targetPosition.y)))")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    .padding()
                
                Spacer()
                
                // Game area
                if gameState == .ready {
                    VStack(spacing: 20) {
                        Text("Tap the targets to score points!")
                            .font(.title2)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        VStack(spacing: 10) {
                            Text("Color Bonuses:")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            HStack(spacing: 15) {
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(.gray)
                                        .frame(width: 15, height: 15)
                                    Text("Gray: +5")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(.orange)
                                        .frame(width: 15, height: 15)
                                    Text("Gold: +8")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(.red)
                                        .frame(width: 15, height: 15)
                                    Text("Red: +10")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(15)
                        
                        Button("Start Game") {
                            startGame()
                        }
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding()
                        .background(themeManager.currentTheme.primaryColor)
                        .cornerRadius(15)
                    }
                } else if gameState == .playing {
                    GeometryReader { geometry in
                        ZStack {
                            // Target
                            Circle()
                                .fill(targetColor)
                                .frame(width: 60, height: 60)
                                .position(targetPosition)
                                .clipped() // Обрезаем цель по границам
                                .onTapGesture {
                                    hitEffectPosition = targetPosition
                                    showHitEffect = true
                                    hitTarget()
                                }
                                .animation(.easeInOut(duration: 0.3), value: targetPosition)
                                .shadow(color: targetColor.opacity(0.5), radius: 10, x: 0, y: 0)
                            
                            // Hit effect
                            if showHitEffect {
                                Circle()
                                    .fill(targetColor)
                                    .frame(width: 80, height: 80)
                                    .position(hitEffectPosition)
                                    .scaleEffect(showHitEffect ? 1.5 : 0.5)
                                    .opacity(showHitEffect ? 0 : 1)
                                    .animation(.easeOut(duration: 0.3), value: showHitEffect)
                                    .onAppear {
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                            showHitEffect = false
                                        }
                                    }
                            }
                        }
                        .onAppear {
                            // Устанавливаем начальную позицию в центре
                            targetPosition = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
                            gameAreaSize = geometry.size
                            
                            // Затем перемещаем в случайную позицию
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                moveTarget(in: geometry.size)
                            }
                            
                            if targetColor == .blue {
                                generateNewTargetColor()
                            }
                        }
                    }
                } else if gameState == .paused {
                    VStack {
                        Text("Game Paused")
                            .font(.title)
                            .foregroundColor(.white)
                        
                        Button("Resume") {
                            gameState = .playing
                        }
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding()
                        .background(themeManager.currentTheme.primaryColor)
                        .cornerRadius(15)
                    }
                }
                
                Spacer()
            }
        }
        .onReceive(timer) { _ in
            if gameState == .playing && isGameActive {
                if timeRemaining > 0 {
                    timeRemaining -= 1
                    
                    // Каждые 5 секунд проверяем позицию цели
                    if timeRemaining % 5 == 0 {
                        fixTargetPositionIfNeeded()
                    }
                } else {
                    endGame()
                }
            }
        }
        .sheet(isPresented: $showingGameOver) {
            MiniGameGameOverView(score: score, consecutiveHits: consecutiveHits)
        }
    }
    
    private func startGame() {
        gameState = .playing
        isGameActive = true
        score = 0
        timeRemaining = 30
        consecutiveHits = 0
        achievementSystem.addGamePlayed()
        generateNewTargetColor()
    }
    
    private func generateNewTargetColor() {
        let colors: [Color] = [
            // Серые оттенки
            .gray,
            Color(red: 0.5, green: 0.5, blue: 0.5),
            Color(red: 0.7, green: 0.7, blue: 0.7),
            Color(red: 0.3, green: 0.3, blue: 0.3),
            
            // Золотые оттенки
            .orange,
            .yellow,
            Color(red: 1.0, green: 0.8, blue: 0.0), // Золотой
            Color(red: 1.0, green: 0.6, blue: 0.0), // Темно-золотой
            Color(red: 0.8, green: 0.6, blue: 0.2), // Бронзовый
            
            // Красные оттенки
            .red,
            .pink,
            Color(red: 0.8, green: 0.2, blue: 0.2), // Темно-красный
            Color(red: 1.0, green: 0.4, blue: 0.4), // Светло-красный
            Color(red: 0.6, green: 0.1, blue: 0.1), // Бордовый
            
            // Дополнительные яркие цвета
            .purple,
            .blue,
            .cyan,
            .green,
            .mint,
            .indigo
        ]
        targetColor = colors.randomElement() ?? .blue
    }
    
    private func hitTarget() {
        var baseScore = 10 + (consecutiveHits * 2)
        
        // Бонусы за определенные цвета
        if targetColor == .gray || targetColor == Color(red: 0.5, green: 0.5, blue: 0.5) {
            baseScore += 5 // Бонус за серые цвета
        } else if targetColor == .orange || targetColor == .yellow || 
                  targetColor == Color(red: 1.0, green: 0.8, blue: 0.0) {
            baseScore += 8 // Бонус за золотые цвета
        } else if targetColor == .red || targetColor == .pink ||
                  targetColor == Color(red: 0.8, green: 0.2, blue: 0.2) {
            baseScore += 10 // Бонус за красные цвета
        }
        
        score += baseScore
        consecutiveHits += 1
        
        // Add bonus time for consecutive hits
        if consecutiveHits % 5 == 0 {
            timeRemaining += 3
        }
        
        // Generate new color and move target to new position
        generateNewTargetColor()
        // Используем сохраненный размер игровой области
        moveTarget(in: gameAreaSize)
        // Проверяем и исправляем позицию если нужно
        fixTargetPositionIfNeeded()
    }
    
    private func moveTarget(in size: CGSize) {
        // Обновляем размер игровой области
        gameAreaSize = size
        
        let padding: CGFloat = 100 // Увеличиваем отступ еще больше
        let minX = padding
        let maxX = size.width - padding
        let minY = padding
        let maxY = size.height - padding
        
        // Проверяем, что размеры экрана достаточны
        guard maxX > minX && maxY > minY else {
            // Если экран слишком маленький, используем центр
            targetPosition = CGPoint(x: size.width / 2, y: size.height / 2)
            return
        }
        
        // Генерируем случайную позицию в безопасных границах
        let x = CGFloat.random(in: minX...maxX)
        let y = CGFloat.random(in: minY...maxY)
        
        // Дополнительная проверка границ
        let finalX = max(minX, min(maxX, x))
        let finalY = max(minY, min(maxY, y))
        
        targetPosition = CGPoint(x: finalX, y: finalY)
        
        print("Target moved to: (\(finalX), \(finalY)) in area: \(size.width) x \(size.height)")
    }
    
    private func fixTargetPositionIfNeeded() {
        let padding: CGFloat = 100
        let minX = padding
        let maxX = gameAreaSize.width - padding
        let minY = padding
        let maxY = gameAreaSize.height - padding
        
        var needsFix = false
        var newX = targetPosition.x
        var newY = targetPosition.y
        
        // Проверяем X координату
        if targetPosition.x < minX {
            newX = minX
            needsFix = true
        } else if targetPosition.x > maxX {
            newX = maxX
            needsFix = true
        }
        
        // Проверяем Y координату
        if targetPosition.y < minY {
            newY = minY
            needsFix = true
        } else if targetPosition.y > maxY {
            newY = maxY
            needsFix = true
        }
        
        if needsFix {
            print("Fixing target position from (\(targetPosition.x), \(targetPosition.y)) to (\(newX), \(newY))")
            targetPosition = CGPoint(x: newX, y: newY)
        }
    }
    
    private func endGame() {
        gameState = .gameOver
        isGameActive = false
        
        // Check for perfect game
        if score >= 300 {
            achievementSystem.addPerfectGame()
        }
        
        achievementSystem.addScore(score)
        showingGameOver = true
    }
}

struct MiniGameGameOverView: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    let score: Int
    let consecutiveHits: Int
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: themeManager.currentTheme.gradientColors), startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Game Over!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                VStack(spacing: 15) {
                    HStack {
                        Text("Final Score:")
                            .foregroundColor(.white.opacity(0.8))
                        Spacer()
                        Text("\(score)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    
                    HStack {
                        Text("Best Streak:")
                            .foregroundColor(.white.opacity(0.8))
                        Spacer()
                        Text("\(consecutiveHits)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(15)
                
                Button("Play Again") {
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.title2)
                .foregroundColor(.white)
                .padding()
                .background(themeManager.currentTheme.primaryColor)
                .cornerRadius(15)
                
                Button("Back to Menu") {
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.title2)
                .foregroundColor(.white)
                .padding()
                .background(Color.white.opacity(0.2))
                .cornerRadius(15)
            }
            .padding()
        }
    }
}

#Preview {
    MiniGameView()
}
