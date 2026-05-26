import SwiftUI

struct FeedbackSheet: View {
    @Environment(UserSession.self) private var session
    @Environment(\.dismiss) private var dismiss
    let card: Card

    @State private var submitted = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("FEEDBACK")
                        .archetypeTagStyle()
                        .padding(.bottom, 12)

                    Text("What's off about this card?")
                        .font(.system(.title2, design: .serif, weight: .regular))
                        .foregroundStyle(Color.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 26)

                    VStack(spacing: 10) {
                        ForEach(FeedbackCategory.allCases) { category in
                            categoryRow(category)
                        }
                    }
                }
                .padding(.horizontal, 28)
                .padding(.top, 28)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
            .opacity(submitted ? 0 : 1)

            if submitted {
                successOverlay
                    .transition(.opacity)
            }
        }
        .background(Color.paper.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.3), value: submitted)
    }

    private var successOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.brandRed)
                .scaleEffect(submitted ? 1.0 : 0.5)
                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: submitted)

            Text("Feedback submitted")
                .font(.system(.body, design: .serif))
                .foregroundStyle(Color.ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            try? await Task.sleep(for: .seconds(1.5))
            dismiss()
        }
    }

    private func categoryRow(_ category: FeedbackCategory) -> some View {
        Button {
            Haptics.success()
            Task {
                await session.xpService.recordFeedback(cardId: card.id, category: category)
                await MainActor.run { submitted = true }
            }
        } label: {
            HStack {
                Text(category.label)
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(Color.ink)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.inkMuted)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.ink.opacity(0.03))
            )
        }
        .buttonStyle(.plain)
    }
}
