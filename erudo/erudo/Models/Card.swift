import Foundation
import FirebaseFirestore

struct Card: Identifiable, Codable, Hashable {
    @DocumentID var documentID: String?

    let order: Int
    let archetype: String
    let headline: String
    let bodyParagraphs: [String]
    let sourcesText: String
    let topicTags: [String]
    let deepDiveBodyParagraphs: [String]?

    var id: String { documentID ?? String(order) }

    var archetypeKind: Archetype {
        Archetype(rawValue: archetype) ?? .counterintuitive
    }

    var bodyText: String {
        bodyParagraphs.joined(separator: "\n\n")
    }

    var deepDiveText: String? {
        guard let paragraphs = deepDiveBodyParagraphs, !paragraphs.isEmpty else { return nil }
        return paragraphs.joined(separator: "\n\n")
    }

    var hasDeepDive: Bool {
        deepDiveText != nil
    }
}
