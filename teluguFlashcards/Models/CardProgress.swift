import Foundation

enum Queue: String, Codable {
    case novice
    case learning
    case mastered
}

struct CardProgress: Codable {
    /// nil = the card has never been answered, so it has no tag.
    var queue: Queue? = nil
    var lastSeen: Date? = nil
    /// Consecutive correct answers since the last miss.
    var correctStreak: Int = 0
    var lapses: Int = 0
    /// Which review interval a Mastered card is on (0 = shortest).
    var reviewLevel: Int = 0
    /// When a Mastered card should next be checked.
    var nextReview: Date? = nil

    init() {}

    // Tolerant decoding, so progress files saved by earlier versions still load.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        queue = try c.decodeIfPresent(Queue.self, forKey: .queue)
        lastSeen = try c.decodeIfPresent(Date.self, forKey: .lastSeen)
        correctStreak = try c.decodeIfPresent(Int.self, forKey: .correctStreak) ?? 0
        lapses = try c.decodeIfPresent(Int.self, forKey: .lapses) ?? 0
        reviewLevel = try c.decodeIfPresent(Int.self, forKey: .reviewLevel) ?? 0
        nextReview = try c.decodeIfPresent(Date.self, forKey: .nextReview)
    }
}
