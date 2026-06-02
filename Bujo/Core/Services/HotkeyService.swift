import Foundation
import KeyboardShortcuts
import AppKit
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "HotkeyService")

// MARK: - Shortcut names

extension KeyboardShortcuts.Name {
    /// ⌘⇧P — toggle Pomodoro start / pause.
    static let togglePomodoro = Self("togglePomodoro",
        default: .init(.p, modifiers: [.command, .shift]))

    /// ⌘⇧F — toggle Focus Mode fullscreen overlay.
    static let toggleFocus = Self("toggleFocus",
        default: .init(.f, modifiers: [.command, .shift]))

    /// ⌘⇧B — bring Dashboard window to front.
    static let openDashboard = Self("openDashboard",
        default: .init(.b, modifiers: [.command, .shift]))

    /// ⌘⇧H — hide all Bujo windows.
    static let hideAll = Self("hideAll",
        default: .init(.h, modifiers: [.command, .shift]))
}

// MARK: - HotkeyService

/// Registers global keyboard shortcuts using `KeyboardShortcuts`.
/// Call `setup(vm:)` once during app launch.
@MainActor
final class HotkeyService {

    static let shared = HotkeyService()
    private init() {}

    func setup(vm: PomodoroTimerViewModel) {
        KeyboardShortcuts.onKeyUp(for: .togglePomodoro) {
            Task { @MainActor in
                vm.toggleStartPause()
                logger.debug("Hotkey: togglePomodoro → isRunning=\(vm.isRunning)")
            }
        }

        KeyboardShortcuts.onKeyUp(for: .toggleFocus) {
            Task { @MainActor in
                vm.showFocusMode.toggle()
                logger.debug("Hotkey: toggleFocus → \(vm.showFocusMode)")
            }
        }

        KeyboardShortcuts.onKeyUp(for: .openDashboard) {
            Task { @MainActor in
                Self.activateDashboard()
            }
        }

        KeyboardShortcuts.onKeyUp(for: .hideAll) {
            Task { @MainActor in
                NSApp.windows.forEach { $0.orderOut(nil) }
                logger.debug("Hotkey: hideAll")
            }
        }

        logger.info("HotkeyService registered 4 shortcuts")
    }

    // MARK: - Helpers

    private static func activateDashboard() {
        NSApp.activate(ignoringOtherApps: true)
        if let win = NSApp.windows.first(where: { $0.title == "Dashboard" }) {
            win.makeKeyAndOrderFront(nil)
        } else {
            // Post to open the dashboard window via scene
            NSApp.sendAction(
                Selector(("openDashboard:")),
                to: nil,
                from: nil
            )
        }
    }
}
