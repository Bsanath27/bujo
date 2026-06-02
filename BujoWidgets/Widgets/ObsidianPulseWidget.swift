import WidgetKit
import SwiftUI
import AppIntents

struct ObsidianPulseWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var showDetails: Bool { entry.configuration.showDetails }
    private var state: ObsidianWidgetState? { entry.sharedData.obsidianState }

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
                Image(systemName: "note.text.badge.plus")
                    .font(.system(size: 14))
                    .foregroundStyle(.purple)
                Spacer()
                if showDetails {
                    Text("VAULT")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(.purple)
                }
            }
            
            Spacer()
            
            VStack(spacing: -2) {
                Text(state != nil ? "\(state!.totalNotes)" : "1,280")
                    .font(.system(size: 28, weight: .light, design: .monospaced))
                Text("NOTES")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
            
            Spacer()
            
            if showDetails {
                Text("+\(state?.createdThisWeek ?? 18) this week")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
        }
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: "note.text.badge.plus")
                        .font(.system(size: 15))
                        .foregroundStyle(.purple)
                    Text("OBSIDIAN PULSE")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(.purple)
                }
                
                Spacer()
                
                Text(state != nil ? "\(state!.totalNotes) Notes" : "1,280 Notes")
                    .font(.system(size: 20, weight: .light, design: .monospaced))
                
                if showDetails {
                    Text("+\(state?.createdThisWeek ?? 18) Created This Week")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                VStack(alignment: .leading, spacing: 6) {
                    Text("TOP TAGS")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                        .padding(.bottom, 2)
                    
                    if let tags = state?.topTags {
                        ForEach(tags, id: \.name) { tag in
                            tagRow(name: tag.name, count: tag.count)
                        }
                    }
                }
                .frame(width: 110)
            }
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "note.text.badge.plus")
                        .font(.system(size: 16))
                        .foregroundStyle(.purple)
                    Text("KNOWLEDGE GRAPH VAULT")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.purple)
                }
                Spacer()
                if showDetails {
                    Text("Phase 5")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(state != nil ? "\(state!.totalNotes) Total Notes" : "1,280 Total Notes")
                        .font(.system(size: 16, weight: .medium, design: .monospaced))
                    if showDetails {
                        Text("Weekly growth and link density")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(theme.inkMute)
                    }
                }
                Spacer()
                
                // Mini graphical vault visualization mockup
                ZStack {
                    Circle().stroke(theme.ink.opacity(0.15), lineWidth: 1).frame(width: 38, height: 38)
                    Circle().fill(Color.purple).frame(width: 6, height: 6).offset(x: -8, y: -6)
                    Circle().fill(Color.purple).frame(width: 4, height: 4).offset(x: 10, y: 12)
                    Circle().fill(theme.ink).frame(width: 5, height: 5).offset(x: 6, y: -10)
                    Circle().fill(theme.ink).frame(width: 4, height: 4).offset(x: -12, y: 8)
                }
            }
            
            if showDetails {
                Divider()
                
                Text("TODAY'S BACKLINKS & CONNECTIONS")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
                
                VStack(alignment: .leading, spacing: 6) {
                    if let conns = state?.connections {
                        ForEach(conns, id: \.title) { conn in
                            linkRow(title: conn.title, type: conn.type, links: conn.links)
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
    
    private func tagRow(name: String, count: Int) -> some View {
        HStack {
            Text(name)
                .font(.system(size: 11, design: .monospaced))
            Spacer()
            Text("\(count)")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(theme.inkMute)
        }
    }
    
    private func linkRow(title: String, type: String, links: Int) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "link")
                .font(.system(size: 11))
                .foregroundStyle(.purple)
            Text(title)
                .font(.system(size: 11, design: .monospaced))
            Spacer()
            Text(type)
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(theme.inkMute.opacity(0.8))
            Text("\(links) links")
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(theme.inkMute)
        }
    }
}

struct ObsidianPulseWidget: Widget {
    let kind = "ObsidianPulse"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: BujoWidgetProvider(
                widgetTitle: "Obsidian Pulse",
                widgetIcon: "note.text.badge.plus",
                widgetPhase: "Phase 5",
                widgetSubtitle: "Knowledge graph stats"
            )
        ) { entry in
            ObsidianPulseWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("Obsidian Pulse")
        .description("Knowledge graph activity and stats")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
