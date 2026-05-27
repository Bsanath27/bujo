import SwiftUI

/// Main app window — dashboard grid.
/// Phase 1: themed shell with placeholder cards for all 9 widgets.
struct DashboardView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            appState.themeTokens.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                BujoDivider()
                widgetGrid
                BujoDivider()
                bottomHints
            }
        }
        .environment(\.themeTokens, appState.themeTokens)
        .preferredColorScheme(appState.currentTheme.isDark ? .dark : .light)
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 3) {
                Text(dateString)
                    .font(BujoType.titleLarge)
                    .foregroundStyle(appState.themeTokens.ink)
                Text("bujo-day  ·  rolls over at \(appState.bujoDayRolloverHour):00")
                    .font(BujoType.caption)
                    .foregroundStyle(appState.themeTokens.inkMute)
            }
            Spacer()
            themePicker
            settingsButton
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, d MMMM yyyy"
        return f.string(from: Date())
    }

    private var themePicker: some View {
        Picker("", selection: Binding(
            get: { appState.currentTheme },
            set: { appState.currentTheme = $0 }
        )) {
            ForEach(Theme.allCases) { t in Text(t.displayName).tag(t) }
        }
        .labelsHidden()
        .frame(width: 130)
        .font(BujoType.label)
    }

    private var settingsButton: some View {
        Button {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        } label: {
            Image(systemName: "gear")
                .foregroundStyle(appState.themeTokens.inkMute)
        }
        .buttonStyle(.plain)
        .help("Settings")
    }

    // MARK: - Widget grid

    private var widgetGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [.init(.flexible()), .init(.flexible()), .init(.flexible())],
                alignment: .leading,
                spacing: 16
            ) {
                ForEach(Self.placeholders, id: \.title) { p in
                    PlaceholderCard(info: p)
                }
            }
            .padding(24)
        }
    }

    // MARK: - Bottom hints

    private var bottomHints: some View {
        HStack {
            Text("⌘⇧B Dashboard  ·  ⌘⇧F Focus  ·  ⌘⇧H Hide all  ·  ⌘⇧P Pomodoro")
                .font(BujoType.caption)
                .foregroundStyle(appState.themeTokens.inkFaint)
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
    }

    // MARK: - Placeholder data

    private static let placeholders: [PlaceholderInfo] = [
        .init(title: "Pomodoro Timer",        icon: "timer",                   phase: "Phase 2"),
        .init(title: "Habit Rings",           icon: "circle.hexagongrid.fill", phase: "Phase 3"),
        .init(title: "Streak Counter",        icon: "flame.fill",              phase: "Phase 3"),
        .init(title: "Germany Tracker",       icon: "building.columns.fill",  phase: "Phase 5"),
        .init(title: "OCR Processor",         icon: "doc.viewfinder.fill",     phase: "Phase 4"),
        .init(title: "Automation Status",     icon: "gearshape.2.fill",        phase: "Phase 4"),
        .init(title: "Inbox Monitor",         icon: "tray.fill",               phase: "Phase 4"),
        .init(title: "Obsidian Pulse",        icon: "note.text.badge.plus",    phase: "Phase 5"),
        .init(title: "Reading Queue",         icon: "books.vertical.fill",     phase: "Phase 5"),
    ]
}

// MARK: - Placeholder card

private struct PlaceholderInfo {
    let title: String
    let icon:  String
    let phase: String
}

private struct PlaceholderCard: View {
    @Environment(\.themeTokens) private var theme
    let info: PlaceholderInfo

    var body: some View {
        BujoCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: info.icon)
                        .font(BujoType.body)
                        .foregroundStyle(theme.inkMute)
                    Spacer()
                    Text(info.phase)
                        .font(BujoType.caption)
                        .foregroundStyle(theme.inkGhost)
                }
                Spacer()
                Text(info.title)
                    .font(BujoType.bodyMed)
                    .foregroundStyle(theme.ink)
                Text("not yet implemented")
                    .font(BujoType.caption)
                    .foregroundStyle(theme.inkFaint)
            }
        }
        .frame(height: 130)
    }
}
