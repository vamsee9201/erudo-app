import SwiftUI

struct DeepDiveView: View {
    let card: Card
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(card.archetypeKind.label)
                    .archetypeTagStyle()
                    .padding(.bottom, 18)

                Text(card.headline)
                    .font(.erudoDeepDiveHeadline())
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(4)
                    .padding(.bottom, 26)

                if let paragraphs = card.deepDiveBodyParagraphs {
                    ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                        Text(paragraph)
                            .font(.erudoBody())
                            .foregroundStyle(Color.ink)
                            .lineSpacing(7)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, 18)
                    }
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 28)
            .padding(.top, 28)
        }
        .background(Color.paper.ignoresSafeArea())
        .scrollIndicators(.hidden)
    }
}
