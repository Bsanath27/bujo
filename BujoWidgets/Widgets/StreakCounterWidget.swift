import WidgetKit
import SwiftUI
import AppIntents

struct StreakCounterWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var showDetails: Bool { entry.configuration.showDetails }
    private var state: StreakWidgetState? { entry.sharedData.streakState }

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                smallView
            case .systemMedium:
                mediumView
            case .systemLarge:
                largeView
            @unknown default:
                smallView
            }
        }
        .environment(\.colorScheme, theme.isDark ? .dark : .light)
        .foregroundStyle(theme.ink)
    }

    private var smallView: some View {
        VStack(spacing: 4) {
            HStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.orange)
                Spacer()
                if showDetails {
                    Text("STREAK")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(.orange)
                }
            }
            
            Spacer()
            
            VStack(spacing: -2) {
                Text("\(state?.currentStreak ?? 42)")
                    .font(.system(size: 38, weight: .light, design: .monospaced))
                if showDetails {
                    Text("DAYS")
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                Text("Top: \(state?.bestStreak ?? 84)d")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
        }
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.orange)
                    Text("STREAK")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(.orange)
                }
                
                Spacer()
                
                Text("\(state?.currentStreak ?? 42) Days")
                    .font(.system(size: 24, weight: .light, design: .monospaced))
                
                if showDetails {
                    Text("\(Int((state?.consistencyRate ?? 0.96) * 100))% Consistency")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Last 28 Days")
                        .font(.system(size: 8, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                    
                    HStack(spacing: 3) {
                        ForEach(0..<4) { col in
                            VStack(spacing: 3) {
                                ForEach(0..<7) { row in
                                    let idx = col * 7 + row
                                    let isDone = state?.history28Days[safe: idx] ?? (idx != 4 && idx != 18)
                                    RoundedRectangle(cornerRadius: 1.5)
                                        .fill(isDone ? Color.orange : theme.ink.opacity(0.1))
                                        .frame(width: 8, height: 8)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.orange)
                    Text("CONSISTENCY PULSE")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(.orange)
                }
                Spacer()
                Text("Phase 3")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(state?.currentStreak ?? 42) Days")
                        .font(.system(size: 28, weight: .light, design: .monospaced))
                    Text("Current Daily Streak")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text("\(state?.bestStreak ?? 84) Days")
                        .font(.system(size: 28, weight: .light, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                    Text("Personal Best")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            if showDetails {
                Divider()
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("90-DAY HISTORY")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                    
                    HStack(spacing: 3) {
                        ForEach(0..<13) { col in
                            VStack(spacing: 3) {
                                ForEach(0..<7) { row in
                                    let index = col * 7 + row
                                    let isDone = state?.history90Days[safe: index] ?? (index % 11 != 0 && index % 17 != 0)
                                    RoundedRectangle(cornerRadius: 1.5)
                                        .fill(isDone ? Color.orange : theme.ink.opacity(0.1))
                                        .frame(width: 8, height: 8)
                                }
                            }
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
}

struct StreakCounterWidget: Widget {
    let kind = "StreakCounter"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: BujoWidgetProvider(
                widgetTitle: "Streak Counter",
                widgetIcon: "flame.fill",
                widgetPhase: "Phase 3",
                widgetSubtitle: "Consistency tracking"
            )
        ) { entry in
            StreakCounterWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("Streak Counter")
        .description("Track your daily consistency streaks")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
