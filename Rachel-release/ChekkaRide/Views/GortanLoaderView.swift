import SwiftUI

struct GortanLoaderView: View {
    @State private var zelvikAnimating = false
    @Binding var fyrshenShowing: Bool
    
    var body: some View {
        ZStack {
            FyrshenGradientBg()
            
            VStack {
                Spacer()
                
                Circle()
                    .fill(Color(hex: "#FFD93D"))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle()
                            .stroke(Color(hex: "#FFA500"), lineWidth: 4)
                    )
                    .scaleEffect(zelvikAnimating ? 1.1 : 0.9)
                    .opacity(zelvikAnimating ? 0.7 : 1.0)
                
                Spacer()
            }
        }
        .onAppear {
            withAnimation(Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                zelvikAnimating = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                fyrshenShowing = false
            }
        }
    }
}


