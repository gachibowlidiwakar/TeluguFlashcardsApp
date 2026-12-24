import Foundation

enum WordRepositoryError: LocalizedError {
    case missingFile(String)
    case unreadable(String, String)
    case unknownWord(file: String, id: String)
    case duplicateID(String)

    var errorDescription: String? {
        switch self {
        case .missingFile(let name):
            return "\(name).json"
        case .unreadable(let name, let reason):
            return "\(name).json – \(reason)"
        case .unknownWord(let file, let id):
            return "\(file).json – \(id)"
        case .duplicateID(let id):
            return "ID: \(id)"
        }
    }
}

enum WordRepository {
    /// Order here is the order of the categories on the home screen.
    static let tierFiles = [
        "rare_kadali_pakam_200",
        "elite_narikela_pakam_100",
        "superelite_atyutkrishtam_200",
        "paramotkrishta_toughest_100"
    ]

    static func load(bundle: Bundle = .main) throws -> [DeckGroup] {
        var seenIDs = Set<String>()
        var groups: [DeckGroup] = []

        for name in tierFiles {
            guard let url = bundle.url(forResource: name, withExtension: "json") else {
                throw WordRepositoryError.missingFile(name)
            }

            let tier: TierFile
            do {
                let data = try Data(contentsOf: url)
                tier = try JSONDecoder().decode(TierFile.self, from: data)
            } catch {
                throw WordRepositoryError.unreadable(name, error.localizedDescription)
            }

            var byID: [String: Word] = [:]
            for word in tier.words {
                if !seenIDs.insert(word.id).inserted {
                    throw WordRepositoryError.duplicateID(word.id)
                }
                byID[word.id] = word
            }

            var decks: [Deck] = []
            for set in tier.category.sets {
                var words: [Word] = []
                for wordID in set.wordIds {
                    guard let word = byID[wordID] else {
                        throw WordRepositoryError.unknownWord(file: name, id: wordID)
                    }
                    words.append(word)
                }
                decks.append(Deck(id: set.id, name: set.nameTe, words: words))
            }
            groups.append(DeckGroup(id: tier.category.id, name: tier.category.nameTe, decks: decks))
        }
        return groups
    }
}
