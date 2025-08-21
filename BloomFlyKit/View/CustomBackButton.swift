import SwiftUI

struct CustomBackButton: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        Button(action: {
            presentationMode.wrappedValue.dismiss()
        }) {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                Text("Back")
                    .font(.custom("Arial Rounded MT Bold", size: 18))
            }
            .foregroundColor(.white)
            .padding(12)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .overlay(
                        Capsule()
                            .stroke(Color.white, lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
        }
        .padding(.leading, 16)
        .padding(.top, 8)
    }
} 