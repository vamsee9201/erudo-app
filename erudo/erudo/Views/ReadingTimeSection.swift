import SwiftUI

struct ReadingTimeSection: View {
    @Environment(UserSession.self) private var session

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("READING TIME").archetypeTagStyle()

            periodBlock(
                title: "TODAY",
                actualSeconds: session.erudoTimeTracker.todaySeconds,
                goalSeconds: session.erudoTimeTracker.dailyGoalSeconds,
                goalLabel: "daily goal"
            )

            divider

            periodBlock(
                title: "THIS WEEK",
                actualSeconds: session.erudoTimeTracker.weekTotalSeconds,
                goalSeconds: session.erudoTimeTracker.weeklyGoalSeconds,
                goalLabel: "weekly goal"
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.ink.opacity(0.03))
        )
    }

    // MARK: period block

    private func periodBlock(
        title: String,
        actualSeconds: Int,
        goalSeconds: Int,
        goalLabel: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).archetypeTagStyle()

            HStack(alignment: .firstTextBaseline) {
                fractionText(actual: actualSeconds, goal: goalSeconds)
                Spacer()
                Text("on Erudo")
                    .font(.system(.caption, design: .serif))
                    .foregroundStyle(Color.inkMuted)
            }

            progressBar(actual: actualSeconds, goal: goalSeconds)

            Text(goalLabel)
                .font(.system(.caption2, design: .serif))
                .foregroundStyle(Color.inkMuted)
        }
    }

    private func fractionText(actual: Int, goal: Int) -> Text {
        Text(Self.formatDuration(seconds: actual))
            .font(.system(.title2, design: .serif, weight: .regular))
            .foregroundStyle(Color.ink)
        +
        Text(" / \(Self.formatDuration(seconds: goal))")
            .font(.system(.title3, design: .serif, weight: .regular))
            .foregroundStyle(Color.inkMuted)
    }

    private func progressBar(actual: Int, goal: Int) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.inkFaint.opacity(0.25))
                Capsule()
                    .fill(Color.brandRed)
                    .frame(width: max(2, geo.size.width * progressFraction(actual: actual, goal: goal)))
            }
        }
        .frame(height: 6)
    }

    private func progressFraction(actual: Int, goal: Int) -> Double {
        guard goal > 0 else { return 0 }
        return min(Double(actual) / Double(goal), 1.0)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.inkFaint.opacity(0.4))
            .frame(height: 0.5)
            .padding(.vertical, 2)
    }

    static func formatDuration(seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
