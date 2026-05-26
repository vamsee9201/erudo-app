import SwiftUI

struct FlyingHeart: Identifiable, Equatable {
    let id = UUID()
    let position: CGPoint
}

struct FlyingHeartView: View {
    let position: CGPoint
    @State private var scale: CGFloat = 0.4
    @State private var opacity: Double = 1.0
    @State private var offsetY: CGFloat = 0

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 92, weight: .bold))
            .foregroundStyle(Color.brandRed)
            .shadow(color: Color.ink.opacity(0.18), radius: 8, x: 0, y: 4)
            .scaleEffect(scale)
            .opacity(opacity)
            .offset(y: offsetY)
            .position(position)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.spring(duration: 0.28, bounce: 0.45)) {
                    scale = 1.0
                }
                withAnimation(.easeOut(duration: 0.6).delay(0.30)) {
                    opacity = 0
                    offsetY = -60
                }
            }
    }
}
