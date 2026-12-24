import SwiftUI

/// Progress bars shown BELOW the card: Mastered (green), Learning (orange), Novice (red).
/// Cards not yet seen have no queue; they are only listed as a small count.
struct QueueBarsView: View {
    let mastered: Int
    let learning: Int
    let novice: Int
    let unseen: Int

    private var total: Int { max(mastered + learning + novice + unseen, 1) }

    var body: some View {
        VStack(spacing: 12) {
            row(.mastered, count: mastered)
            row(.learning, count: learning)
            row(.novice, count: novice)

            HStack {
                Text(Strings.unseen)
                Spacer()
                Text(TeluguNumerals.string(unseen))
                    .bold()
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
    }

    private func row(_ queue: Queue, count: Int) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(queue.barTitle)
                    .lineSpacing(4)
                Spacer()
                Text(TeluguNumerals.string(count))
                    .bold()
                    .foregroundStyle(queue.color)
            }
            .font(.subheadline)

            ProgressView(value: Double(count), total: Double(total))
                .tint(queue.color)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    QueueBarsView(mastered: 27, learning: 6, novice: 4, unseen: 13)
        .padding()
}
