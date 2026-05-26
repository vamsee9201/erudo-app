import Foundation
import FirebaseFirestore

/// Provides access to the `erudoapp` named Firestore database and the
/// document/collection references used throughout the app.
final class FirestoreService {
    static let shared = FirestoreService()

    let db: Firestore

    private init() {
        let settings = FirestoreSettings()
        settings.cacheSettings = PersistentCacheSettings(sizeBytes: NSNumber(value: FirestoreCacheSizeUnlimited))
        let firestore = Firestore.firestore(database: "erudoapp")
        firestore.settings = settings
        self.db = firestore
    }

    func cardsCollection() -> CollectionReference {
        db.collection("cards")
    }

    func userDoc(uid: String) -> DocumentReference {
        db.collection("users").document(uid)
    }

    func cardStateCollection(uid: String) -> CollectionReference {
        userDoc(uid: uid).collection("cardState")
    }

    func cardStateDoc(uid: String, cardId: String) -> DocumentReference {
        cardStateCollection(uid: uid).document(cardId)
    }

    func statsDoc(uid: String) -> DocumentReference {
        userDoc(uid: uid).collection("stats").document("main")
    }

    func feedbackCollection(uid: String) -> CollectionReference {
        userDoc(uid: uid).collection("feedback")
    }

    func usageDoc(uid: String) -> DocumentReference {
        userDoc(uid: uid).collection("usage").document("main")
    }

    func screenTimeSelectionDoc(uid: String) -> DocumentReference {
        userDoc(uid: uid).collection("screenTime").document("selection")
    }

    func dailyUsageCollection(uid: String) -> CollectionReference {
        userDoc(uid: uid).collection("usage")
    }

    func dailyUsageDoc(uid: String, dateString: String) -> DocumentReference {
        dailyUsageCollection(uid: uid).document(dateString)
    }
}
