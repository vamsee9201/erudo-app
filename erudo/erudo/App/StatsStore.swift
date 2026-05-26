import Foundation
import FirebaseFirestore

@MainActor
@Observable
final class StatsStore {
    let uid: String
    private(set) var stats: UserStats = UserStats()
    private var listener: ListenerRegistration?

    init(uid: String) {
        self.uid = uid
    }

    func start() {
        guard listener == nil else { return }
        listener = FirestoreService.shared
            .statsDoc(uid: uid)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self else { return }
                if let snapshot, snapshot.exists, let value = try? snapshot.data(as: UserStats.self) {
                    self.stats = value
                } else {
                    self.stats = UserStats()
                }
            }
    }

    func stop() {
        listener?.remove()
        listener = nil
        stats = UserStats()
    }
}
