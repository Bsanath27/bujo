import WidgetKit
import SwiftUI
import AppIntents

struct InboxMonitorWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var showDetails: Bool { entry.configuration.showDetails }
    private var state: InboxWidgetState? { entry.sharedData.inboxState }

    private func parseColor(_ name: String) -> Color {
        switch name {
        case "red": return .red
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
        VStack(spacing: 4) {
            HStack {
                Image(systemName: "tray.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(.red)
                Spacer()
                if showDetails {
                    Text("INBOX")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(.red)
                }
            }
            
            Spacer()
            
            VStack(spacing: -2) {
                Text("\(state?.pendingCount ?? 5)")
                    .font(.system(size: 38, weight: .light, design: .monospaced))
                if showDetails {
                    Text("PENDING")
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                Text("Goal: Inbox Zero")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
        }
    }

    private var mediumView: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: "tray.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(.red)
                    Text("INBOX MONITOR")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(.red)
                }
                
                Spacer()
                
                Text("\(state?.pendingCount ?? 5) Items Left")
                    .font(.system(size: 20, weight: .light, design: .monospaced))
                
                if showDetails {
                    Text(state?.lastSyncStr ?? "Last sync: 2m ago")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                VStack(alignment: .leading, spacing: 6) {
                    if let categories = state?.categories {
                        ForEach(categories, id: \.name) { cat in
                            categoryRow(name: cat.name, count: cat.count, color: parseColor(cat.colorName))
                        }
                    }
                }
                .frame(width: 120)
            }
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "tray.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.red)
                    Text("INBOX TRIAGE CENTER")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.red)
                }
                Spacer()
                Text("Phase 4")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Unresolved Items")
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                    if showDetails {
                        Text("Triage queue across integrated channels")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(theme.inkMute)
                    }
                }
                Spacer()
                Text("\(state?.pendingCount ?? 5) Total")
                    .font(.system(size: 18, weight: .light, design: .monospaced))
            }
            
            if showDetails {
                Divider()
                
                Text("URGENT QUEUE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
                
                VStack(alignment: .leading, spacing: 8) {
                    if let items = state?.urgentQueue {
                        ForEach(items, id: \.subject) { item in
                            mailRow(sender: item.sender, subject: item.subject, time: item.time)
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
    
    private func categoryRow(name: String, count: Int, color: Color) -> some View {
        HStack {
            Circle().fill(count > 0 ? color : theme.ink.opacity(0.15)).frame(width: 6, height: 6)
            Text(name)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(count > 0 ? theme.ink : theme.inkMute)
            Spacer()
            Text("\(count)")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(count > 0 ? theme.ink : theme.inkMute)
        }
    }
    
    private func mailRow(sender: String, subject: String, time: String) -> some View {
        HStack(spacing: 8) {
            Circle().fill(Color.red).frame(width: 5, height: 5)
            VStack(alignment: .leading, spacing: 1) {
                HStack {
                    Text(sender)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                    Spacer()
                    Text(time)
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
                Text(subject)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
                    .lineLimit(1)
            }
        }
    }
}

struct InboxMonitorWidget: Widget {
    let kind = "InboxMonitor"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: BujoWidgetProvider(
                widgetTitle: "Inbox Monitor",
                widgetIcon: "tray.fill",
                widgetPhase: "Phase 4",
                widgetSubtitle: "Inbox zero progress"
            )
        ) { entry in
            InboxMonitorWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("Inbox Monitor")
        .description("Track inbox zero progress across accounts")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
