import SwiftUI
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "App")

@main
struct BujoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appState = AppState.shared

    var body: some Scene {
        // ── Menu bar icon + left-click popup ──────────────────────────────
        MenuBarExtra {
            MenuBarView()
                .environmentObject(appState)
        } label: {
            MenuBarIconLabel(appState: appState)
        }
        .menuBarExtraStyle(.window)

        // ── Main dashboard window ─────────────────────────────────────────
        Window("Dashboard", id: "dashboard") {
            DashboardView()
                .environmentObject(appState)
                .frame(minWidth: 900, minHeight: 600)
        }
        .defaultSize(width: 1200, height: 800)
        .defaultPosition(.center)

        // ── Settings window ───────────────────────────────────────────────
        Settings {
            SettingsView()
                .environmentObject(appState)
        }
    }
}

// MARK: - Menu bar icon

/// "b." monogram in JetBrains Mono — fills when Pomodoro is running (Phase 2+).
private struct MenuBarIconLabel: View {
    @ObservedObject var appState: AppState
    @ObservedObject var pomodoroManager = PomodoroManager.shared

    var body: some View {
        HStack(spacing: 4) {
            Text("b.")
                .font(.system(size: 14, weight: .medium, design: .monospaced))
            
            if pomodoroManager.isRunning {
                Text(pomodoroManager.timeRemainingString)
                    .font(.system(size: 12, weight: .regular, design: .monospaced))
            }
        }
    }
}

// MARK: - App delegate

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        logger.info("Bujo launched")

        // Set activation policy — accessory = no Dock icon
        NSApp.setActivationPolicy(.accessory)

        // Boot database
        do {
            try DatabaseManager.shared.setup()
        } catch {
            logger.error("Database setup failed: \(error)")
        }

        // Sync rollover hour into DateUtils
        DateUtils.rolloverHour = AppState.shared.bujoDayRolloverHour
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false // menu bar app — keep running when windows close
    }
}
