import SwiftUI

struct StudyView: View {
    let deck: Deck
    let store: ProgressStore

    @State private var vm: StudySessionViewModel
    @State private var isFlipped = false
    @State private var inputLocked = false

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(deck: Deck, store: ProgressStore) {
        self.deck = deck
        self.store = store
        // A new StudyView is created each time a deck is opened, so the order is reshuffled every time.
        _vm = State(initialValue: StudySessionViewModel(deck: deck, store: store))
    }

    var body: some View {
        content
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            .navigationTitle(deck.name)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        store.save()
                        dismiss()
                    } label: {
                        Label(Strings.back, systemImage: "chevron.backward")
                    }
                }
            }
            .onDisappear { store.save() }
    }

    @ViewBuilder
    private var content: some View {
        switch vm.phase {
        case .studying:
            studyingView
        case .completed:
            CompletionView(title: Strings.completedTitle,
                           message: Strings.completedMessage,
                           primaryTitle: Strings.goHome,
                           primaryAction: { dismiss() })
        case .allMastered:
            CompletionView(title: Strings.allMasteredTitle,
                           message: Strings.allMasteredMessage,
                           primaryTitle: Strings.restart,
                           primaryAction: {
                               isFlipped = false
                               vm.restartDeck()
                           },
                           secondaryTitle: Strings.review,
                           secondaryAction: {
                               isFlipped = false
                               vm.startReview()
                           },
                           tertiaryTitle: Strings.goHome,
                           tertiaryAction: { dismiss() })
        }
    }

    private var studyingView: some View {
        let counts = store.counts(for: deck)
        return ScrollView {
            VStack(spacing: 20) {
                if let word = vm.current {
                    FlashcardView(word: word,
                                  queue: store.progress(for: word.id).queue,
                                  isFlipped: isFlipped,
                                  onFlip: flip,
                                  onAnswer: answer)
                }
                // The queues sit BELOW the card, never on it.
                QueueBarsView(mastered: counts.mastered,
                              learning: counts.learning,
                              novice: counts.novice,
                              unseen: counts.unseen)
            }
            .padding(.top, 8)
        }
    }

    private func flip() {
        guard !inputLocked else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let animation: Animation = reduceMotion ? .easeInOut(duration: 0.2) : .easeInOut(duration: 0.5)
        withAnimation(animation) { isFlipped.toggle() }
    }

    private func answer(_ knewIt: Bool) {
        // Ignore a second tap while the transition is in progress.
        guard !inputLocked, isFlipped else { return }
        inputLocked = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        // Reset the flip and swap the card in one non-animated step: no reverse-flip glitch.
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isFlipped = false
            vm.answer(knewIt: knewIt)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            inputLocked = false
        }
    }
}
