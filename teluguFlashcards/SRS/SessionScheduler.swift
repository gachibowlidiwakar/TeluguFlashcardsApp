import Foundation

/// Decides which card appears next in a study session.
///
/// Draw priorities:
///  1. Cards that are due again, missed (Novice) cards first.
///  2. New (unseen) cards, but only while fewer than `maxActiveBacklog` cards are in play.
///  3. If nothing is due, the soonest-due Learning/Novice card is brought forward.
///  4. Mastered cards that are due for a check, last of all.
/// The card just shown is never shown again straight away unless it is the only card left.
struct SessionScheduler {

    private struct Entry {
        let id: String
        var queue: Queue
        var dueStep: Int
    }

    /// Number of answers given so far in this session.
    private(set) var step = 0
    private var active: [Entry] = []
    private var newPool: [String] = []
    private var reviewPool: [String] = []
    private var lastShown: String?

    var activeCount: Int { active.count }
    var newCount: Int { newPool.count }

    /// Normal session: unseen cards, cards still being learned, and Mastered cards due for review.
    init<G: RandomNumberGenerator>(ids: [String],
                                   progress: (String) -> CardProgress,
                                   now: Date,
                                   using generator: inout G) {
        for id in ids.shuffled(using: &generator) {
            let p = progress(id)
            switch p.queue {
            case .none:
                newPool.append(id)
            case .some(.mastered):
                if SRSEngine.isReviewDue(p, now: now) { reviewPool.append(id) }
            case .some(let queue):
                active.append(Entry(id: id, queue: queue, dueStep: 0))
            }
        }
    }

    /// Review session: every card is shown once as a Mastered check.
    init<G: RandomNumberGenerator>(reviewing ids: [String], using generator: inout G) {
        reviewPool = ids.shuffled(using: &generator)
    }

    /// Returns the next card, or nil when the session is finished.
    mutating func drawNext() -> String? {
        if let id = draw(allowRepeat: false) { return id }
        return draw(allowRepeat: true)
    }

    /// Call after the answer has been applied to the card's progress.
    mutating func record<G: RandomNumberGenerator>(id: String,
                                                   result: CardProgress,
                                                   using generator: inout G) {
        step += 1
        lastShown = id
        guard let queue = result.queue,
              let gap = SRSEngine.gap(for: queue, streak: result.correctStreak, using: &generator) else {
            return   // Mastered: leaves the session
        }
        active.append(Entry(id: id, queue: queue, dueStep: step + gap + 1))
    }

    // MARK: Private

    private mutating func draw(allowRepeat: Bool) -> String? {
        let nextStep = step + 1
        let eligible = active.indices.filter { allowRepeat || active[$0].id != lastShown }

        // 1. Due cards: missed cards first, then the most overdue.
        let due = eligible.filter { active[$0].dueStep <= nextStep }
        if let index = due.min(by: { SessionScheduler.higherPriority(active[$0], active[$1]) }) {
            return active.remove(at: index).id
        }

        // 2. New cards, unless the backlog is large.
        if active.count < SRSConfig.maxActiveBacklog, !newPool.isEmpty {
            return newPool.removeFirst()
        }

        // 3. Nothing due: bring the soonest card forward.
        if let index = eligible.min(by: { active[$0].dueStep < active[$1].dueStep }) {
            return active.remove(at: index).id
        }

        // 4. Mastered sanity checks, lowest priority.
        if !reviewPool.isEmpty {
            return reviewPool.removeFirst()
        }
        return nil
    }

    private static func higherPriority(_ a: Entry, _ b: Entry) -> Bool {
        if a.queue != b.queue { return a.queue == .novice }
        return a.dueStep < b.dueStep
    }
}
