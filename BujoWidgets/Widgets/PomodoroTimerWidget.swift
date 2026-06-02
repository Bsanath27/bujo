import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Live Timeline Provider
//
// The Pomodoro widget needs its own provider (separate from the generic
// 8-widget provider) so it can render a *live* countdown. When the timer is
// running we emit a stepped timeline — one entry every 30s until `endDate` —
// which advances the progress ring. The countdown number itself updates every
// second on its own via `Text(timerInterval:)`, so the steps only drive the ring.

struct PomodoroWidgetProvider: AppIntentTimelineProvider {
    typealias Entry = BujoWidgetEntry
    typealias Intent = BujoWidgetConfigurationIntent

    private func makeEntry(date: Date, configuration: BujoWidgetConfigurationIntent, data: SharedWidgetData) -> BujoWidgetEntry {
        BujoWidgetEntry(
            date: date,
            widgetTitle: "Pomodoro Timer",
            widgetIcon: "timer",
            widgetPhase: "Phase 2",
            widgetSubtitle: "Focus sessions & breaks",
            configuration: configuration,
            sharedData: data
        )
    }

    func placeholder(in context: Context) -> BujoWidgetEntry {
        makeEntry(date: .now, configuration: BujoWidgetConfigurationIntent(), data: SharedWidgetData.load())
    }

    func snapshot(for configuration: BujoWidgetConfigurationIntent, in context: Context) async -> BujoWidgetEntry {
        makeEntry(date: .now, configuration: configuration, data: SharedWidgetData.load())
    }

    func timeline(for configuration: BujoWidgetConfigurationIntent, in context: Context) async -> Timeline<BujoWidgetEntry> {
        let data = SharedWidgetData.load()
        let now = Date()

        // Paused / idle / finished → one static entry, lazy hourly refresh.
        guard let state = data.pomodoroState,
              state.isRunning,
              let end = state.endDate,
              end > now else {
            let entry = makeEntry(date: now, configuration: configuration, data: data)
            return Timeline(entries: [entry], policy: .after(now.addingTimeInterval(3600)))
        }

        // Running → step the ring every 30s until the timer ends.
        var entries: [BujoWidgetEntry] = []
        let step: TimeInterval = 30
        var t = now
        while t < end {
            entries.append(makeEntry(date: t, configuration: configuration, data: data))
            t = t.addingTimeInterval(step)
        }
        entries.append(makeEntry(date: end, configuration: configuration, data: data))
        return Timeline(entries: entries, policy: .atEnd)
    }
}

// MARK: - View

