import Foundation
import UIKit
import FirebaseFirestore

struct DailyUsage: Identifiable, Equatable {
    let id = UUID()
    let date: Date
    let seconds: Int
}

@MainActor
@Observable
final class ErudoTimeTracker {
    static let defaultDailyGoalSeconds = 1800     // 30 min
    static let defaultWeeklyGoalSeconds = 12600   // 3h 30m

    let uid: String
    private let firestore = FirestoreService.shared
    private let flushInterval: TimeInterval = 30

    private(set) var todaySeconds: Int = 0
    private(set) var weekTotalSeconds: Int = 0
    private(set) var dailyBreakdown: [DailyUsage] = []
    private(set) var dailyGoalSeconds: Int = defaultDailyGoalSeconds
    private(set) var weeklyGoalSeconds: Int = defaultWeeklyGoalSeconds

    private var sessionStart: Date?
    private var foregroundObserver: NSObjectProtocol?
    private var backgroundObserver: NSObjectProtocol?
    private var flushTimer: Timer?
    private var listener: ListenerRegistration?

    init(uid: String) {
        self.uid = uid
    }

    func start() {
        foregroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.beginSession() }
        }
        backgroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.endSession() }
        }

        if UIApplication.shared.applicationState == .active {
            beginSession()
        }

        listener = firestore.usageDoc(uid: uid).addSnapshotListener { [weak self] snapshot, _ in
            Task { @MainActor in self?.applySnapshot(snapshot) }
        }
    }

    func stop() {
        endSession()
        if let foregroundObserver { NotificationCenter.default.removeObserver(foregroundObserver) }
        if let backgroundObserver { NotificationCenter.default.removeObserver(backgroundObserver) }
        foregroundObserver = nil
        backgroundObserver = nil
        listener?.remove()
        listener = nil
        todaySeconds = 0
        weekTotalSeconds = 0
        dailyBreakdown = []
        sessionStart = nil
    }

    // MARK: session bookkeeping

    private func beginSession() {
        sessionStart = Date()
        flushTimer?.invalidate()
        flushTimer = Timer.scheduledTimer(withTimeInterval: flushInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        guard let start = sessionStart else { return }
        let now = Date()
        let elapsed = Int(now.timeIntervalSince(start))
        guard elapsed > 0 else { return }
        sessionStart = now
        Task { await flush(elapsed: elapsed, sessionStart: start) }
    }

    private func endSession() {
        flushTimer?.invalidate()
        flushTimer = nil
        guard let start = sessionStart else { return }
        let elapsed = Int(Date().timeIntervalSince(start))
        sessionStart = nil
        guard elapsed > 0 else { return }
        Task { await flush(elapsed: elapsed, sessionStart: start) }
    }

    private func flush(elapsed: Int, sessionStart: Date) async {
        let dayStart = Calendar.current.startOfDay(for: sessionStart)
        let dateKey = Self.dateString(for: dayStart)
        do {
            try await firestore.usageDoc(uid: uid).setData(
                [
                    "days.\(dateKey)": FieldValue.increment(Int64(elapsed)),
                    "lastUpdatedAt": FieldValue.serverTimestamp(),
                ],
                merge: true
            )
        } catch {
            print("[ErudoTimeTracker] flush failed: \(error)")
        }
    }

    // MARK: snapshot → state

    private func applySnapshot(_ snapshot: DocumentSnapshot?) {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        guard let weekAgo = cal.date(byAdding: .day, value: -6, to: today) else { return }
        let todayKey = Self.dateString(for: today)

        let data = snapshot?.data() ?? [:]

        // Days map — coerce values to Int defensively (Firestore returns NSNumber sometimes)
        var daysMap: [String: Int] = [:]
        if let raw = data["days"] as? [String: Any] {
            for (key, value) in raw {
                if let intValue = value as? Int {
                    daysMap[key] = intValue
                } else if let number = value as? NSNumber {
                    daysMap[key] = number.intValue
                }
            }
        }

        var breakdown: [DailyUsage] = []
        var total = 0
        for i in 0..<7 {
            guard let day = cal.date(byAdding: .day, value: i, to: weekAgo) else { continue }
            let key = Self.dateString(for: day)
            let secs = daysMap[key] ?? 0
            breakdown.append(DailyUsage(date: day, seconds: secs))
            total += secs
        }
        dailyBreakdown = breakdown
        weekTotalSeconds = total
        todaySeconds = daysMap[todayKey] ?? 0

        let storedDaily = data["dailyGoalSeconds"] as? Int ?? (data["dailyGoalSeconds"] as? NSNumber)?.intValue
        let storedWeekly = data["weeklyGoalSeconds"] as? Int ?? (data["weeklyGoalSeconds"] as? NSNumber)?.intValue
        dailyGoalSeconds = storedDaily ?? Self.defaultDailyGoalSeconds
        weeklyGoalSeconds = storedWeekly ?? Self.defaultWeeklyGoalSeconds

        // Seed defaults if either is missing
        if storedDaily == nil || storedWeekly == nil {
            let missingDaily = storedDaily == nil
            let missingWeekly = storedWeekly == nil
            Task { await seedDefaultGoals(missingDaily: missingDaily, missingWeekly: missingWeekly) }
        }
    }

    private func seedDefaultGoals(missingDaily: Bool, missingWeekly: Bool) async {
        var payload: [String: Any] = [:]
        if missingDaily { payload["dailyGoalSeconds"] = Self.defaultDailyGoalSeconds }
        if missingWeekly { payload["weeklyGoalSeconds"] = Self.defaultWeeklyGoalSeconds }
        guard !payload.isEmpty else { return }
        do {
            try await firestore.usageDoc(uid: uid).setData(payload, merge: true)
        } catch {
            print("[ErudoTimeTracker] seed defaults failed: \(error)")
        }
    }

    static func dateString(for date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        fmt.timeZone = TimeZone.current
        return fmt.string(from: date)
    }
}
