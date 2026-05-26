import SwiftUI

struct RootView: View {
    @State private var selectedTab: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            TopIndicator(selectedTab: $selectedTab, sections: ["FEED", "PROFILE"])

            TabView(selection: $selectedTab) {
                FeedScreen().tag(0)
                ProfileView().tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .background(Color.paper.ignoresSafeArea())
    }
}

struct TopIndicator: View {
    @Binding var selectedTab: Int
    let sections: [String]

    var body: some View {
        HStack(spacing: 28) {
            ForEach(Array(sections.enumerated()), id: \.offset) { idx, label in
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        selectedTab = idx
                    }
                } label: {
                    VStack(spacing: 5) {
                        Text(label)
                            .font(.system(.caption2, design: .default, weight: .semibold))
                            .tracking(2.4)
                            .textCase(.uppercase)
                            .foregroundStyle(selectedTab == idx ? Color.ink : Color.inkMuted)
                        Rectangle()
                            .fill(selectedTab == idx ? Color.brandRed : Color.clear)
                            .frame(width: 22, height: 1.5)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
        .padding(.bottom, 6)
        .background(Color.paper)
    }
}

struct FeedScreen: View {
    @Environment(CardsStore.self) private var cardsStore
    @Environment(UserSession.self) private var session

    @State private var currentCardID: String?
    @State private var deepDiveCard: Card?
    @State private var feedbackCard: Card?

    private var currentCard: Card? {
        cardsStore.cards.first { $0.id == currentCardID }
    }

    var body: some View {
        ZStack {
            FeedView(currentCardID: $currentCardID, onFeedback: { feedbackCard = $0 })

            if let card = currentCard {
                pinnedActionBar(for: card)
            }
        }
        .background(Color.paper.ignoresSafeArea())
        .sheet(item: $deepDiveCard) { card in
            DeepDiveView(card: card)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $feedbackCard) { card in
            FeedbackSheet(card: card)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private func pinnedActionBar(for card: Card) -> some View {
        VStack(spacing: 0) {
            Spacer()
            LinearGradient(
                colors: [Color.paper.opacity(0), Color.paper],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 28)
            .allowsHitTesting(false)

            ActionRow(
                card: card,
                onDeeper: {
                    Task { await session.xpService.recordDeepDiveOpen(cardId: card.id) }
                    deepDiveCard = card
                },
                onShare: {},
                onLikeToggle: {
                    Task { await session.xpService.toggleLike(cardId: card.id) }
                }
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            .background(Color.paper)
        }
    }

}