struct PomodoroTimerWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var state: PomodoroWidgetState? { entry.sharedData.pomodoroState }

    // MARK: Derived visual state

    private var isBreak: Bool { state?.isBreak ?? false }
    private var accent: Color { isBreak ? .teal : .orange }
    private var ringColors: [Color] {
        isBreak ? [.teal, .mint, .teal] : [.orange, .red, .orange]
    }

    private var phaseLabel: String {
        switch state?.phase {
        case "shortBreak": return "BREAK"
        case "longBreak":  return "LONG BREAK"
        case "idle":       return "READY"
        default:           return "FOCUS"
        }
    }

    /// Progress for *this* timeline entry — derived from how far `entry.date`
    /// sits between the block start and `endDate`, so the ring advances per step.
    private var ringProgress: Double {
        guard let state else { return 0 }
        if state.isRunning, let end = state.endDate, state.initialDuration > 0 {
            let remaining = max(0, end.timeIntervalSince(entry.date))
            return min(1, max(0, 1 - remaining / state.initialDuration))
        }
        return min(1, max(0, state.progress))
    }

    private var isLive: Bool {
        guard let state, state.isRunning, let end = state.endDate else { return false }
        return end > entry.date
    }

    var body: some View {
        Group {
            switch family {
            case .systemSmall:  smallView
            case .systemMedium: mediumView
            case .systemLarge:  largeView
            @unknown default:   smallView
            }
        }
        .environment(\.colorScheme, theme.isDark ? .dark : .light)
        .foregroundStyle(theme.ink)
    }

    // MARK: Shared building blocks

    /// Live-updating countdown, or a static value when paused/idle.
    @ViewBuilder
    private func timeText(size: CGFloat) -> some View {
        Group {
            if isLive, let end = state?.endDate {
                Text(timerInterval: entry.date...end, countsDown: true, showsHours: false)
                    .multilineTextAlignment(.center)
            } else {
                Text(state?.timeRemainingStr ?? "25:00")
            }
        }
        .font(.system(size: size, weight: .bold, design: .rounded))
        .monospacedDigit()
    }

    private func sessionDots() -> some View {
        HStack(spacing: 4) {
            ForEach(0..<max(1, state?.totalSessions ?? 4), id: \.self) { i in
                Circle()
                    .fill(i < (state?.currentSession ?? 1) ? accent : theme.ink.opacity(0.18))
                    .frame(width: 5, height: 5)
            }
        }
    }

    private func ring(lineWidth: CGFloat) -> some View {
        ZStack {
            Circle()
                .stroke(theme.ink.opacity(0.08), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(
                    AngularGradient(gradient: Gradient(colors: ringColors), center: .center),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: accent.opacity(0.35), radius: 3)
        }
    }

    private func playPauseButton(diameter: CGFloat) -> some View {
        Button(intent: TogglePomodoroIntent()) {
            ZStack {
                Circle()
                    .fill((state?.isRunning ?? false) ? accent.opacity(0.18) : accent)
                    .frame(width: diameter, height: diameter)
                Image(systemName: (state?.isRunning ?? false) ? "pause.fill" : "play.fill")
                    .font(.system(size: diameter * 0.42, weight: .bold))
                    .foregroundStyle((state?.isRunning ?? false) ? accent : .white)
            }
        }
        .buttonStyle(.plain)
    }

    private func setChip(_ minutes: Int, compact: Bool = false) -> some View {
        Button(intent: SetTimerIntent(minutes: minutes)) {
            Text(compact ? "\(minutes)" : "\(minutes)m")
                .font(.system(size: compact ? 10 : 11, weight: .bold, design: .monospaced))
                .foregroundStyle(theme.inkMute)
                .padding(.horizontal, compact ? 6 : 8)
                .padding(.vertical, compact ? 3 : 4)
                .background(theme.ink.opacity(0.07))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: Small

    private var smallView: some View {
        ZStack {
            ring(lineWidth: 7)
                .padding(10)

            VStack(spacing: 3) {
                Text(phaseLabel)
                    .font(.system(size: 9, weight: .heavy, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(accent)

                timeText(size: 22)

                sessionDots()

                playPauseButton(diameter: 30)
                    .padding(.top, 1)
            }
        }
        .overlay(alignment: .bottom) {
            HStack(spacing: 5) {
                setChip(25, compact: true)
                setChip(50, compact: true)
            }
            .padding(.bottom, 2)
        }
    }

    // MARK: Medium

    private var mediumView: some View {
        HStack(spacing: 18) {
            ZStack {
                ring(lineWidth: 8)
                VStack(spacing: 3) {
                    Text(phaseLabel)
                        .font(.system(size: 9, weight: .heavy, design: .monospaced))
                        .tracking(1)
                        .foregroundStyle(accent)
                    timeText(size: 26)
                    sessionDots()
                }
            }
            .frame(width: 112, height: 112)
            .padding(.leading, 8)

            VStack(alignment: .leading, spacing: 8) {
                Text(state?.subtitle ?? "Deep Work Block")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundStyle(accent)
                    .lineLimit(2)

                Text("Session \(state?.currentSession ?? 1) / \(state?.totalSessions ?? 4)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.inkMute)

                Spacer()

                HStack(spacing: 6) {
                    setChip(15)
                    setChip(25)
                    setChip(50)
                }

                HStack(spacing: 14) {
                    Button(intent: ResetPomodoroIntent()) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(theme.inkMute)
                    }
                    .buttonStyle(.plain)

                    playPauseButton(diameter: 38)
                }
            }
            .padding(.vertical, 14)
            .padding(.trailing, 14)
        }
    }

    // MARK: Large

    private var largeView: some View {
        VStack(spacing: 18) {
            Text(phaseLabel)
                .font(.system(size: 12, weight: .heavy, design: .monospaced))
                .tracking(2)
                .foregroundStyle(accent)

            ZStack {
                ring(lineWidth: 12)
                VStack(spacing: 6) {
                    timeText(size: 52)
                    sessionDots()
                }
            }
            .frame(width: 190, height: 190)

            Text(state?.subtitle ?? "Deep Work Block")
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundStyle(theme.inkMute)

            HStack(spacing: 8) {
                setChip(15)
                setChip(25)
                setChip(50)
            }

            HStack(spacing: 20) {
                Button(intent: ResetPomodoroIntent()) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(theme.inkMute)
                }
                .buttonStyle(.plain)

                playPauseButton(diameter: 52)
            }
        }
        .padding(20)
    }
}

// MARK: - Widget

struct PomodoroTimerWidget: Widget {
    let kind = "PomodoroTimer"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: PomodoroWidgetProvider()
        ) { entry in
            PomodoroTimerWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("Pomodoro Timer")
        .description("Track focus sessions and break intervals")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
