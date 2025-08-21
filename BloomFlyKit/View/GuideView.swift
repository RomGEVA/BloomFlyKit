import SwiftUI

struct GuideView: View {
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(gradient: Gradient(colors: [
                Color(#colorLiteral(red: 0.4666666687, green: 0.7647058964, blue: 0.2666666806, alpha: 1)).opacity(0.6),
                Color(#colorLiteral(red: 0.9764705896, green: 0.850980401, blue: 0.5490196347, alpha: 1)).opacity(0.6)
            ]), startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
            
            // Content
            ScrollView {
                VStack(spacing: 25) {
                    Text("How to Play")
                        .font(.custom("Arial Rounded MT Bold", size: 40))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                        .padding(.top, 50)
                    
                    VStack(spacing: 30) {
                        GuideCard(
                            title: "Match Three",
                            description: "Swap adjacent flowers to create matches of 3 or more of the same color.",
                            systemImage: "square.grid.3x3.fill"
                        )
                        
                        GuideCard(
                            title: "Score Points",
                            description: "Each match earns you points. The more flowers you match at once, the more points you get!",
                            systemImage: "star.fill"
                        )
                        
                        GuideCard(
                            title: "Special Combinations",
                            description: "Create matches of 4 or more flowers for special effects and bonus points!",
                            systemImage: "sparkles"
                        )
                        
                        GuideCard(
                            title: "Have Fun!",
                            description: "Keep matching flowers and try to achieve the highest score possible!",
                            systemImage: "heart.fill"
                        )
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 50)
                }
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

struct GuideCard: View {
    let title: String
    let description: String
    let systemImage: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: systemImage)
                    .font(.title)
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.custom("Arial Rounded MT Bold", size: 24))
                    .foregroundColor(.white)
            }
            
            Text(description)
                .font(.custom("Arial Rounded MT Bold", size: 16))
                .foregroundColor(.white.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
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

struct GuideView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            GuideView()
        }
    }
} 
