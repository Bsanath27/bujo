import Foundation

/// Date helpers for the "bujo-day" — a day that starts at `rolloverHour` (default 6am)
/// and ends at `rolloverHour − 1` second the next calendar day.
///
/// All `Date` arithmetic in the app must go through these helpers. Never use bare `Date()` math.
public enum DateUtils {

    // MARK: - Configuration

    /// Hour at which a new bujo-day begins. Sync from `AppState.bujoDayRolloverHour`.
    public static var rolloverHour: Int = 6

    // MARK: - Core helpers

    /// Start of the bujo-day containing `date`.
    ///
    /// Example: 2026-05-27 03:30 with rollover 6 → 2026-05-26 06:00
    public static func bujoDayStart(
        for date: Date = Date(),
        calendar: Calendar = .current
    ) -> Date {
        let comps = calendar.dateComponents([.year, .month, .day, .hour], from: date)
        let hour  = comps.hour ?? 0
        let offset = hour < rolloverHour ? -1 : 0  // still yesterday's bujo-day

        var start = DateComponents()
        start.year   = comps.year
        start.month  = comps.month
        start.day    = (comps.day ?? 1) + offset
        start.hour   = rolloverHour
        start.minute = 0
        start.second = 0
        return calendar.date(from: start) ?? date
    }

    /// End of the bujo-day containing `date` (exclusive; equals start of the next bujo-day).
    public static func bujoDayEnd(
        for date: Date = Date(),
        calendar: Calendar = .current
    ) -> Date {
        let start = bujoDayStart(for: date, calendar: calendar)
        return calendar.date(byAdding: .day, value: 1, to: start) ?? start
    }

    /// A stable string key for the bujo-day, e.g. `"2026-05-27"`.
    public static func bujoDayKey(
        for date: Date = Date(),
        calendar: Calendar = .current
    ) -> String {
        let start = bujoDayStart(for: date, calendar: calendar)
        let c = calendar.dateComponents([.year, .month, .day], from: start)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// True when both dates fall in the same bujo-day.
    public static func sameBujoDay(
        _ a: Date, _ b: Date,
        calendar: Calendar = .current
    ) -> Bool {
        bujoDayKey(for: a, calendar: calendar) == bujoDayKey(for: b, calendar: calendar)
    }

    // MARK: - Relative formatting

    /// Human-readable relative time: "just now", "5m ago", "2h ago", "3d ago".
    public static func relative(
        _ date: Date,
        to now: Date = Date()
    ) -> String {
        let s = now.timeIntervalSince(date)
        switch s {
        case ..<60:    return "just now"
        case ..<3600:  return "\(Int(s / 60))m ago"
        case ..<86400: return "\(Int(s / 3600))h ago"
        default:       return "\(Int(s / 86400))d ago"
        }
    }
}
