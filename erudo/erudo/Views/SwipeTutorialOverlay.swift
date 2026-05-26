import SwiftUI

struct SwipeTutorialOverlay: View {
    @State private var animating = false
    @State private var visible = true

    var onDismiss: () -> Void

    var body: some View {
        if visible {
            ZStack {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    Image(systemName: "hand.point.up.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.white)
                        .offset(y: animating ? -30 : 30)
                        .animation(
                            .easeInOut(duration: 0.8).repeatCount(3, autoreverses: false),
                            value: animating
                        )

                    Text("Swipe up for next card")
                        .font(.system(.body, design: .serif, weight: .medium))
                        .foregroundStyle(.white)
                }
            }
            .transition(.opacity)
            .onAppear {
                animating = true
            }
            .task {
                try? await Task.sleep(for: .seconds(3))
                withAnimation(.easeOut(duration: 0.4)) {
                    visible = false
                }
                try? await Task.sleep(for: .seconds(0.4))
                onDismiss()
            }
        }
    }
}
