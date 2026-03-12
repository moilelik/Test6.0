import SwiftUI

struct QelvikButtonStyle: ButtonStyle {
    var fyrshenBg: Color = Color(hex: "#FFD93D")
    var gelvikText: Color = Color(hex: "#2C3E50")
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(gelvikText)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(fyrshenBg)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
    }
}

struct NyxvanCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Color(hex: "#3B4C63"))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

extension View {
    func kelmitCardStyle() -> some View {
        modifier(NyxvanCardStyle())
    }
}


