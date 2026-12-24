import Foundation
import Observation

struct Gloss: Codable, Hashable { let word, meaning: String }

struct Poem: Codable, Identifiable, Hashable {
    let id, section, level, author, work, text, bhavam: String
    let books, wordIds: [String]
    let glosses: [Gloss]
}

private struct JourneyData: Codable {
    var avatar: String?
    var assigned: [String: String] = [:]   // section id -> poem id
    var medals: [String: Date] = [:]       // poem id -> date earned
    var attempts: [String: Int] = [:]
}

@Observable
final class JourneyStore {
    static let avatars = ["🧘", "🚶", "🧗", "🪕"]
    private(set) var poems: [Poem] = []    // one per section, in section order
    private(set) var allPoems: [Poem] = []
    private var data = JourneyData()
    private let url = URL.applicationSupportDirectory.appending(path: "journey_v1.json")

    var avatar: String? {
        get { data.avatar }
        set { data.avatar = newValue; save() }
    }

    func load(sections: [String]) throws {
        guard let file = Bundle.main.url(forResource: "milestone_poems", withExtension: "json") else {
            throw WordRepositoryError.missingFile("milestone_poems")
        }
        allPoems = try JSONDecoder().decode([Poem].self, from: Data(contentsOf: file))
        if let saved = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(JourneyData.self, from: saved) {
            data = decoded
        }
        // Each user gets a random poem per section, and keeps it.
        poems = sections.compactMap { section in
            let pool = allPoems.filter { $0.section == section }
            let poem = pool.first { $0.id == data.assigned[section] } ?? pool.randomElement()
            data.assigned[section] = poem?.id
            return poem
        }
        save()
    }

    /// If one set holds every poem word, finishing that set is enough; otherwise the whole section.
    func isUnlocked(_ poem: Poem, groups: [DeckGroup], store: ProgressStore) -> Bool {
        if data.medals[poem.id] != nil { return true }
        guard let group = groups.first(where: { $0.id == poem.section }) else { return false }
        let needed = Set(poem.wordIds)
        let single = group.decks.first { needed.isSubset(of: $0.words.map(\.id)) }
        let words = single?.words ?? group.decks.flatMap(\.words)
        return words.allSatisfy { store.progress(for: $0.id).queue == .mastered }
    }

    func earned(_ poem: Poem) -> Date? { data.medals[poem.id] }
    var earnedPoems: [Poem] { allPoems.filter { data.medals[$0.id] != nil } }

    func grade(_ poem: Poem, knows: Bool) {
        data.attempts[poem.id, default: 0] += 1
        if knows && data.medals[poem.id] == nil { data.medals[poem.id] = .now }
        save()
    }

    private func save() {
        try? FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
        try? JSONEncoder().encode(data).write(to: url, options: .atomic)
    }
}
