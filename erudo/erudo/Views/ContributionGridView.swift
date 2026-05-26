import SwiftUI

struct ContributionGridView: View {
    @Environment(UserSession.self) private var session
    @State private var selection: (date: Date, count: Int)?

    private let weeks = 52
    private let cellSize: CGFloat = 11
    private let cellGap: CGFloat = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ACTIVITY")
                .archetypeTagStyle()

            ScrollView(.horizontal, showsIndicators: false) {
                ScrollViewReader { proxy in
                    HStack(alignment: .top, spacing: cellGap) {
                        ForEach(Array(gridColumns.enumerated()), id: \.offset) { idx, column in
                            VStack(spacing: cellGap) {
                                ForEach(Array(column.enumerated()), id: \.offset) { _, date in
                                    cell(for: date)
                                }
                            }
                            .id(idx)
                        }
                    }
                    .padding(.vertical, 4)
                    .onAppear {
                        proxy.scrollTo(weeks - 1, anchor: .trailing)
                    }
                }
            }

            Text(selection.map(selectionLabel) ?? legendLabel)
                .font(.system(.caption, design: .serif))
                .foregroundStyle(Color.inkMuted)
                .animation(.easeInOut(duration: 0.15), value: selection?.date)
        }
    }

    private func cell(for date: Date) -> some View {
        let cal = Calendar.current
        let day = cal.startOfDay(for: date)
        let count = dailyCounts[day] ?? 0
        let today = cal.startOfDay(for: Date())
        let isFuture = day > today
        let isSelected = selection?.date == day

        return RoundedRectangle(cornerRadius: 2.5)
            .fill(isFuture ? Color.clear : Color.brandRed.opacity(opacityFor(count: count)))
            .overlay(
                RoundedRectangle(cornerRadius: 2.5)
                    .stroke(isSelected ? Color.ink : Color.inkFaint.opacity(0.25), lineWidth: isSelected ? 1 : 0.5)
            )
            .frame(width: cellSize, height: cellSize)
            .contentShape(Rectangle())
            .onTapGesture {
                guard !isFuture else { return }
                selection = (day, count)
            }
    }

    private var dailyCounts: [Date: Int] {
        let cal = Calendar.current
        var counts: [Date: Int] = [:]
        for state in session.cardStateStore.states.values {
            guard let seen = state.seenAt else { continue }
            let day = cal.startOfDay(for: seen)
            counts[day, default: 0] += 1
        }
        return counts
    }

    private var gridColumns: [[Date]] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let weekday = cal.component(.weekday, from: today)
        let daysIntoWeek = weekday - 1
        guard let thisWeekSunday = cal.date(byAdding: .day, value: -daysIntoWeek, to: today),
              let firstSunday = cal.date(byAdding: .day, value: -(weeks - 1) * 7, to: thisWeekSunday)
        else { return [] }

        var cols: [[Date]] = []
        for w in 0..<weeks {
            var col: [Date] = []
            for d in 0..<7 {
                if let date = cal.date(byAdding: .day, value: w * 7 + d, to: firstSunday) {
                    col.append(date)
                }
            }
            cols.append(col)
        }
        return cols
    }

    private func opacityFor(count: Int) -> Double {
        switch count {
        case 0: return 0.10
        case 1...2: return 0.30
        case 3...5: return 0.55
        case 6...10: return 0.80
        default: return 1.0
        }
    }

    private var legendLabel: String {
        "Tap a square to see that day's reading."
    }

    private func selectionLabel(_ sel: (date: Date, count: Int)) -> String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        return "\(fmt.string(from: sel.date)) · \(sel.count) card\(sel.count == 1 ? "" : "s") read"
    }
}
