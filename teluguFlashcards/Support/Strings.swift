import Foundation

/// Every piece of UI text. Only the flashcard words, meanings and sentences stay in Telugu.
enum Strings {
    static let appTitle = "Telugu Poetic Words"
    static let darkMode = "Dark mode"
    static let back = "Back"
    static let flashcardDecks = "Flashcard decks"
    static let flipHint = "Tap the card to flip"

    static let know = "Yes, I know this"
    static let dontKnow = "No, I don't know this"

    // Badge on the card front
    static let queueNovice = "Novice"
    static let queueLearning = "Learning"
    static let queueMastered = "Mastered"

    // Progress bars under the card
    static let barNovice = "Novice"
    static let barLearning = "Learning"
    static let barMastered = "Mastered"
    static let unseen = "Not yet seen"

    static let completedTitle = "Congratulations!"
    static let completedMessage = "You have mastered every word in this set."
    static let goHome = "Back to Home"

    static let allMasteredTitle = "This set is already complete"
    static let allMasteredMessage = "All words are mastered. Start again, or review them once more?"
    static let restart = "Start again"
    static let review = "Review"

    static let resetDeck = "Reset this set's progress"
    static let resetTitle = "Reset progress?"
    static let resetMessage = "All progress in this set will be erased."
    static let delete = "Reset"
    static let cancel = "Cancel"

    static let errorTitle = "Couldn't load the word lists"
    static let errorHint = "Check that the four JSON files are added to the app target."

    static let cardAccessibilityHint = "Double-tap to flip"
}
