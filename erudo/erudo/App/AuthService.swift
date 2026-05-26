import Foundation
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import GoogleSignIn
import UIKit

@MainActor
@Observable
final class AuthService {
    private(set) var currentUser: User?
    private(set) var isSigningIn: Bool = false
    var errorMessage: String?

    init() {
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in self?.currentUser = user }
        }
    }

    var uid: String? { currentUser?.uid }
    var isSignedIn: Bool { currentUser != nil }

    func signInWithGoogle(presenting: UIViewController) async {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            errorMessage = "Missing Firebase clientID — check GoogleService-Info.plist."
            return
        }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        isSigningIn = true
        defer { isSigningIn = false }

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenting)
            guard let idToken = result.user.idToken?.tokenString else {
                errorMessage = "Google did not return an ID token."
                return
            }
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString
            )
            let auth = try await Auth.auth().signIn(with: credential)
            await ensureUserDoc(for: auth.user)
        } catch {
            // User cancelled or Google flow failed.
            errorMessage = (error as NSError).code == GIDSignInError.canceled.rawValue
                ? nil
                : error.localizedDescription
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func ensureUserDoc(for user: User) async {
        let ref = FirestoreService.shared.userDoc(uid: user.uid)
        let payload: [String: Any] = [
            "displayName": user.displayName ?? "",
            "email": user.email ?? "",
            "photoURL": user.photoURL?.absoluteString ?? "",
            "lastSeenAt": FieldValue.serverTimestamp(),
            "createdAt": FieldValue.serverTimestamp(),
        ]
        try? await ref.setData(payload, merge: true)
    }
}
