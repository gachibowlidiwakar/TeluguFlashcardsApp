import Foundation
import Observation

@Observable
final class AppModel {
    let store = ProgressStore()
    let settings = AppSettings()
    let journey = JourneyStore()
    private(set) var groups: [DeckGroup] = []
    private(set) var loadError: String?

    init() {
        do {
            groups = try WordRepository.load()
            try journey.load(sections: groups.map(\.id))
        } catch {
            loadError = error.localizedDescription
        }
    }
}
