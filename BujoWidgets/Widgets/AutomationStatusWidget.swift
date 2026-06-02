import WidgetKit
import SwiftUI
import AppIntents

struct AutomationStatusWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var showDetails: Bool { entry.configuration.showDetails }
    private var state: AutomationWidgetState? { entry.sharedData.automationState }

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
        VStack(spacing: 6) {
            HStack {
                Image(systemName: "gearshape.2.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.cyan)
                Spacer()
                if showDetails {
                    Text("RUNNER")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(.cyan)
                }
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(state?.statusText ?? "CRON: OK")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                if showDetails {
                    Text(state?.lastRunStr ?? "Last run: 4m ago")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                HStack(spacing: 4) {
                    Circle().fill((state?.isSystemNominal ?? true) ? Color.green : Color.red).frame(width: 6, height: 6)
                    Text(state?.systemStatus ?? "All systems nominal")
                        .font(.system(size: 8, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
        }
    }

    private var mediumView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "gearshape.2.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(.cyan)
                Text("CONSOLE MONITOR")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(.cyan)
                Spacer()
                if showDetails {
                    Text("\(state?.activeJobsCount ?? 12) Jobs Active")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            // Console Terminal View
            if showDetails {
                VStack(alignment: .leading, spacing: 3) {
                    if let lines = state?.consoleLines {
                        ForEach(lines, id: \.text) { line in
                            consoleLine(text: line.text, isCmd: line.isCmd)
                        }
                    }
                }
                .padding(6)
                .background(theme.ink.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 4))
            }
            
            Spacer()
            
            if showDetails {
                HStack {
                    Text("Success Rate: \(state?.successRate ?? "100%")")
                        .font(.system(size: 8, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                    Spacer()
                    Text(state?.nextRunStr ?? "Next run: 14:00")
                        .font(.system(size: 8, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "gearshape.2.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.cyan)
                    Text("AUTOMATION DASHBOARD")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.cyan)
                }
                Spacer()
                Text("Phase 4")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Cron Runner Status")
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                    if showDetails {
                        Text("Active process execution logs")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(theme.inkMute)
                    }
                }
                Spacer()
                HStack(spacing: 6) {
                    Circle().fill((state?.isSystemNominal ?? true) ? Color.green : Color.red).frame(width: 8, height: 8)
                    Text((state?.isSystemNominal ?? true) ? "ONLINE" : "OFFLINE")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle((state?.isSystemNominal ?? true) ? .green : .red)
                }
            }
            
            if showDetails {
                Divider()
                
                Text("ACTIVE JOBS")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
                
                VStack(alignment: .leading, spacing: 6) {
                    if let jobs = state?.activeJobs {
                        ForEach(jobs, id: \.name) { job in
                            cronJobRow(name: job.name, interval: job.interval, lastRun: job.lastRun, success: job.success)
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
    
    private func consoleLine(text: String, isCmd: Bool) -> some View {
        Text(text)
            .font(.system(size: 9, design: .monospaced))
            .foregroundStyle(isCmd ? theme.ink : theme.inkMute)
            .lineLimit(1)
    }
    
    private func cronJobRow(name: String, interval: String, lastRun: String, success: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: success ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 11))
                .foregroundStyle(success ? .green : .red)
            Text(name)
                .font(.system(size: 11, design: .monospaced))
            Spacer()
            Text(interval)
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(theme.inkMute)
            Text(lastRun)
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(theme.inkMute)
        }
    }
}

struct AutomationStatusWidget: Widget {
    let kind = "AutomationStatus"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: BujoWidgetProvider(
                widgetTitle: "Automation Status",
                widgetIcon: "gearshape.2.fill",
                widgetPhase: "Phase 4",
                widgetSubtitle: "Script & job status"
            )
        ) { entry in
            AutomationStatusWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("Automation Status")
        .description("Monitor running scripts and automation jobs")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
