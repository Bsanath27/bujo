import Foundation
import UserNotifications
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "NotificationService")

/// Wraps `UNUserNotificationCenter` for Pomodoro phase-change banners.
@MainActor
final class NotificationService {

    static let shared = NotificationService()
    private init() {}

    // MARK: - Authorization

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, error in
            if let error {
                logger.error("Notification auth error: \(error.localizedDescription)")
            }
            logger.info("Notification authorization granted: \(granted)")
        }
    }

    // MARK: - Phase notifications

    func notifyPhaseEnd(_ finished: PomodoroPhase, nextPhase: PomodoroPhase) {
        let content = UNMutableNotificationContent()
        content.sound = .default

        switch finished {
        case .work:
            content.title = "Pomodoro Complete"
            content.body = "Great focus! Time for a short break."
        case .shortBreak:
            content.title = "Break Complete"
            content.body = "Ready to dive back in?"
        case .longBreak:
            content.title = "Long Break Complete"
            content.body = "Hope you're fully recharged!"
        case .idle:
            break
        }

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil   // deliver immediately
        )
        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                logger.error("Notification delivery error: \(error.localizedDescription)")
            }
        }
    }
}
