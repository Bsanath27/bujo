import AppIntents
import Foundation

/// Writes a one-shot command into the widget extension's sandbox Documents
/// directory. The main app polls this file (see PomodoroManager) and applies
/// the command, then deletes the file.
fileprivate func writePomodoroCommand(_ command: String) {
    guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
    let fileURL = docs.appendingPathComponent("command.json")
    try? command.write(to: fileURL, atomically: true, encoding: .utf8)
}

struct TogglePomodoroIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle Pomodoro"
    static var description = IntentDescription("Plays or pauses the current Pomodoro session.")

    init() {}

    func perform() async throws -> some IntentResult {
        writePomodoroCommand("TOGGLE")
        return .result()
    }
}

struct ResetPomodoroIntent: AppIntent {
    static var title: LocalizedStringResource = "Reset Pomodoro"

    init() {}

    func perform() async throws -> some IntentResult {
        writePomodoroCommand("RESET")
        return .result()
    }
}

struct SetTimerIntent: AppIntent {
    static var title: LocalizedStringResource = "Set Pomodoro Timer"
    static var description = IntentDescription("Sets the Pomodoro timer to a preset duration in minutes.")

    @Parameter(title: "Minutes")
    var minutes: Int

    init() {}

    init(minutes: Int) {
        self.minutes = minutes
    }

    func perform() async throws -> some IntentResult {
        writePomodoroCommand("SET:\(minutes)")
        return .result()
    }
}
