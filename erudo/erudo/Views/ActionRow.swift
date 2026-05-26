import SwiftUI

struct ActionRow: View {
    @Environment(UserSession.self) private var session
    let card: Card
    let onDeeper: () -> Void
    let onShare: () -> Void
    let onLikeToggle: () -> Void

    private var state: CardState {
        session.cardStateStore.state(for: card.id)
    }

    var body: some View {
        HStack(spacing: 0) {
            actionButton(
                systemName: state.isSaved ? "bookmark.fill" : "bookmark",
                tint: state.isSaved ? Color.brandRed : Color.inkMuted
            ) {
                Haptics.success()
                Task { await session.xpService.toggleSave(cardId: card.id) }
            }

            Spacer()

            actionButton(
                systemName: "book",
                tint: card.hasDeepDive ? Color.inkMuted : Color.inkFaint
            ) {
                guard card.hasDeepDive else { return }
                Haptics.soft()
                onDeeper()
            }
            .allowsHitTesting(card.hasDeepDive)

            Spacer()

            actionButton(
                systemName: state.isLiked ? "heart.fill" : "heart",
                tint: state.isLiked ? Color.brandRed : Color.inkMuted
            ) {
                onLikeToggle()
            }

            Spacer()

            actionButton(systemName: "square.and.arrow.up", tint: Color.inkMuted) {
                onShare()
            }
        }
        .padding(.horizontal, 8)
    }

    @ViewBuilder
    private func actionButton(
        systemName: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(tint)
                .frame(width: 44, height: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
