import SwiftUI
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "ThemeService")

/// Lightweight facade for theme state — use when you need theme access
/// outside of SwiftUI view hierarchy (e.g., AppKit interop).
final class ThemeService {
    static let shared = ThemeService()
    private init() {}

    var currentTheme: Theme {
        get { Theme(rawValue: UserDefaults.standard.string(forKey: "theme") ?? "") ?? .paper }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: "theme")
            logger.debug("ThemeService → \(newValue.displayName)")
        }
    }

    var tokens: ThemeTokens { currentTheme.tokens }
}
