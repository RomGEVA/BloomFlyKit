import SwiftUI

/*
 Цветовые схемы приложения Bloomify
 
 Этот файл содержит информацию о цветовых схемах, используемых в приложении.
 Все цвета определены в Assets.xcassets и доступны через ThemeManager.
 
 Цветовые схемы:
 
 1. BLUE THEME (bluApp)
    - Основной цвет: bluApp (синий)
    - Дополнительный: синий с прозрачностью 0.3
    - Акцентный: cyan
    - Градиент: bluApp → синий с прозрачностью 0.7
    - Иконка: drop.fill (капля)
    - Настроение: спокойствие, концентрация, медитация
 
 2. GOLD THEME (goldApp)
    - Основной цвет: goldApp (золотой)
    - Дополнительный: оранжевый с прозрачностью 0.3
    - Акцентный: yellow
    - Градиент: goldApp → оранжевый с прозрачностью 0.7
    - Иконка: star.fill (звезда)
    - Настроение: энергия, позитив, успех
 
 3. RED THEME (redApp)
    - Основной цвет: redApp (красный)
    - Дополнительный: розовый с прозрачностью 0.3
    - Акцентный: red
    - Градиент: redApp → розовый с прозрачностью 0.7
    - Иконка: flame.fill (пламя)
    - Настроение: динамика, страсть, активность
 
 Использование в коде:
 
 @ObservedObject private var themeManager = ThemeManager.shared
 
 // Получение цветов текущей темы
 let primaryColor = themeManager.currentTheme.primaryColor
 let secondaryColor = themeManager.currentTheme.secondaryColor
 let accentColor = themeManager.currentTheme.accentColor
 let gradientColors = themeManager.currentTheme.gradientColors
 
 // Смена темы
 themeManager.setTheme(.blue)    // Синяя тема
 themeManager.setTheme(.gold)    // Золотая тема
 themeManager.setTheme(.red)     // Красная тема
 */

// MARK: - Color Extensions для удобства

extension Color {
    /// Основные цвета приложения
    static let bloomifyBlue = Color("bluApp")
    static let bloomifyGold = Color("goldApp")
    static let bloomifyRed = Color("redApp")
}

// MARK: - Theme Preview Helper

struct ThemePreviewHelper {
    /// Показывает все доступные темы для предварительного просмотра
    static func previewAllThemes() -> some View {
        HStack(spacing: 20) {
            ForEach(ThemeManager.AppTheme.allCases, id: \.self) { theme in
                VStack {
                    Circle()
                        .fill(theme.primaryColor)
                        .frame(width: 60, height: 60)
                        .overlay(
                            Image(systemName: theme.iconName)
                                .font(.title2)
                                .foregroundColor(.white)
                        )
                    
                    Text(theme.displayName)
                        .font(.caption)
                        .foregroundColor(.primary)
                }
            }
        }
        .padding()
    }
}

#Preview("Theme Colors") {
    VStack(spacing: 30) {
        Text("Bloomify Color Schemes")
            .font(.title)
            .fontWeight(.bold)
        
        ThemePreviewHelper.previewAllThemes()
        
        Text("Используйте ThemeManager для динамической смены тем")
            .font(.caption)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .padding()
    }
}
