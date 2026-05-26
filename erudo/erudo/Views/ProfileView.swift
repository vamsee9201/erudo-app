import SwiftUI

struct ProfileView: View {
    @Environment(AuthService.self) private var auth
    @Environment(UserSession.self) private var session
    @Environment(CardsStore.self) private var cardsStore

    @State private var showingSaved = false

    private var stats: UserStats { session.statsStore.stats }
    private var states: [String: CardState] { session.cardStateStore.states }

    private var cardsRead: Int { states.values.filter { $0.seenAt != nil }.count }
    private var cardsSaved: Int { states.values.filter { $0.isSaved }.count }
    private var deepDivesOpened: Int { states.values.filter { $0.deepDiveOpenedAt != nil }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                rankSection
                savedRow
                streakSection
                ReadingTimeSection()
                ContributionGridView()
                statGrid
                signOutButton
            }
            .padding(.horizontal, 28)
            .padding(.top, 24)
            .padding(.bottom, 48)
        }
        .background(Color.paper.ignoresSafeArea())
        .sheet(isPresented: $showingSaved) {
            SavedView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }

    private var savedRow: some View {
        Button {
            showingSaved = true
        } label: {
            HStack {
                Text("SAVED").archetypeTagStyle()
                Spacer()
                Text("\(cardsSaved) card\(cardsSaved == 1 ? "" : "s")")
                    .font(.system(.caption, design: .serif))
                    .foregroundStyle(Color.inkMuted)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(Color.inkMuted)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.ink.opacity(0.03))
            )
        }
        .buttonStyle(.plain)
    }

    private var rankSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("RANK").archetypeTagStyle()
            Text(stats.rank.rawValue)
                .font(.system(.largeTitle, design: .serif, weight: .regular))
                .foregroundStyle(Color.ink)
            xpBar
        }
    }

    private var xpBar: some View {
        let next = stats.rank.nextRankXP
        return VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.inkFaint.opacity(0.3))
                        .frame(height: 5)
                    Capsule()
                        .fill(Color.brandRed)
                        .frame(width: max(4, geo.size.width * stats.progressToNextRank), height: 5)
                }
            }
            .frame(height: 5)

            HStack {
                Text("\(stats.totalXP) XP")
                if let next {
                    Text("→ \(next) for \(Rank.from(xp: next).rawValue)")
                        .foregroundStyle(Color.inkMuted)
                } else {
                    Text("· max rank")
                        .foregroundStyle(Color.inkMuted)
                }
            }
            .font(.system(.caption, design: .serif))
            .foregroundStyle(Color.ink)
        }
    }

    private var streakSection: some View {
        let cur = stats.currentStreak
        let lon = stats.longestStreak
        return Text("Current streak: \(cur) day\(cur == 1 ? "" : "s") · Longest \(lon)")
            .font(.system(.subheadline, design: .serif))
            .foregroundStyle(Color.inkMuted)
    }

    private var statGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            statTile(label: "CARDS READ", value: "\(cardsRead)")
            statTile(label: "CARDS SAVED", value: "\(cardsSaved)")
            statTile(label: "DEEP DIVES", value: "\(deepDivesOpened)")
            statTile(label: "LONGEST STREAK", value: "\(stats.longestStreak)")
        }
    }

    private func statTile(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).archetypeTagStyle()
            Text(value)
                .font(.system(.title, design: .serif, weight: .regular))
                .foregroundStyle(Color.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.ink.opacity(0.03))
        )
    }

    private var signOutButton: some View {
        Button {
            auth.signOut()
        } label: {
            Text("SIGN OUT")
                .font(.system(.caption2, design: .default, weight: .semibold))
                .tracking(2.4)
                .foregroundStyle(Color.inkMuted)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.inkFaint.opacity(0.5), lineWidth: 0.5)
                )
        }
        .buttonStyle(.plain)
        .padding(.top, 16)
    }
}
