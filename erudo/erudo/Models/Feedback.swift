import Foundation

enum FeedbackCategory: String, CaseIterable, Identifiable {
    case wrongClaim    = "Wrong claim or factual error"
    case voiceOff      = "Voice feels off"
    case boring        = "Boring or didn't land"
    case inappropriate = "Inappropriate"

    var id: String { rawValue }
    var label: String { rawValue }
}
