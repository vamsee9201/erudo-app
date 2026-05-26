import Foundation
import FirebaseFirestore

struct CardState: Codable, Hashable {
    @DocumentID var documentID: String?

    var isSaved: Bool
    var savedAt: Date?
    var isLiked: Bool
    var seenAt: Date?
    var deepDiveOpenedAt: Date?

    init(
        documentID: String? = nil,
        isSaved: Bool = false,
        savedAt: Date? = nil,
        isLiked: Bool = false,
        seenAt: Date? = nil,
        deepDiveOpenedAt: Date? = nil
    ) {
        self.documentID = documentID
        self.isSaved = isSaved
        self.savedAt = savedAt
        self.isLiked = isLiked
        self.seenAt = seenAt
        self.deepDiveOpenedAt = deepDiveOpenedAt
    }

    static let empty = CardState()
}
