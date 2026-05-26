import SwiftUI

struct SavedView: View {
    @Environment(CardsStore.self) private var cardsStore
    @Environment(UserSession.self) private var session
    @Environment(\.dismiss) private var dismiss
    @State private var expanded: Card? = nil

    private var savedCards: [Card] {
        let states = session.cardStateStore.states
        return cardsStore.cards
            .compactMap { card -> (Card, Date)? in
                guard let state = states[card.id], state.isSaved else { return nil }
                return (card, state.savedAt ?? .distantPast)
            }
            .sorted { $0.1 > $1.1 }
            .map { $0.0 }
    }

    var body: some View {
        ZStack {
            Color.paper.ignoresSafeArea()

            if savedCards.isEmpty {
                ContentUnavailableView(
                    "Nothing saved yet",
                    systemImage: "bookmark",
                    description: Text("Tap the bookmark on any card to keep it here.")
                )
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        Text("SAVED")
                            .archetypeTagStyle()
                            .padding(.horizontal, 28)
                            .padding(.top, 28)
                            .padding(.bottom, 18)

                        ForEach(savedCards) { card in
                            Button {
                                expanded = card
                            } label: {
                                savedRow(card: card)
                            }
                            .buttonStyle(.plain)

                            Rectangle()
                                .fill(Color.inkFaint.opacity(0.4))
                                .frame(height: 0.5)
                                .padding(.horizontal, 28)
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .sheet(item: $expanded) { card in
            DeepDiveView(card: card)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }

    @ViewBuilder
    private func savedRow(card: Card) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(card.archetypeKind.label)
                .archetypeTagStyle()
            Text(card.headline)
                .font(.system(.title3, design: .serif, weight: .regular))
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
