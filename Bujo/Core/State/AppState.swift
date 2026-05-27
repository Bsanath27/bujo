import Foundation
import SwiftUI
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "AppState")

/// Single source of truth for all application state.
/// Owned by `BujoApp`, injected via `.environmentObject(_:)`.
@MainActor
final class AppState: ObservableObject {

    static let shared = AppState()

    // MARK: - Theme

    @AppStorage("theme") var themeRawValue: String = Theme.paper.rawValue

    var currentTheme: Theme {
        get { Theme(rawValue: themeRawValue) ?? .paper }
        set {
            themeRawValue = newValue.rawValue
            objectWillChange.send()
            logger.debug("Theme → \(newValue.displayName)")
        }
    }

    var themeTokens: ThemeTokens { currentTheme.tokens }

    // MARK: - General preferences

    @AppStorage("bujoDayRolloverHour") var bujoDayRolloverHour: Int = 6 {
        didSet { DateUtils.rolloverHour = bujoDayRolloverHour }
    }
    @AppStorage("showInDock")    var showInDock:    Bool = false
    @AppStorage("launchAtLogin") var launchAtLogin: Bool = false

    // MARK: - Init

    private init() {
        logger.info("AppState ready — theme: \(self.themeRawValue)")
    }

    // MARK: - Actions

    /// Toggle Dock icon visibility at runtime.
    func applyDockVisibility() {
        NSApp.setActivationPolicy(showInDock ? .regular : .accessory)
    }
}
