import SwiftUI

struct DeckTileView: View {
    let deck: Deck
    @Environment(AppModel.self) private var app

    var body: some View {
        let counts = app.store.counts(for: deck)
        let total = deck.words.count

        VStack(alignment: .leading, spacing: 10) {
            Text(deck.name)
                .font(.headline)
                .lineSpacing(6)
                .multilineTextAlignment(.leading)

            Text("\(TeluguNumerals.string(counts.mastered))/\(TeluguNumerals.string(total))")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.green)

            ProgressView(value: Double(counts.mastered), total: Double(max(total, 1)))
                .tint(.green)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .accessibilityElement(children: .combine)
    }
}
