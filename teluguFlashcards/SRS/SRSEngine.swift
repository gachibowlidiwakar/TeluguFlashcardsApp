import Foundation

/// Tune the spaced repetition here.
struct SRSConfig {
    /// Consecutive correct answers a missed card needs before it becomes Mastered.
    static let masteryStreak = 2
    /// Other cards shown before a missed (Novice) card comes back.
    static let noviceGapRange = 3...6
    /// Other cards shown before a Learning card comes back.
    static let learningGapRange = 8...12
    /// Extra cards added to the Learning gap for every correct answer beyond the first.
    static let learningGapGrowthPerStreak = 4
    /// When this many cards are in play, no new cards are introduced until some are cleared.
    static let maxActiveBacklog = 8
    /// Days until a Mastered card is checked again. Each correct check moves to the next, longer interval.
    static let masteredReviewIntervalsDays = [7, 21, 60, 150]
}

/// Pure logic: no UI, no files. Easy to test.
enum SRSEngine {

    /// The state machine for one answer.
    ///
    /// Unseen  + yes -> Mastered          Unseen  + no -> Novice
    /// Novice  + yes -> Learning, then Mastered after `masteryStreak` correct in a row
    /// Learning+ yes -> streak + 1 (Mastered when the streak is reached)
    /// Novice / Learning + no -> Novice, streak 0
    /// Mastered+ yes -> stays Mastered, next review pushed further out
    /// Mastered+ no  -> Novice (a lapse), streak 0
    static func applyAnswer(_ progress: CardProgress, knewIt: Bool, now: Date) -> CardProgress {
        var p = progress
        p.lastSeen = now

        if knewIt {
            switch progress.queue {
            case nil:
                p.correctStreak = SRSConfig.masteryStreak
                promote(&p, toLevel: 0, now: now)
            case .novice?, .learning?:
                p.correctStreak += 1
                if p.correctStreak >= SRSConfig.masteryStreak {
                    promote(&p, toLevel: 0, now: now)
                } else {
                    p.queue = .learning
                }
            case .mastered?:
                p.correctStreak += 1
                promote(&p, toLevel: progress.reviewLevel + 1, now: now)
            }
        } else {
            if progress.queue == .mastered { p.lapses += 1 }
            p.queue = .novice
            p.correctStreak = 0
            p.reviewLevel = 0
            p.nextReview = nil
        }
        return p
    }

    private static func promote(_ p: inout CardProgress, toLevel level: Int, now: Date) {
        let intervals = SRSConfig.masteredReviewIntervalsDays
        let capped = min(max(level, 0), intervals.count - 1)
        p.queue = .mastered
        p.reviewLevel = capped
        p.nextReview = now.addingTimeInterval(Double(intervals[capped]) * 86_400)
    }

    /// A Mastered card is due for a sanity check once its next review date has passed.
    static func isReviewDue(_ progress: CardProgress, now: Date) -> Bool {
        guard progress.queue == .mastered else { return false }
        if let due = progress.nextReview { return due <= now }
        guard let last = progress.lastSeen else { return true }
        return now.timeIntervalSince(last) > Double(SRSConfig.masteredReviewIntervalsDays[0]) * 86_400
    }

    /// How many other cards appear before this card returns in the current session.
    /// Mastered cards leave the session (nil).
    static func gap<G: RandomNumberGenerator>(for queue: Queue,
                                              streak: Int,
                                              using generator: inout G) -> Int? {
        switch queue {
        case .novice:
            return Int.random(in: SRSConfig.noviceGapRange, using: &generator)
        case .learning:
            let base = Int.random(in: SRSConfig.learningGapRange, using: &generator)
            return base + max(0, streak - 1) * SRSConfig.learningGapGrowthPerStreak
        case .mastered:
            return nil
        }
    }
}
