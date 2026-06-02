import Foundation
import Combine
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "PomodoroTimerVM")

/// Drives the Pomodoro timer widget.
/// Created once in `AppState` and injected as an EnvironmentObject throughout the app.
@MainActor
final class PomodoroTimerViewModel: ObservableObject {

    // MARK: - Published state

    @Published var mode: PomodoroMode           = .classic
    @Published var phase: PomodoroPhase         = .work
    @Published var isRunning: Bool              = false
    @Published var secondsRemaining: Int        = PomodoroMode.classic.workMinutes * 60
    @Published var completedWorkSessions: Int   = 0   // resets every 4 (one long-break cycle)
    @Published var todaySessions: Int           = 0   // total work sessions today
    @Published var showFocusMode: Bool          = false

    // MARK: - Private

    private var timerCancellable: AnyCancellable?
    private var currentSessionId: String?

    // MARK: - Derived

    var totalSeconds: Int {
        switch phase {
        case .idle:       return mode.workMinutes      * 60
        case .work:       return mode.workMinutes      * 60
        case .shortBreak: return mode.breakMinutes     * 60
        case .longBreak:  return mode.longBreakMinutes * 60
        }
    }

    /// 0…1 completion fraction for arc progress.
    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(totalSeconds - secondsRemaining) / Double(totalSeconds)
    }

    /// MM:SS string for display.
    var timeString: String {
        let m = secondsRemaining / 60
        let s = secondsRemaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    /// Menu bar compact label — running timer or "b.".
    var menuBarLabel: String {
        isRunning ? timeString : "b."
    }

    /// Four dots: filled = completed work session within the current long-break cycle.
    var sessionDots: [Bool] {
        (0..<4).map { $0 < completedWorkSessions % 4 }
    }

    // MARK: - Controls

    func toggleStartPause() {
        isRunning ? pause() : start()
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        startTimer()
        saveSessionStart()
    }

    func pause() {
        isRunning = false
        timerCancellable?.cancel()
        timerCancellable = nil
        logger.debug("Paused at \(self.timeString)")
    }

    func reset() {
        pause()
        phase             = .work
        secondsRemaining  = mode.workMinutes * 60
        completedWorkSessions = 0
        currentSessionId  = nil
    }

    func skip() {
        let finished = phase
        pause()
        advance()
        NotificationService.shared.notifyPhaseEnd(finished, nextPhase: phase)
        logger.debug("Skipped \(finished.rawValue) → \(self.phase.rawValue)")
    }

    func switchMode(_ newMode: PomodoroMode) {
        guard !isRunning else { return }
        mode             = newMode
        phase            = .work
        secondsRemaining = newMode.workMinutes * 60
    }

    // MARK: - Private timer

    private func startTimer() {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                if self.secondsRemaining > 0 {
                    self.secondsRemaining -= 1
                } else {
                    self.phaseComplete()
                }
            }
    }

    private func phaseComplete() {
        let finished = phase
        pause()
        markSessionComplete()
        advance()
        NotificationService.shared.notifyPhaseEnd(finished, nextPhase: phase)
        logger.info("Phase complete: \(finished.rawValue) → \(self.phase.rawValue)")
    }

    private func advance() {
        switch phase {
        case .idle:
            phase = .work
        case .work:
            completedWorkSessions += 1
            todaySessions         += 1
            phase = (completedWorkSessions % 4 == 0) ? .longBreak : .shortBreak
        case .shortBreak, .longBreak:
            phase = .work
        }
        secondsRemaining = totalSeconds
    }

    // MARK: - Persistence

    private func saveSessionStart() {
        let session = PomodoroSession(
            mode: mode,
            phase: phase,
            durationSeconds: totalSeconds
        )
        currentSessionId = session.id
        guard let pool = DatabaseManager.shared.dbPool else { return }
        do {
            try pool.write { db in try session.insert(db) }
        } catch {
            logger.error("Failed to save session start: \(error)")
        }
    }

    private func markSessionComplete() {
        guard let sid = currentSessionId else { return }
        guard let pool = DatabaseManager.shared.dbPool else { return }
        let now = Date()
        do {
            try pool.write { db in
                try db.execute(
                    sql: """
                    UPDATE pomodoro_sessions
                    SET completed = 1, endedAt = ?
                    WHERE id = ?
                    """,
                    arguments: [now, sid]
                )
            }
        } catch {
            logger.error("Failed to mark session complete: \(error)")
        }
        currentSessionId = nil
    }
}
