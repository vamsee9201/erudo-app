import SwiftUI

struct CardView: View {
    @Environment(UserSession.self) private var session
    let card: Card
    let onFeedback: () -> Void
    @State private var flyingHearts: [FlyingHeart] = []

    private var state: CardState {
        session.cardStateStore.state(for: card.id)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                Color.paper

                VStack(alignment: .leading, spacing: 0) {
                    Spacer().frame(height: max(geo.size.height * 0.05, 24))

                    HStack(alignment: .center, spacing: 8) {
                        Text(card.archetypeKind.label)
                            .archetypeTagStyle()
                        Spacer()
                        feedbackButton
                    }
                    .padding(.bottom, 14)

                    Text(card.headline)
                        .font(.erudoHeadline())
                        .foregroundStyle(Color.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .lineSpacing(2)
                        .padding(.bottom, 18)

                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(card.bodyParagraphs.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.erudoBody())
                                .foregroundStyle(Color.ink)
                                .lineSpacing(5)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 80)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .clipped()

                ForEach(flyingHearts) { heart in
                    FlyingHeartView(position: heart.position)
                }
            }
            .contentShape(Rectangle())
            .simultaneousGesture(
                SpatialTapGesture(count: 2)
                    .onEnded { value in
                        handleDoubleTap(at: value.location)
                    }
            )
        }
    }

    private var feedbackButton: some View {
        Button {
            Haptics.soft()
            onFeedback()
        } label: {
            Image(systemName: "exclamationmark.bubble")
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Color.inkMuted)
                .frame(width: 34, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func handleDoubleTap(at location: CGPoint) {
        guard !state.isLiked else { return }
        Haptics.success()

        let heart = FlyingHeart(position: location)
        flyingHearts.append(heart)
        Task {
            await session.xpService.toggleLike(cardId: card.id)
            try? await Task.sleep(for: .seconds(1.0))
            await MainActor.run {
                flyingHearts.removeAll { $0.id == heart.id }
            }
        }
    }
}
