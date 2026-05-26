import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct erudoApp: App {
    @State private var auth: AuthService
    @State private var cards: CardsStore

    init() {
        FirebaseApp.configure()
        _auth = State(initialValue: AuthService())
        _cards = State(initialValue: CardsStore())
    }

    var body: some Scene {
        WindowGroup {
            AuthGate()
                .environment(auth)
                .environment(cards)
                .onOpenURL { url in
                    _ = GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
