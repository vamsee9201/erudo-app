import Foundation
import FirebaseFirestore

@MainActor
@Observable
final class CardStateStore {
    let uid: String
    private(set) var states: [String: CardState] = [:]
    private var listener: ListenerRegistration?

    init(uid: String) {
        self.uid = uid
    }

    func start() {
        guard listener == nil else { return }
        listener = FirestoreService.shared
            .cardStateCollection(uid: uid)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self, let snapshot else { return }
                var next: [String: CardState] = [:]
                for doc in snapshot.documents {
                    guard let state = try? doc.data(as: CardState.self) else { continue }
                    next[doc.documentID] = state
                }
                self.states = next
            }
    }

    func stop() {
        listener?.remove()
        listener = nil
        states = [:]
    }

    func state(for cardId: String) -> CardState {
        states[cardId] ?? .empty
    }
}
