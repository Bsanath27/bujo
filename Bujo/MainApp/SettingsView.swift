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
            WidgetsTab()
                .tabItem { Label("Widgets",      systemImage: "square.grid.2x2.fill")   }
            WidgetDataTab()
                .tabItem { Label("Widget Data",  systemImage: "square.and.pencil")      }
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
        .frame(width: 620, height: 460)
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

// MARK: - Widgets tab

private struct WidgetsTab: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.themeTokens) private var theme

    private var sortedWidgets: [WidgetConfig] {
        appState.widgetConfigs.sorted { $0.order < $1.order }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Configure visibility, default size, and order for dashboard widgets.")
                .font(BujoType.caption)
                .foregroundStyle(theme.inkMute)
                .padding(.horizontal)
                .padding(.top)

            List {
                ForEach(Array(sortedWidgets.enumerated()), id: \.element.id) { index, widget in
                    HStack(spacing: 10) {
                        Image(systemName: widget.icon)
                            .frame(width: 20)
                            .foregroundStyle(theme.inkMute)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(widget.title)
                                .font(BujoType.bodyMed)
                            Text(widget.phase)
                                .font(BujoType.caption)
                                .foregroundStyle(theme.inkFaint)
                        }

                        Spacer()

                        Toggle("Visible", isOn: Binding(
                            get: { widget.isVisible },
                            set: { newValue in
                                appState.updateWidget(widget.id) { config in
                                    config.isVisible = newValue
                                }
                            }
                        ))
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .help("Show widget on dashboard")

                        Picker("Size", selection: Binding(
                            get: { widget.size },
                            set: { newValue in
                                appState.updateWidget(widget.id) { config in
                                    config.size = newValue
                                }
                            }
                        )) {
                            Text("Compact").tag(WidgetSize.compact)
                            Text("Expanded").tag(WidgetSize.expanded)
                            Text("Fullscreen").tag(WidgetSize.fullscreen)
                        }
                        .frame(width: 120)
                        .labelsHidden()

                        HStack(spacing: 6) {
                            Button {
                                appState.moveWidget(widget.id, by: -1)
                            } label: {
                                Image(systemName: "arrow.up")
                            }
                            .buttonStyle(.bordered)
                            .disabled(index == 0)

                            Button {
                                appState.moveWidget(widget.id, by: 1)
                            } label: {
                                Image(systemName: "arrow.down")
                            }
                            .buttonStyle(.bordered)
                            .disabled(index == sortedWidgets.count - 1)
                        }
                    }
                    .padding(.vertical, 3)
                }
            }
            .listStyle(.inset)
        }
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

// MARK: - Widget Data tab

private struct WidgetDataTab: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.themeTokens) private var theme

    var body: some View {
        ScrollView {
            Form {
                Section("Germany Tracker Milestones") {
                    TextField("PR Target Date (YYYY-MM-DD)", text: $appState.germanyPRDate)
                    TextField("Next Milestone Description", text: $appState.germanyMilestoneText)
                    
                    Toggle("21 Months Employment & Blue Card", isOn: $appState.germanyReqEmployment)
                    Toggle("German Language B1 level", isOn: $appState.germanyReqLanguage)
                    Toggle("Pension Scheme Payments (18/21 months)", isOn: $appState.germanyReqPension)
                    Toggle("Life in Germany Test (Einbürgerungstest)", isOn: $appState.germanyReqLifeInGermany)
                    Toggle("Sufficient Living Space", isOn: $appState.germanyReqLivingSpace)
                }
                
                Section("Streak & Consistency") {
                    Stepper("Current Streak: \(appState.streakCurrent) days", value: $appState.streakCurrent, in: 0...999)
                    Stepper("Best Streak: \(appState.streakBest) days", value: $appState.streakBest, in: 0...999)
                    
                    HStack {
                        Text("Consistency Rate:")
                        Slider(value: $appState.streakConsistency, in: 0...1, step: 0.01)
                        Text("\(Int(appState.streakConsistency * 100))%")
                            .frame(width: 40)
                    }
                }
                
                Section("Reading Queue") {
                    TextField("Current Book Title", text: $appState.readingTitle)
                    Stepper("Current Page: \(appState.readingCurrentPage)", value: $appState.readingCurrentPage, in: 0...appState.readingTotalPages)
                    Stepper("Total Pages: \(appState.readingTotalPages)", value: $appState.readingTotalPages, in: 1...2000)
                    TextField("Velocity / Estimation text", text: $appState.readingDaysLeftStr)
                }
                
                Section("Inbox Triage") {
                    Stepper("Unresolved Items: \(appState.inboxPendingCount)", value: $appState.inboxPendingCount, in: 0...100)
                    TextField("Last Sync Status Text", text: $appState.inboxLastSyncStr)
                }
                
                Section("Obsidian Knowledge Vault") {
                    Stepper("Total Note Count: \(appState.obsidianTotalNotes)", value: $appState.obsidianTotalNotes, in: 0...100000)
                    Stepper("Notes Created This Week: \(appState.obsidianCreatedThisWeek)", value: $appState.obsidianCreatedThisWeek, in: 0...500)
                }
                
                Section("OCR Scanner status") {
                    Picker("OCR Active Status", selection: $appState.ocrStatus) {
                        Text("ACTIVE").tag("ACTIVE")
                        Text("IDLE").tag("IDLE")
                    }
                    .pickerStyle(.segmented)
                    
                    Stepper("Queue File Count: \(appState.ocrQueueCount)", value: $appState.ocrQueueCount, in: 0...20)
                    TextField("Current Scanning File", text: $appState.ocrCurrentFile)
                    HStack {
                        Text("Processing Progress:")
                        Slider(value: $appState.ocrProgress, in: 0...1, step: 0.01)
                        Text("\(Int(appState.ocrProgress * 100))%")
                    }
                    Stepper("Words Extracted: \(appState.ocrWordCount)", value: $appState.ocrWordCount, in: 0...50000)
                    TextField("Confidence Rate", text: $appState.ocrConfidence)
                    TextField("Syncing details text", text: $appState.ocrSyncStatus)
                }
                
                Section("Automation script console") {
                    TextField("Cron Daemon Status Text", text: $appState.automationStatusText)
                    TextField("Last Run Timestamp Text", text: $appState.automationLastRunStr)
                    TextField("Nominal System Status Text", text: $appState.automationSystemStatus)
                    Toggle("Nominal Health Check OK", isOn: $appState.automationIsNominal)
                    Stepper("Active Script Jobs Running: \(appState.automationActiveJobsCount)", value: $appState.automationActiveJobsCount, in: 0...100)
                    TextField("Script Success Rate", text: $appState.automationSuccessRate)
                    TextField("Next Run Schedule", text: $appState.automationNextRunStr)
                }
            }
            .formStyle(.grouped)
            .padding(.bottom, 20)
        }
    }
}
