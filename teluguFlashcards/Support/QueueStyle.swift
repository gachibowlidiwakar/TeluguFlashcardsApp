import SwiftUI

extension Queue {
    var color: Color {
        switch self {
        case .novice: return .red
        case .learning: return .orange
        case .mastered: return .green
        }
    }

    var badgeTitle: String {
        switch self {
        case .novice: return Strings.queueNovice
        case .learning: return Strings.queueLearning
        case .mastered: return Strings.queueMastered
        }
    }

    var barTitle: String {
        switch self {
        case .novice: return Strings.barNovice
        case .learning: return Strings.barLearning
        case .mastered: return Strings.barMastered
        }
    }
}
