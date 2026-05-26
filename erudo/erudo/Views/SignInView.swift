import SwiftUI
import UIKit

struct SignInView: View {
    @Environment(AuthService.self) private var auth

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(alignment: .leading, spacing: 16) {
                Text("ERUDO")
                    .archetypeTagStyle()
                Text("Short, sharp arguments about how the world works.")
                    .font(.erudoHeadline())
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)

            Spacer()

            VStack(spacing: 12) {
                googleButton

                if let message = auth.errorMessage {
                    Text(message)
                        .font(.system(.footnote, design: .serif))
                        .foregroundStyle(Color.brandRed)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 48)
        }
        .background(Color.paper.ignoresSafeArea())
    }

    private var googleButton: some View {
        Button {
            startGoogleSignIn()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "g.circle.fill")
                    .font(.system(size: 20, weight: .regular))
                Text(auth.isSigningIn ? "Signing in…" : "Continue with Google")
                    .font(.system(.body, design: .serif, weight: .medium))
            }
            .foregroundStyle(Color.paper)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.ink)
            )
        }
        .buttonStyle(.plain)
        .disabled(auth.isSigningIn)
    }

    private func startGoogleSignIn() {
        guard let presenting = topViewController() else { return }
        Task { await auth.signInWithGoogle(presenting: presenting) }
    }

    private func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
        guard let root = scenes.first?.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            return nil
        }
        var current: UIViewController = root
        while let presented = current.presentedViewController {
            current = presented
        }
        return current
    }
}
