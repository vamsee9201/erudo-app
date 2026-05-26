import Foundation
import FirebaseFirestore

@MainActor
@Observable
final class CardsStore {
    private(set) var cards: [Card] = []
    private var listener: ListenerRegistration?

    func start() {
        guard listener == nil else { return }
        listener = FirestoreService.shared
            .cardsCollection()
            .order(by: "order")
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self, let snapshot else { return }
                self.cards = snapshot.documents.compactMap { try? $0.data(as: Card.self) }
            }
    }

    func stop() {
        listener?.remove()
        listener = nil
        cards = []
    }
}
