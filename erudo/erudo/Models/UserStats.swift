import Foundation

struct UserStats: Codable, Hashable {
    var totalXP: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastReadDate: Date?

    init(
        totalXP: Int = 0,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastReadDate: Date? = nil
    ) {
        self.totalXP = totalXP
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastReadDate = lastReadDate
    }
}

enum Rank: String, CaseIterable {
    case reader = "Reader"
    case student = "Student"
    case scholar = "Scholar"
    case polymath = "Polymath"

    static func from(xp: Int) -> Rank {
        switch xp {
        case ..<100: return .reader
        case 100..<500: return .student
        case 500..<2000: return .scholar
        default: return .polymath
        }
    }

    var minXP: Int {
        switch self {
        case .reader:   return 0
        case .student:  return 100
        case .scholar:  return 500
        case .polymath: return 2000
        }
    }

    var nextRankXP: Int? {
        switch self {
        case .reader:   return 100
        case .student:  return 500
        case .scholar:  return 2000
        case .polymath: return nil
        }
    }
}

extension UserStats {
    var rank: Rank { Rank.from(xp: totalXP) }

    var progressToNextRank: Double {
        guard let next = rank.nextRankXP else { return 1.0 }
        let span = Double(next - rank.minXP)
        let progress = Double(totalXP - rank.minXP)
        return min(max(progress / span, 0), 1)
    }
}
