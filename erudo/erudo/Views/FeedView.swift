import SwiftUI

struct FeedView: View {
    @Environment(CardsStore.self) private var cardsStore
    @Environment(UserSession.self) private var session
    @Binding var currentCardID: String?
    let onFeedback: (Card) -> Void

    @AppStorage("hasSeenSwipeTutorial") private var hasSeenSwipeTutorial = false
    @State private var showTutorial = false

    var body: some View {
        Group {
            if cardsStore.cards.isEmpty {
                ContentUnavailableView(
                    "Loading…",
                    systemImage: "book.closed",
                    description: Text("Pulling cards from Firestore.")
                )
                .background(Color.paper)
            } else {
                ZStack {
                    ScrollView(.vertical) {
                        LazyVStack(spacing: 0) {
                            ForEach(cardsStore.cards) { card in
                                CardView(card: card, onFeedback: { onFeedback(card) })
                                    .containerRelativeFrame(.vertical)
                                    .id(card.id)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.paging)
                    .scrollPosition(id: $currentCardID)
                    .scrollIndicators(.hidden)
                    .background(Color.paper)
                    .onAppear {
                        if currentCardID == nil {
                            currentCardID = cardsStore.cards.first?.id
                        }
                        markSeen(cardID: currentCardID)
                        if !hasSeenSwipeTutorial {
                            showTutorial = true
                        }
                    }
                    .onChange(of: currentCardID) { _, newID in
                        markSeen(cardID: newID)
                    }

                    if showTutorial {
                        SwipeTutorialOverlay {
                            showTutorial = false
                            hasSeenSwipeTutorial = true
                        }
                    }
                }
            }
        }
    }

    private func markSeen(cardID: String?) {
        guard let cardID else { return }
        Task { await session.xpService.recordSeen(cardId: cardID) }
    }
}
