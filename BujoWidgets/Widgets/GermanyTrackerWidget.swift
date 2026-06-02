import WidgetKit
import SwiftUI
import AppIntents

struct GermanyTrackerWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var showDetails: Bool { entry.configuration.showDetails }
    private var state: GermanyWidgetState? { entry.sharedData.germanyState }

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
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(.blue)
                Spacer()
                if showDetails {
                    Text("MILESTONE")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(.blue)
                }
            }
            
            Spacer()
            
            VStack(spacing: 0) {
                Text("\(state?.daysToPR ?? 120)")
                    .font(.system(size: 34, weight: .light, design: .monospaced))
                if showDetails {
                    Text("DAYS TO PR")
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                Text("Progress: \(state?.progressPercent ?? 78)%")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
        }
    }

    private var mediumView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(.blue)
                Text("GERMANY TRACKER")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(.blue)
                Spacer()
                if showDetails {
                    Text("\(state?.progressPercent ?? 78)% complete")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            // Horizontal pipeline layout
            HStack(spacing: 0) {
                pipelineStep(name: "Anmeld.", active: true, checked: true)
                pipelineLine(active: true)
                pipelineStep(name: "Blue Card", active: true, checked: true)
                pipelineLine(active: true, dashed: true)
                pipelineStep(name: "PR (120d)", active: true, checked: false, highlighted: true)
                pipelineLine(active: false)
                pipelineStep(name: "Citizen", active: false, checked: false)
            }
            
            Spacer()
            
            if showDetails {
                Text("Next Milestone: \(state?.nextMilestone ?? "Apply for Permanent Settlement (Niederlassungserlaubnis)")")
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
                    .lineLimit(1)
            }
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "building.columns.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.blue)
                    Text("GERMANY IMMIGRATION STATUS")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.blue)
                }
                Spacer()
                Text("Phase 5")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("PR Application")
                        .font(.system(size: 16, weight: .medium, design: .monospaced))
                    if showDetails {
                        Text("\(state?.daysToPR ?? 120) Days remaining to eligibility")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(theme.inkMute)
                    }
                }
                Spacer()
                Text("\(state?.progressPercent ?? 78)%")
                    .font(.system(size: 24, weight: .light, design: .monospaced))
            }
            
            if showDetails {
                Divider()
                
                Text("REQUIREMENTS CHECKLIST")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
                
                VStack(alignment: .leading, spacing: 6) {
                    if let requirements = state?.requirements {
                        ForEach(requirements, id: \.text) { req in
                            checklistRow(text: req.text, checked: req.checked)
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
    
    private func pipelineStep(name: String, active: Bool, checked: Bool, highlighted: Bool = false) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(highlighted ? Color.blue : (active ? Color.primary.opacity(0.15) : Color.primary.opacity(0.05)))
                    .frame(width: 14, height: 14)
                if checked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(Color.blue)
                } else if highlighted {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 6, height: 6)
                }
            }
            Text(name)
                .font(.system(size: 8, design: .monospaced))
                .foregroundStyle(highlighted ? Color.blue : (active ? Color.primary : Color.secondary.opacity(0.6)))
        }
    }
    
    private func pipelineLine(active: Bool, dashed: Bool = false) -> some View {
        VStack {
            if dashed {
                Line()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [2]))
                    .frame(height: 1)
                    .foregroundStyle(active ? Color.blue : Color.primary.opacity(0.1))
            } else {
                Rectangle()
                    .fill(active ? Color.blue : Color.primary.opacity(0.1))
                    .frame(height: 1)
            }
        }
        .padding(.horizontal, 2)
        .padding(.bottom, 12)
    }
    
    private func checklistRow(text: String, checked: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 11))
                .foregroundStyle(checked ? .blue : theme.inkMute)
            Text(text)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(checked ? theme.ink : theme.inkMute)
        }
    }
}

// Simple shape to draw dashed lines
struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height / 2))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height / 2))
        return path
    }
}

struct GermanyTrackerWidget: Widget {
    let kind = "GermanyTracker"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: BujoWidgetProvider(
                widgetTitle: "Germany Tracker",
                widgetIcon: "building.columns.fill",
                widgetPhase: "Phase 5",
                widgetSubtitle: "Immigration milestones"
            )
        ) { entry in
            GermanyTrackerWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("Germany Tracker")
        .description("Track immigration and residency milestones")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
