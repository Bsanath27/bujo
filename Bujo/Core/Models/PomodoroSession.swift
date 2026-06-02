import Foundation
import GRDB

// MARK: - PomodoroMode

/// Work/break duration preset.
enum PomodoroMode: String, CaseIterable, Identifiable, Codable {
    case classic  = "classic"   // 25 / 5 / 15
    case extended = "extended"  // 50 / 10 / 30
    case sprint   = "sprint"    // 15 / 3 / 10

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .classic:  return "Classic"
        case .extended: return "Extended"
        case .sprint:   return "Sprint"
        }
    }

    var shortLabel: String {
        switch self {
        case .classic:  return "25/5"
        case .extended: return "50/10"
        case .sprint:   return "15/3"
        }
    }

    var workMinutes:      Int { switch self { case .classic: 25; case .extended: 50; case .sprint: 15 } }
    var breakMinutes:     Int { switch self { case .classic:  5; case .extended: 10; case .sprint:  3 } }
    var longBreakMinutes: Int { switch self { case .classic: 15; case .extended: 30; case .sprint: 10 } }
}

// MARK: - PomodoroPhase

/// Current phase of the Pomodoro cycle.
public enum PomodoroPhase: String, CaseIterable, Codable {
    case idle       = "idle"
    case work       = "work"
    case shortBreak = "shortBreak"
    case longBreak  = "longBreak"

    var displayName: String {
        switch self {
        case .idle:       return "Idle"
        case .work:       return "Work"
        case .shortBreak: return "Break"
        case .longBreak:  return "Long Break"
        }
    }
}

// MARK: - PomodoroSession

/// One completed (or in-progress) Pomodoro session stored in SQLite.
struct PomodoroSession: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "pomodoro_sessions"

    var id:              String
    var startedAt:       Date
    var endedAt:         Date?
    var durationSeconds: Int
    var mode:            String   // PomodoroMode.rawValue
    var phase:           String   // PomodoroPhase.rawValue
    var completed:       Bool

    init(mode: PomodoroMode, phase: PomodoroPhase, durationSeconds: Int) {
        self.id              = UUID().uuidString
        self.startedAt       = Date()
        self.endedAt         = nil
        self.durationSeconds = durationSeconds
        self.mode            = mode.rawValue
        self.phase           = phase.rawValue
        self.completed       = false
    }
}
