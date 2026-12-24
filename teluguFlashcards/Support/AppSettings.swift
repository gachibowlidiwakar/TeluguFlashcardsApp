import SwiftUI
import Observation

/// Remembers the dark / light choice between launches.
@Observable
final class AppSettings {
    private static let key = "colorSchemeChoice"

    /// nil = follow the iPhone's own setting until the toggle is used.
    private(set) var forcedScheme: ColorScheme?

    init() {
        switch UserDefaults.standard.string(forKey: AppSettings.key) {
        case "dark": forcedScheme = .dark
        case "light": forcedScheme = .light
        default: forcedScheme = nil
        }
    }

    func setDark(_ isDark: Bool) {
        forcedScheme = isDark ? .dark : .light
        UserDefaults.standard.set(isDark ? "dark" : "light", forKey: AppSettings.key)
    }
}
