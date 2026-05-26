import Foundation
import FirebaseFirestore

@MainActor
final class XPService {
    let uid: String
    private let firestore = FirestoreService.shared
    private let cardStateStore: CardStateStore
    private let statsStore: StatsStore

    init(uid: String, cardStateStore: CardStateStore, statsStore: StatsStore) {
        self.uid = uid
        self.cardStateStore = cardStateStore
        self.statsStore = statsStore
    }

    func recordSeen(cardId: String) async {
        let current = cardStateStore.state(for: cardId)
        guard current.seenAt == nil else { return }

        var next = current
        next.seenAt = Date()
        await writeState(cardId: cardId, state: next)
        await addXPAndTickStreak(amount: 1)
    }

    func toggleSave(cardId: String) async {
        let current = cardStateStore.state(for: cardId)
        var next = current
        if next.isSaved {
            next.isSaved = false
            next.savedAt = nil
            await writeState(cardId: cardId, state: next)
        } else {
            next.isSaved = true
            next.savedAt = Date()
            await writeState(cardId: cardId, state: next)
            await addXP(amount: 3)
        }
    }

    func toggleLike(cardId: String) async {
        let current = cardStateStore.state(for: cardId)
        var next = current
        next.isLiked.toggle()
        await writeState(cardId: cardId, state: next)
    }

    func recordDeepDiveOpen(cardId: String) async {
        let current = cardStateStore.state(for: cardId)
        guard current.deepDiveOpenedAt == nil else { return }
        var next = current
        next.deepDiveOpenedAt = Date()
        await writeState(cardId: cardId, state: next)
        await addXP(amount: 5)
    }

    func recordFeedback(cardId: String, category: FeedbackCategory) async {
        let payload: [String: Any] = [
            "cardId": cardId,
            "category": category.rawValue,
            "recordedAt": FieldValue.serverTimestamp(),
        ]
        try? await firestore.feedbackCollection(uid: uid).addDocument(data: payload)
    }

    // MARK: writes

    private func writeState(cardId: String, state: CardState) async {
        do {
            try await firestore.cardStateDoc(uid: uid, cardId: cardId).setData(from: state, merge: true)
        } catch {
            print("[XPService] writeState failed for \(cardId): \(error)")
        }
    }

    private func addXP(amount: Int) async {
        var next = statsStore.stats
        next.totalXP += amount
        await writeStats(next)
    }

    private func addXPAndTickStreak(amount: Int) async {
        var next = statsStore.stats
        next.totalXP += amount

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        if let last = next.lastReadDate {
            let lastDay = cal.startOfDay(for: last)
            if lastDay == today {
                await writeStats(next)
                return
            }
            if let yesterday = cal.date(byAdding: .day, value: -1, to: today),
               lastDay == yesterday {
                next.currentStreak += 1
            } else {
                next.currentStreak = 1
            }
        } else {
            next.currentStreak = 1
        }
        next.lastReadDate = today
        if next.currentStreak > next.longestStreak {
            next.longestStreak = next.currentStreak
        }
        await writeStats(next)
    }

    private func writeStats(_ stats: UserStats) async {
        do {
            try await firestore.statsDoc(uid: uid).setData(from: stats, merge: true)
        } catch {
            print("[XPService] writeStats failed: \(error)")
        }
    }
}
