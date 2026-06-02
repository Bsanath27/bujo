import WidgetKit
import SwiftUI

@main
struct BujoWidgetBundle: WidgetBundle {
    var body: some Widget {
        PomodoroTimerWidget()
        HabitRingsWidget()
        StreakCounterWidget()
        GermanyTrackerWidget()
        OCRProcessorWidget()
        AutomationStatusWidget()
        InboxMonitorWidget()
        ObsidianPulseWidget()
        ReadingQueueWidget()
    }
}
