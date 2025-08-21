import SwiftUI

struct StatisticsView: View {
    @State private var stats = GameStatsManager.shared.load()
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(gradient: Gradient(colors: [
                Color(#colorLiteral(red: 0.9372549057, green: 0.3490196168, blue: 0.1921568662, alpha: 1)).opacity(0.6),
                Color(#colorLiteral(red: 0.9529411793, green: 0.6862745285, blue: 0.1333333403, alpha: 1)).opacity(0.6)
            ]), startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
            
            // Content
            VStack(spacing: 30) {
                Text("Statistics")
                    .font(.custom("Arial Rounded MT Bold", size: 40))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                    .padding(.top, 50)
                
                Spacer()
                
                VStack(spacing: 25) {
                    StatCard(title: "Total Score", value: "\(stats.totalScore)")
                    StatCard(title: "Total Taps", value: "\(stats.totalTaps)")
                }
                .padding(.horizontal)
                
                Spacer()
            }
            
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

struct StatCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.custom("Arial Rounded MT Bold", size: 20))
                .foregroundColor(.white.opacity(0.8))
            
            Text(value)
                .font(.custom("Arial Rounded MT Bold", size: 40))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white, lineWidth: 2)
                )
        )
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 5)
    }
}

struct StatisticsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            StatisticsView()
        }
    }
} 
