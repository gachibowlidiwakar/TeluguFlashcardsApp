import Foundation

enum TeluguNumerals {
    /// Set to false to show 27/45 instead of ౨౭/౪౫.
    static let useTeluguDigits = false

    private static let digits = ["౦", "౧", "౨", "౩", "౪", "౫", "౬", "౭", "౮", "౯"]

    static func string(_ number: Int) -> String {
        guard useTeluguDigits else { return String(number) }
        return String(number)
            .compactMap { $0.wholeNumberValue }
            .map { digits[$0] }
            .joined()
    }
}
