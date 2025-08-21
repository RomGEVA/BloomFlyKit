import SwiftUI

struct ThemeSelectorView: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(gradient: Gradient(colors: themeManager.currentTheme.gradientColors), startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                    .font(.title2)
                    
                    Spacer()
                    
                    Text("Choose Theme")
                        .font(.title)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                    .font(.title2)
                }
                .padding()
                
                // Theme options
                VStack(spacing: 20) {
                    ForEach(ThemeManager.AppTheme.allCases, id: \.self) { theme in
                        ThemeOptionCard(
                            theme: theme,
                            isSelected: themeManager.currentTheme == theme
                        ) {
                            themeManager.setTheme(theme)
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Current theme info
                VStack(spacing: 15) {
                    Text("Current Theme: \(themeManager.currentTheme.displayName)")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Tap on a theme to apply it")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(15)
                .padding(.horizontal)
            }
        }
    }
}

struct ThemeOptionCard: View {
    let theme: ThemeManager.AppTheme
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 20) {
                // Theme icon
                ZStack {
                    Circle()
                        .fill(theme.primaryColor)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: theme.iconName)
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                // Theme info
                VStack(alignment: .leading, spacing: 5) {
                    Text(theme.displayName)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Tap to apply this theme")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                // Selection indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(isSelected ? Color.white.opacity(0.2) : Color.white.opacity(0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(
                        isSelected ? theme.accentColor : Color.clear,
                        lineWidth: 2
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ThemeSelectorView()
}
