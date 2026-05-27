import SwiftUI

/// Settings panel — all preference tabs.
/// Phase 1: General + Appearance are functional; other tabs are stubs.
struct SettingsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView {
            GeneralTab()
                .tabItem { Label("General",      systemImage: "gear")                   }
            AppearanceTab()
                .tabItem { Label("Appearance",   systemImage: "paintbrush.fill")        }
            StubTab(message: "Widget visibility and per-widget settings — Phase 2+")
                .tabItem { Label("Widgets",      systemImage: "square.grid.2x2.fill")   }
            StubTab(message: "File path configuration — Phase 4")
                .tabItem { Label("Data Sources", systemImage: "folder.fill")            }
            StubTab(message: "Keyboard shortcuts — Phase 2")
                .tabItem { Label("Hotkeys",      systemImage: "keyboard.fill")          }
            StubTab(message: "Script paths and triggers — Phase 4")
                .tabItem { Label("Scripts",      systemImage: "terminal.fill")          }
            StubTab(message: "Backup and restore — Phase 6")
                .tabItem { Label("Backup",       systemImage: "arrow.clockwise.icloud.fill") }
            AboutTab()
                .tabItem { Label("About",        systemImage: "info.circle.fill")       }
        }
        .frame(width: 580, height: 420)
        .environmentObject(appState)
        .environment(\.themeTokens, appState.themeTokens)
    }
}

// MARK: - General tab

private struct GeneralTab: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Form {
            Section("Behaviour") {
                Toggle("Launch at login", isOn: $appState.launchAtLogin)
                Toggle("Show in Dock", isOn: Binding(
                    get: { appState.showInDock },
                    set: { appState.showInDock = $0; appState.applyDockVisibility() }
                ))
            }
            Section("Bujo Day") {
                Stepper(
                    "Rolls over at \(appState.bujoDayRolloverHour):00",
                    value: $appState.bujoDayRolloverHour,
                    in: 0...11
                )
                Text("A 'bujo-day' starts at the rollover hour. Habits logged before \(appState.bujoDayRolloverHour):00 count toward the previous day.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

// MARK: - Appearance tab

private struct AppearanceTab: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Form {
            Section("Theme") {
                Picker("", selection: Binding(
                    get: { appState.currentTheme },
                    set: { appState.currentTheme = $0 }
                )) {
                    ForEach(Theme.allCases) { t in Text(t.displayName).tag(t) }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
            }
            Section("Preview") {
                themeSwatches
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private var themeSwatches: some View {
        HStack(spacing: 8) {
            ForEach(Theme.allCases) { theme in
                let tok = theme.tokens
                let selected = appState.currentTheme == theme
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(tok.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(selected ? tok.ink : tok.hair,
                                        lineWidth: selected ? 1.5 : 0.5)
                        )
                        .overlay(
                            Text("b.")
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundStyle(tok.ink)
                        )
                        .frame(width: 52, height: 36)
                        .onTapGesture { appState.currentTheme = theme }
                    Text(theme.displayName)
                        .font(.system(size: 9))
                        .foregroundStyle(selected ? .primary : .secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - About tab

private struct AboutTab: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("bujo.")
                .font(BujoType.displayMed)
                .foregroundStyle(appState.themeTokens.ink)
            Text("personal research notebook companion")
                .font(BujoType.body)
                .foregroundStyle(appState.themeTokens.inkMute)
            Text("v0.1.0  ·  Phase 1 Foundation")
                .font(BujoType.caption)
                .foregroundStyle(appState.themeTokens.inkFaint)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Stub tab

private struct StubTab: View {
    let message: String
    var body: some View {
        VStack {
            Spacer()
            Text(message)
                .font(BujoType.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding()
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
