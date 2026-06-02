import SwiftUI
import OSLog
import Combine

private let logger = Logger(subsystem: "com.bujo.app", category: "PomodoroManager")

@MainActor
public final class PomodoroManager: ObservableObject {
    public static let shared = PomodoroManager()
    
    @Published public var phase: PomodoroPhase = .idle
    @Published public var timeRemaining: TimeInterval = 25 * 60
    @Published public var initialDuration: TimeInterval = 25 * 60
    @Published public var currentSession: Int = 1
    @Published public var totalSessions: Int = 4
    @Published public var isRunning: Bool = false
    /// Wall-clock instant the running timer will reach zero. nil when paused/idle.
    /// Exported to the widget so it can render a live countdown on its own.
    @Published public private(set) var endDate: Date?

    private var timerCancellable: AnyCancellable?
    private var commandPollCancellable: AnyCancellable?
    
    public var timeRemainingString: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    public var progress: Double {
        guard initialDuration > 0 else { return 0 }
        let p = 1.0 - (timeRemaining / initialDuration)
        return max(0, min(1, p))
    }
    
    public var currentSubtitle: String {
        switch phase {
        case .idle: return "Ready to focus"
        case .work: return "Deep Work Block"
        case .shortBreak: return "Take a breather"
        case .longBreak: return "Rest and recover"
        }
    }
    
    private init() {
        // Poll for widget button commands continuously — not just while the
        // timer is running — so Play / Set Timer work from idle and paused states.
        startCommandPolling()
    }

    private func startCommandPolling() {
        commandPollCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.checkWidgetCommands()
            }
    }
    
    public func setTimer(minutes: Int, phase: PomodoroPhase) {
        self.phase = phase
        self.initialDuration = TimeInterval(minutes * 60)
        self.timeRemaining = self.initialDuration
        self.isRunning = false
        self.endDate = nil
        stopTimer()
        updateWidgets()
    }
    
    public func toggle() {
        if isRunning {
            pause()
        } else {
            play()
        }
    }
    
    public func play() {
        guard timeRemaining > 0 else { return }
        isRunning = true
        endDate = Date().addingTimeInterval(timeRemaining)
        startTimer()
        updateWidgets()
    }

    public func pause() {
        isRunning = false
        endDate = nil
        stopTimer()
        updateWidgets()
    }

    public func reset() {
        timeRemaining = initialDuration
        isRunning = false
        endDate = nil
        stopTimer()
        updateWidgets()
    }
    
    private func startTimer() {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }
    
    private func tick() {
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            handleTimerComplete()
        }

        // Widget commands are handled by the always-on poll (startCommandPolling).
        // The widget renders a live countdown from `endDate`, so we deliberately
        // do NOT push widget updates every second here — only on discrete state
        // changes (play/pause/reset/set/complete), which call updateWidgets().
    }
    
    private func checkWidgetCommands() {
        let fileManager = FileManager.default
        guard let libraryURL = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first else { return }
        
        // The widget writes to its sandbox: ~/Library/Containers/com.bujo.app.widgets/Data/Documents
        let widgetBundleID = "com.bujo.app.widgets"
        let fileURL = libraryURL.appendingPathComponent("Containers/\(widgetBundleID)/Data/Documents/command.json")
        
        guard fileManager.fileExists(atPath: fileURL.path) else { return }
        
        do {
            let command = try String(contentsOf: fileURL, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
            try fileManager.removeItem(at: fileURL)
            
            DispatchQueue.main.async { [weak self] in
                if command == "TOGGLE" {
                    self?.toggle()
                } else if command == "RESET" {
                    self?.reset()
                } else if command.hasPrefix("SET:") {
                    if let minutes = Int(command.dropFirst("SET:".count)) {
                        self?.setTimer(minutes: minutes, phase: .work)
                    }
                }
            }
        } catch {
            logger.error("Failed to read widget command: \(error.localizedDescription)")
        }
    }
    
    private func handleTimerComplete() {
        stopTimer()
        isRunning = false
        
        switch phase {
        case .work:
            if currentSession >= totalSessions {
                setTimer(minutes: 15, phase: .longBreak)
            } else {
                setTimer(minutes: 5, phase: .shortBreak)
            }
        case .shortBreak, .longBreak:
            if phase == .longBreak {
                currentSession = 1
            } else {
                currentSession += 1
            }
            setTimer(minutes: 25, phase: .work)
        case .idle:
            break
        }
        
        // Could play a sound or show notification here
        NSSound(named: "Glass")?.play()
    }
    
    private func updateWidgets() {
        // We will call AppState.shared.exportWidgetData() from outside or via Notification
        NotificationCenter.default.post(name: NSNotification.Name("PomodoroStateChanged"), object: nil)
    }
}
