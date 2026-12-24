import Foundation
import Observation

@Observable
final class StudySessionViewModel {
    enum Phase {
        case studying
        case completed      // every card reached Mastered
        case allMastered    // nothing to study when the deck was opened
    }

    let deck: Deck
    private let store: ProgressStore
    private let now: () -> Date
    private let wordsByID: [String: Word]

    @ObservationIgnored private var scheduler: SessionScheduler
    @ObservationIgnored private var generator = SystemRandomNumberGenerator()

    private(set) var currentID: String?
    private(set) var phase: Phase

    init(deck: Deck, store: ProgressStore, now: @escaping () -> Date = Date.init) {
        self.deck = deck
        self.store = store
        self.now = now
        self.wordsByID = Dictionary(deck.words.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

        var localGenerator = SystemRandomNumberGenerator()
        var newScheduler = SessionScheduler(ids: deck.words.map { $0.id },
                                            progress: { store.progress(for: $0) },
                                            now: now(),
                                            using: &localGenerator)
        let first = newScheduler.drawNext()
        self.scheduler = newScheduler
        self.currentID = first
        self.phase = first == nil ? .allMastered : .studying
    }

    var current: Word? {
        guard let id = currentID else { return nil }
        return wordsByID[id]
    }

    func answer(knewIt: Bool) {
        guard phase == .studying, let id = currentID else { return }

        let updated = SRSEngine.applyAnswer(store.progress(for: id), knewIt: knewIt, now: now())
        store.set(updated, for: id)
        store.save()   // saved after every answer

        scheduler.record(id: id, result: updated, using: &generator)
        currentID = scheduler.drawNext()
        if currentID == nil { phase = .completed }
    }

    /// Clears this deck's progress and starts over.
    func restartDeck() {
        store.reset(ids: deck.words.map { $0.id })
        scheduler = SessionScheduler(ids: deck.words.map { $0.id },
                                     progress: { [store] in store.progress(for: $0) },
                                     now: now(),
                                     using: &generator)
        currentID = scheduler.drawNext()
        phase = currentID == nil ? .allMastered : .studying
    }

    /// Check every card once more as a Mastered review, without wiping progress.
    func startReview() {
        scheduler = SessionScheduler(reviewing: deck.words.map { $0.id }, using: &generator)
        currentID = scheduler.drawNext()
        phase = currentID == nil ? .allMastered : .studying
    }
}
