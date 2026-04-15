import SwiftUI

extension View {
    func petCardStyle(cornerRadius: CGFloat = 14) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.white, Color.white.opacity(0.96)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.65), lineWidth: 1)
            )
            .shadow(color: Color.petHistory.opacity(0.08), radius: 10, x: 0, y: 6)
            .shadow(color: Color.petActive.opacity(0.08), radius: 2, x: 0, y: 1)
    }

    func petScreenBackground() -> some View {
        self.background(
            LinearGradient(
                colors: [Color.petBackground, Color.white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}
