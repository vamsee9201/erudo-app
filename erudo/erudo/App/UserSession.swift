import Foundation

@MainActor
@Observable
final class UserSession {
    let uid: String
    let cardStateStore: CardStateStore
    let statsStore: StatsStore
    let xpService: XPService
    let erudoTimeTracker: ErudoTimeTracker

    init(uid: String) {
        self.uid = uid
        let cardState = CardStateStore(uid: uid)
        let stats = StatsStore(uid: uid)
        self.cardStateStore = cardState
        self.statsStore = stats
        self.xpService = XPService(uid: uid, cardStateStore: cardState, statsStore: stats)
        self.erudoTimeTracker = ErudoTimeTracker(uid: uid)
    }

    func start() {
        cardStateStore.start()
        statsStore.start()
        erudoTimeTracker.start()
    }

    func stop() {
        cardStateStore.stop()
        statsStore.stop()
        erudoTimeTracker.stop()
    }
}
