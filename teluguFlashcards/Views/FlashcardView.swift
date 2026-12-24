import SwiftUI

/// Rotates a card face around the Y axis. The front is visible for 0–90°, the back for 90–180°.
struct FlipFace: ViewModifier, Animatable {
    var angle: Double          // 0 = front showing, 180 = back showing
    let isFront: Bool

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    func body(content: Content) -> some View {
        let faceAngle = isFront ? angle : angle - 180   // the back is counter-rotated so text is not mirrored
        let visible = isFront ? angle < 90 : angle >= 90
        content
            .rotation3DEffect(.degrees(faceAngle), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
            .opacity(visible ? 1 : 0)
    }
}

struct FlashcardView: View {
    let word: Word
    /// nil = the card has never been answered, so no badge is shown.
    let queue: Queue?
    let isFlipped: Bool
    let onFlip: () -> Void
    let onAnswer: (Bool) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            face(front, isFront: true)
                .allowsHitTesting(!isFlipped)
                .accessibilityHidden(isFlipped)
            face(back, isFront: false)
                .allowsHitTesting(isFlipped)
                .accessibilityHidden(!isFlipped)
        }
    }

    @ViewBuilder
    private func face<V: View>(_ content: V, isFront: Bool) -> some View {
        if reduceMotion {
            content.opacity(isFront != isFlipped ? 1 : 0)
        } else {
            content.modifier(FlipFace(angle: isFlipped ? 180 : 0, isFront: isFront))
        }
    }

    // MARK: Front

    private var front: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 12) {
                Spacer(minLength: 0)
                Text(word.word)
                    .font(.system(size: 46, weight: .bold))
                    .multilineTextAlignment(.center)
                    .lineSpacing(8)
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal, 20)
                Text(Strings.flipHint)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)

            if let queue {
                QueueBadge(queue: queue)
                    .padding(12)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 400)
        .background(cardBackground)
        .contentShape(Rectangle())
        .onTapGesture(perform: onFlip)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(queue.map { "\(word.word), \($0.badgeTitle)" } ?? word.word)
        .accessibilityHint(Strings.cardAccessibilityHint)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Back

    private var back: some View {
        VStack(spacing: 16) {
            VStack(spacing: 14) {
                Text("\(word.word) · \(word.partOfSpeech)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Text(word.meaning)
                    .font(.system(size: 28, weight: .bold))
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                Divider()

                Text(word.sentence)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture(perform: onFlip)   // tap the text to turn the card back

            Spacer(minLength: 8)

            VStack(spacing: 10) {
                Button { onAnswer(true) } label: {
                    Text(Strings.know)
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)

                Button { onAnswer(false) } label: {
                    Text(Strings.dontKnow)
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 400)
        .background(cardBackground)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(Color(.secondarySystemBackground))
            .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
    }
}

struct QueueBadge: View {
    let queue: Queue

    var body: some View {
        Text(queue.badgeTitle)
            .font(.caption.bold())
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(queue.color.opacity(0.18), in: Capsule())
            .foregroundStyle(queue.color)
    }
}
