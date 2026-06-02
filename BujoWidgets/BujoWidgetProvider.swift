import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Widget Theme Enum

public enum WidgetTheme: String, AppEnum {
    case paper = "paper"
    case warmPaper = "warmPaper"
    case pureDark = "pureDark"
    case warmDark = "warmDark"
    case oled = "oled"

    public static var typeDisplayRepresentation: TypeDisplayRepresentation = "Widget Theme"
    
    public static var caseDisplayRepresentations: [WidgetTheme: DisplayRepresentation] = [
        .paper: "Paper (Light)",
        .warmPaper: "Warm Paper",
        .pureDark: "Pure Dark",
        .warmDark: "Warm Dark",
        .oled: "OLED Black"
    ]
    
    public var bgHex: String {
        switch self {
        case .paper: return "#FAF7F1"
        case .warmPaper: return "#F4EFE3"
        case .pureDark: return "#131313"
        case .warmDark: return "#221D1A"
        case .oled: return "#0A0A0A"
        }
    }
    
    public var inkHex: String {
        switch self {
        case .paper: return "#1A1814"
        case .warmPaper: return "#3D2817"
        case .pureDark: return "#FFFFFF"
        case .warmDark: return "#E8DFC9"
        case .oled: return "#B8B0A0"
        }
    }
    
    public var inkMuteHex: String {
        switch self {
        case .paper: return "#8D8A82"
        case .warmPaper: return "#8B7D72"
        case .pureDark: return "#888888"
        case .warmDark: return "#A29A87"
        case .oled: return "#686359"
        }
    }

    public var bg: Color { Color(hex: bgHex) }
    public var ink: Color { Color(hex: inkHex) }
    public var inkMute: Color { Color(hex: inkMuteHex) }
    public var isDark: Bool {
        switch self {
        case .paper, .warmPaper: return false
        case .pureDark, .warmDark, .oled: return true
        }
    }
}

// Helper to support Hex color parsing in the Widget extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        let r, g, b: Double
        switch hex.count {
        case 3:
            r = Double((rgb >> 8)  & 0xF) / 15
            g = Double((rgb >> 4)  & 0xF) / 15
            b = Double( rgb        & 0xF) / 15
        default: // 6
            r = Double((rgb >> 16) & 0xFF) / 255
            g = Double((rgb >>  8) & 0xFF) / 255
            b = Double( rgb        & 0xFF) / 255
        }
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Widget Configuration Intent

public struct BujoWidgetConfigurationIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Bujo Widget Configuration"
    public static var description = IntentDescription("Customize your Bujo widget theme and layout.")

    @Parameter(title: "Theme", default: .paper)
    public var theme: WidgetTheme

    @Parameter(title: "Show Details", default: true)
    public var showDetails: Bool

    public init() {}
}

// MARK: - Timeline Entry

struct BujoWidgetEntry: TimelineEntry {
    let date: Date
    let widgetTitle: String
    let widgetIcon: String
    let widgetPhase: String
    let widgetSubtitle: String
    let configuration: BujoWidgetConfigurationIntent
    let sharedData: SharedWidgetData
}

// MARK: - Generic Timeline Provider with Configuration Intent

struct BujoWidgetProvider: AppIntentTimelineProvider {
    typealias Entry = BujoWidgetEntry
    typealias Intent = BujoWidgetConfigurationIntent

    let widgetTitle: String
    let widgetIcon: String
    let widgetPhase: String
    let widgetSubtitle: String

    func placeholder(in context: Context) -> BujoWidgetEntry {
        BujoWidgetEntry(
            date: .now,
            widgetTitle: widgetTitle,
            widgetIcon: widgetIcon,
            widgetPhase: widgetPhase,
            widgetSubtitle: widgetSubtitle,
            configuration: BujoWidgetConfigurationIntent(),
            sharedData: SharedWidgetData.load()
        )
    }

    func snapshot(for configuration: BujoWidgetConfigurationIntent, in context: Context) async -> BujoWidgetEntry {
        BujoWidgetEntry(
            date: .now,
            widgetTitle: widgetTitle,
            widgetIcon: widgetIcon,
            widgetPhase: widgetPhase,
            widgetSubtitle: widgetSubtitle,
            configuration: configuration,
            sharedData: SharedWidgetData.load()
        )
    }

    func timeline(for configuration: BujoWidgetConfigurationIntent, in context: Context) async -> Timeline<BujoWidgetEntry> {
        let entry = BujoWidgetEntry(
            date: .now,
            widgetTitle: widgetTitle,
            widgetIcon: widgetIcon,
            widgetPhase: widgetPhase,
            widgetSubtitle: widgetSubtitle,
            configuration: configuration,
            sharedData: SharedWidgetData.load()
        )
        // Refresh every hour — will be more frequent once live data ships
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: .now)!
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }
}
