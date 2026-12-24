import Foundation
import Observation

private struct ProgressFile: Codable {
    var version: Int
    var cards: [String: CardProgress]
}

/// Keeps every card's progress and saves it to a JSON file in Application Support.
@Observable
final class ProgressStore {
    private(set) var cards: [String: CardProgress] = [:]
    private let fileURL: URL

    init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? ProgressStore.defaultURL()
        load()
    }

    // MARK: Reading

    /// A card never answered has no queue (no tag).
    func progress(for id: String) -> CardProgress {
        cards[id] ?? CardProgress()
    }

    /// Cards never answered are counted as "unseen". The four numbers add up to the deck size.
    func counts(for deck: Deck) -> (mastered: Int, learning: Int, novice: Int, unseen: Int) {
        var mastered = 0
        var learning = 0
        var novice = 0
        for word in deck.words {
            switch cards[word.id]?.queue {
            case .mastered?: mastered += 1
            case .learning?: learning += 1
            case .novice?: novice += 1
            case nil: break
            }
        }
        return (mastered, learning, novice, deck.words.count - mastered - learning - novice)
    }

    // MARK: Writing

    func set(_ progress: CardProgress, for id: String) {
        cards[id] = progress
    }

    func reset(ids: [String]) {
        for id in ids { cards.removeValue(forKey: id) }
        save()
    }

    func save() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(ProgressFile(version: 2, cards: cards))
            try data.write(to: fileURL, options: .atomic)
        } catch {
            #if DEBUG
            print("Could not save progress: \(error)")
            #endif
        }
    }

    // MARK: Private

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            cards = try decoder.decode(ProgressFile.self, from: data).cards
        } catch {
            // Corrupt file: keep a copy and start fresh instead of crashing.
            let stamp = Int(Date().timeIntervalSince1970)
            let backup = fileURL.deletingLastPathComponent()
                .appendingPathComponent("progress_v1.corrupt-\(stamp).json")
            try? FileManager.default.moveItem(at: fileURL, to: backup)
            cards = [:]
        }
    }

    private static func defaultURL() -> URL {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory,
                                                 in: .userDomainMask,
                                                 appropriateFor: nil,
                                                 create: true))
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("progress_v1.json")
    }
}
