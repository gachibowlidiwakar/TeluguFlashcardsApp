import Foundation

// MARK: - JSON models (match the structure of the four word files)

struct Word: Codable, Identifiable, Hashable {
    let id: String
    let word: String
    let partOfSpeech: String
    let meaning: String
    let sentence: String

    enum CodingKeys: String, CodingKey {
        case id, word, meaning, sentence
        case partOfSpeech = "part_of_speech_te"
    }
}

struct DeckSetInfo: Codable {
    let id: String
    let nameTe: String
    let wordIds: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case nameTe = "name_te"
        case wordIds = "word_ids"
    }
}

struct CategoryInfo: Codable {
    let id: String
    let nameTe: String
    let sets: [DeckSetInfo]

    enum CodingKeys: String, CodingKey {
        case id
        case nameTe = "name_te"
        case sets
    }
}

struct TierFile: Codable {
    let category: CategoryInfo
    let words: [Word]
}

// MARK: - Runtime models used by the UI

struct Deck: Identifiable, Hashable {
    let id: String
    let name: String
    let words: [Word]

    static func == (lhs: Deck, rhs: Deck) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct DeckGroup: Identifiable {
    let id: String
    let name: String
    let decks: [Deck]
}
