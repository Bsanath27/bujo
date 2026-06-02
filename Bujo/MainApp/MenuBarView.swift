import SwiftUI
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "MenuBar")

/// Left-click dropdown panel that slides from the menu bar icon.
struct MenuBarView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            BujoDivider()
            
            // New Pomodoro UI
            HStack {
                Spacer()
                PomodoroMenuBarView()
                Spacer()
            }
            
            BujoDivider()
            quickStats
            BujoDivider()
            actions
        }
        .frame(width: 280)
        .background(appState.themeTokens.surface)
        .environment(\.themeTokens, appState.themeTokens)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("bujo.")
                    .font(BujoType.titleLarge)
                    .foregroundStyle(appState.themeTokens.ink)
                Text(todayLabel)
                    .font(BujoType.caption)
                    .foregroundStyle(appState.themeTokens.inkMute)
            }
            Spacer()
            themeToggle
        }
        .padding(16)
    }

    private var todayLabel: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, d MMM"
        return f.string(from: Date()).lowercased()
    }

    // MARK: - Quick stats (Phase 2+ will populate with real data)

    private var quickStats: some View {
        VStack(alignment: .leading, spacing: 6) {
            StatRow(icon: "timer",               label: "Pomodoro", value: "—")
            StatRow(icon: "circle.hexagongrid",  label: "Habits",   value: "—")
            StatRow(icon: "tray",                label: "Inbox",    value: "—")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .environment(\.themeTokens, appState.themeTokens)
    }

    // MARK: - Actions

    private var actions: some View {
        VStack(spacing: 0) {
            ActionButton(label: "Open Dashboard", icon: "square.grid.2x2") {
                openWindow(id: "dashboard")
                logger.info("Dashboard opened from menu bar")
            }
            ActionButton(label: "Focus Mode", icon: "moon.fill") {
                // Phase 2: trigger fullscreen Pomodoro
            }
            BujoDivider()
            ActionButton(label: "Settings", icon: "gear") {
                openWindow(id: "settings")
            }
            ActionButton(label: "Quit Bujo", icon: "power") {
                NSApplication.shared.terminate(nil)
            }
        }
        .environment(\.themeTokens, appState.themeTokens)
    }

    // MARK: - Theme toggle

    private var themeToggle: some View {
        Button {
            let all = Theme.allCases
            let idx = all.firstIndex(of: appState.currentTheme) ?? 0
            appState.currentTheme = all[(idx + 1) % all.count]
        } label: {
            Image(systemName: appState.currentTheme.isDark ? "sun.max" : "moon.fill")
                .font(.caption)
                .foregroundStyle(appState.themeTokens.inkMute)
        }
        .buttonStyle(.plain)
        .help("Cycle theme (" + appState.currentTheme.displayName + ")")
    }
}

// MARK: - Subcomponents

private struct StatRow: View {
    @Environment(\.themeTokens) private var theme
    let icon: String, label: String, value: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .frame(width: 14)
                .font(BujoType.caption)
                .foregroundStyle(theme.inkMute)
            Text(label)
                .font(BujoType.label)
                .foregroundStyle(theme.inkMute)
            Spacer()
            Text(value)
                .font(BujoType.label)
                .foregroundStyle(theme.ink)
                .monospacedDigit()
        }
    }
}

private struct ActionButton: View {
    @Environment(\.themeTokens) private var theme
    @State private var isHovering = false

    let label: String, icon: String, action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .frame(width: 14)
                    .font(BujoType.label)
                    .foregroundStyle(theme.inkMute)
                Text(label)
                    .font(BujoType.label)
                    .foregroundStyle(theme.ink)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .background(isHovering ? theme.shade : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }
}
