import WidgetKit
import SwiftUI
import AppIntents

struct ProgressRing: View {
    var progress: Double
    var color: Color
    var radius: CGFloat
    var lineWidth: CGFloat = 3.5
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0.0, to: CGFloat(min(progress, 1.0)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: radius * 2, height: radius * 2)
    }
}

struct HabitRingsWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var showDetails: Bool { entry.configuration.showDetails }
    private var state: HabitsWidgetState? { entry.sharedData.habitsState }

    private func parseColor(_ name: String) -> Color {
        switch name {
        case "green": return .green
        case "cyan": return .cyan
        case "purple": return .purple
        case "orange": return .orange
        default: return .gray
        }
    }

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
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "circle.hexagongrid.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.green)
                Spacer()
                if showDetails {
                    Text("\(Int((state?.overallRate ?? 0.68) * 100))%")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.green)
                }
            }
            
            Spacer()
            
            // Concentric Rings in center
            ZStack {
                ProgressRing(progress: state?.habits[safe: 0]?.progress ?? 0.80, color: parseColor(state?.habits[safe: 0]?.colorName ?? "green"), radius: 24)
                ProgressRing(progress: state?.habits[safe: 1]?.progress ?? 0.55, color: parseColor(state?.habits[safe: 1]?.colorName ?? "cyan"), radius: 18)
                ProgressRing(progress: state?.habits[safe: 2]?.progress ?? 0.35, color: parseColor(state?.habits[safe: 2]?.colorName ?? "purple"), radius: 12)
            }
            
            Spacer()
            
            if showDetails {
                let activeCount = state?.habits.count ?? 3
                let completedCount = state?.habits.filter { $0.progress >= 1.0 }.count ?? 1
                Text("Habits: \(completedCount)/\(activeCount)")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
        }
    }

    private var mediumView: some View {
        HStack(spacing: 20) {
            // Concentric Rings Left
            ZStack {
                ProgressRing(progress: state?.habits[safe: 0]?.progress ?? 0.80, color: parseColor(state?.habits[safe: 0]?.colorName ?? "green"), radius: 36, lineWidth: 5)
                ProgressRing(progress: state?.habits[safe: 1]?.progress ?? 0.55, color: parseColor(state?.habits[safe: 1]?.colorName ?? "cyan"), radius: 27, lineWidth: 5)
                ProgressRing(progress: state?.habits[safe: 2]?.progress ?? 0.35, color: parseColor(state?.habits[safe: 2]?.colorName ?? "purple"), radius: 18, lineWidth: 5)
            }
            .frame(width: 80, height: 80)
            
            Spacer()
            
            // Habit List Right
            if showDetails {
                VStack(alignment: .leading, spacing: 6) {
                    Text("HABITS TODAY")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                        .padding(.bottom, 2)
                    
                    if let habits = state?.habits {
                        ForEach(habits.prefix(3), id: \.name) { habit in
                            HStack(spacing: 6) {
                                Circle().fill(parseColor(habit.colorName)).frame(width: 6, height: 6)
                                Text(habit.name)
                                    .font(.system(size: 11, design: .monospaced))
                                Spacer()
                                Text("\(Int(habit.progress * 100))%")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(theme.inkMute)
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
                    Image(systemName: "circle.hexagongrid.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.green)
                    Text("HABIT RINGS")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(.green)
                }
                Spacer()
                Text("Weekly consistency")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
            
            Spacer()
            
            // Grid of Habits with individual mini-rings
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                if let habits = state?.habits {
                    ForEach(habits, id: \.name) { habit in
                        habitRow(name: habit.name, progress: habit.progress, color: parseColor(habit.colorName), streak: habit.streak)
                    }
                }
            }
            
            Spacer()
            
            if showDetails {
                Divider()
                
                HStack {
                    Text("Overall Rate: \(Int((state?.overallRate ?? 0.68) * 100))%")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                    Spacer()
                    Text("\(state?.habits.count ?? 0)/\(state?.habits.count ?? 0) Active")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
        }
    }
    
    private func habitRow(name: String, progress: Double, color: Color, streak: Int) -> some View {
        HStack(spacing: 8) {
            ProgressRing(progress: progress, color: color, radius: 14, lineWidth: 3)
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(theme.ink)
                    .lineLimit(1)
                Text("\(streak)d streak")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
        }
    }
}

struct HabitRingsWidget: Widget {
    let kind = "HabitRings"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: BujoWidgetProvider(
                widgetTitle: "Habit Rings",
                widgetIcon: "circle.hexagongrid.fill",
                widgetPhase: "Phase 3",
                widgetSubtitle: "Daily habit tracking"
            )
        ) { entry in
            HabitRingsWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("Habit Rings")
        .description("Visual daily habit completion rings")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
