import SwiftUI

struct AuthGate: View {
    @Environment(AuthService.self) private var auth
    @Environment(CardsStore.self) private var cards
    @State private var session: UserSession?

    var body: some View {
        Group {
            if let session, auth.uid != nil {
                RootView()
                    .environment(session)
            } else {
                SignInView()
            }
        }
        .onChange(of: auth.uid, initial: true) { _, newUid in
            handle(uid: newUid)
        }
    }

    private func handle(uid: String?) {
        if let uid {
            if session?.uid == uid { return }
            session?.stop()
            let next = UserSession(uid: uid)
            next.start()
            session = next
            cards.start()
        } else {
            session?.stop()
            session = nil
            cards.stop()
        }
    }
}
