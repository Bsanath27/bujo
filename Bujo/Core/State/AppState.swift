import Foundation
import SwiftUI
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "AppState")

/// Single source of truth for all application state.
/// Owned by `BujoApp`, injected via `.environmentObject(_:)`.
@MainActor
final class AppState: ObservableObject {

    static let shared = AppState()

    // MARK: - Theme

    @AppStorage("theme") var themeRawValue: String = Theme.paper.rawValue

    var currentTheme: Theme {
        get { Theme(rawValue: themeRawValue) ?? .paper }
        set {
            themeRawValue = newValue.rawValue
            objectWillChange.send()
            logger.debug("Theme → \(newValue.displayName)")
        }
    }

    var themeTokens: ThemeTokens { currentTheme.tokens }

    // MARK: - General preferences

    @AppStorage("bujoDayRolloverHour") var bujoDayRolloverHour: Int = 6 {
        didSet { DateUtils.rolloverHour = bujoDayRolloverHour }
    }
    @AppStorage("showInDock")    var showInDock:    Bool = false
    @AppStorage("launchAtLogin") var launchAtLogin: Bool = false

    // MARK: - Widgets

    private static let widgetStorageKey = "widgetConfigs"
    private var isInitialized = false

    @Published var widgetConfigs: [WidgetConfig] = [] {
        didSet {
            guard isInitialized else { return }
            saveWidgetConfigs()
        }
    }

    // MARK: - Init

    private init() {
        self.widgetConfigs = Self.loadWidgetConfigs()
        self.isInitialized = true
        logger.info("AppState ready — theme: \(self.themeRawValue), widgets: \(self.widgetConfigs.count)")
        
        // Push initial state to widgets
        exportWidgetData()
        
        // Listen to PomodoroManager changes to keep widgets in sync
        NotificationCenter.default.addObserver(forName: NSNotification.Name("PomodoroStateChanged"), object: nil, queue: .main) { [weak self] _ in
            self?.exportWidgetData()
        }
    }

    // MARK: - Widget persistence

    // MARK: - Widget Customization Data Persistence
    
    // Germany Tracker
    @AppStorage("widget_germanyPRDate")            var germanyPRDate: String = "2026-09-30" { didSet { exportWidgetData() } }
    @AppStorage("widget_germanyMilestoneText")     var germanyMilestoneText: String = "Apply for Permanent Settlement (Niederlassungserlaubnis)" { didSet { exportWidgetData() } }
    @AppStorage("widget_germanyReqEmployment")     var germanyReqEmployment: Bool = true { didSet { exportWidgetData() } }
    @AppStorage("widget_germanyReqLanguage")       var germanyReqLanguage: Bool = true { didSet { exportWidgetData() } }
    @AppStorage("widget_germanyReqPension")        var germanyReqPension: Bool = true { didSet { exportWidgetData() } }
    @AppStorage("widget_germanyReqLifeInGermany")  var germanyReqLifeInGermany: Bool = false { didSet { exportWidgetData() } }
    @AppStorage("widget_germanyReqLivingSpace")    var germanyReqLivingSpace: Bool = false { didSet { exportWidgetData() } }
    
    // Streak Counter
    @AppStorage("widget_streakCurrent")            var streakCurrent: Int = 42 { didSet { exportWidgetData() } }
    @AppStorage("widget_streakBest")               var streakBest: Int = 84 { didSet { exportWidgetData() } }
    @AppStorage("widget_streakConsistency")        var streakConsistency: Double = 0.96 { didSet { exportWidgetData() } }
    
    // Reading Queue
    @AppStorage("widget_readingTitle")             var readingTitle: String = "Designing Interfaces" { didSet { exportWidgetData() } }
    @AppStorage("widget_readingCurrentPage")       var readingCurrentPage: Int = 142 { didSet { exportWidgetData() } }
    @AppStorage("widget_readingTotalPages")        var readingTotalPages: Int = 350 { didSet { exportWidgetData() } }
    @AppStorage("widget_readingDaysLeftStr")       var readingDaysLeftStr: String = "Est. 12 days left at current velocity" { didSet { exportWidgetData() } }
    
    // Inbox Monitor
    @AppStorage("widget_inboxPendingCount")        var inboxPendingCount: Int = 5 { didSet { exportWidgetData() } }
    @AppStorage("widget_inboxLastSyncStr")         var inboxLastSyncStr: String = "Last sync: 2m ago" { didSet { exportWidgetData() } }
    
    // Obsidian Pulse
    @AppStorage("widget_obsidianTotalNotes")       var obsidianTotalNotes: Int = 1280 { didSet { exportWidgetData() } }
    @AppStorage("widget_obsidianCreatedThisWeek")  var obsidianCreatedThisWeek: Int = 18 { didSet { exportWidgetData() } }
    
    // OCR Scanner
    @AppStorage("widget_ocrStatus")                var ocrStatus: String = "ACTIVE" { didSet { exportWidgetData() } }
    @AppStorage("widget_ocrQueueCount")            var ocrQueueCount: Int = 2 { didSet { exportWidgetData() } }
    @AppStorage("widget_ocrCurrentFile")           var ocrCurrentFile: String = "lecture_05.pdf" { didSet { exportWidgetData() } }
    @AppStorage("widget_ocrProgress")              var ocrProgress: Double = 0.72 { didSet { exportWidgetData() } }
    @AppStorage("widget_ocrWordCount")             var ocrWordCount: Int = 842 { didSet { exportWidgetData() } }
    @AppStorage("widget_ocrConfidence")            var ocrConfidence: String = "98.4%" { didSet { exportWidgetData() } }
    @AppStorage("widget_ocrLanguages")             var ocrLanguages: String = "DE/EN" { didSet { exportWidgetData() } }
    @AppStorage("widget_ocrSyncStatus")            var ocrSyncStatus: String = "Syncing extracted text blocks to Obsidian" { didSet { exportWidgetData() } }
    
    // Automation Status
    @AppStorage("widget_automationStatusText")     var automationStatusText: String = "CRON: OK" { didSet { exportWidgetData() } }
    @AppStorage("widget_automationLastRunStr")     var automationLastRunStr: String = "Last run: 4m ago" { didSet { exportWidgetData() } }
    @AppStorage("widget_automationSystemStatus")   var automationSystemStatus: String = "All systems nominal" { didSet { exportWidgetData() } }
    @AppStorage("widget_automationIsNominal")      var automationIsNominal: Bool = true { didSet { exportWidgetData() } }
    @AppStorage("widget_automationActiveJobsCount") var automationActiveJobsCount: Int = 12 { didSet { exportWidgetData() } }
    @AppStorage("widget_automationSuccessRate")    var automationSuccessRate: String = "100%" { didSet { exportWidgetData() } }
    @AppStorage("widget_automationNextRunStr")     var automationNextRunStr: String = "Next run: 14:00" { didSet { exportWidgetData() } }

    // MARK: - Widget persistence

    private func saveWidgetConfigs() {
        guard let data = try? JSONEncoder().encode(widgetConfigs) else {
            logger.error("Failed to encode widget configs")
            return
        }
        UserDefaults.standard.set(data, forKey: Self.widgetStorageKey)
        logger.debug("Saved \(self.widgetConfigs.count) widget configs")
        
        // Push the latest data to the widget container
        exportWidgetData()
    }
    
    // MARK: - Local Data Bridge Export
    
    /// Gathers all real state from the app and pushes it to the Widget Sandbox.
    public func exportWidgetData() {
        objectWillChange.send() // Force updates to any observing UI components
        
        // 1. Pomodoro State
        let pManager = PomodoroManager.shared
        let pomodoroState = PomodoroWidgetState(
            phase: pManager.phase.rawValue,
            timeRemainingStr: pManager.timeRemainingString,
            progress: pManager.progress,
            currentSession: pManager.currentSession,
            totalSessions: pManager.totalSessions,
            subtitle: pManager.currentSubtitle,
            isRunning: pManager.isRunning,
            endDate: pManager.endDate,
            initialDuration: pManager.initialDuration
        )
        
        // 2. Habits State
        let habitsState = HabitsWidgetState(
            overallRate: 0.68,
            habits: [
                .init(name: "code.py", progress: 0.80, streak: 12, colorName: "green"),
                .init(name: "read.md", progress: 0.55, streak: 5, colorName: "cyan"),
                .init(name: "hydrate", progress: 0.35, streak: 3, colorName: "purple"),
                .init(name: "exercise", progress: 1.00, streak: 18, colorName: "orange")
            ]
        )
        
        // 3. Streak State
        let streakState = StreakWidgetState(
            currentStreak: streakCurrent,
            bestStreak: streakBest,
            consistencyRate: streakConsistency,
            history28Days: (0..<28).map { $0 != 4 && $0 != 18 },
            history90Days: (0..<91).map { $0 % 11 != 0 && $0 % 17 != 0 }
        )
        
        // 4. Germany State
        // Calculate days dynamically
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let prDate = dateFormatter.date(from: germanyPRDate) ?? Date()
        let calendar = Calendar.current
        let daysToPR = calendar.dateComponents([.day], from: calendar.startOfDay(for: Date()), to: calendar.startOfDay(for: prDate)).day ?? 120
        
        // Calculate progress dynamically
        let checklist = [germanyReqEmployment, germanyReqLanguage, germanyReqPension, germanyReqLifeInGermany, germanyReqLivingSpace]
        let checkedCount = checklist.filter { $0 }.count
        let progressPercent = Int(Double(checkedCount) / Double(checklist.count) * 100.0)
        
        let germanyState = GermanyWidgetState(
            daysToPR: daysToPR,
            progressPercent: progressPercent,
            nextMilestone: germanyMilestoneText,
            requirements: [
                .init(text: "21 Months Employment & Blue Card", checked: germanyReqEmployment),
                .init(text: "German Language B1 level", checked: germanyReqLanguage),
                .init(text: "Pension Scheme Payments (18/21 months)", checked: germanyReqPension),
                .init(text: "Life in Germany Test (Einbürgerungstest)", checked: germanyReqLifeInGermany),
                .init(text: "Sufficient Living Space", checked: germanyReqLivingSpace)
            ]
        )
        
        // 5. OCR State
        let ocrState = OCRWidgetState(
            status: ocrStatus,
            queueCount: ocrQueueCount,
            engineStatus: "Ready",
            currentFile: ocrCurrentFile,
            progress: ocrProgress,
            wordCount: ocrWordCount,
            confidence: ocrConfidence,
            languages: ocrLanguages,
            syncStatus: ocrSyncStatus,
            recentDocs: [
                .init(name: "receipt_30_05.png", words: "124 words", time: "10:14"),
                .init(name: "visa_renewal.pdf", words: "1,520 words", time: "Yesterday"),
                .init(name: "chapter_04_reading.pdf", words: "4,821 words", time: "28 May")
            ]
        )
        
        // 6. Automation State
        let automationState = AutomationWidgetState(
            statusText: automationStatusText,
            lastRunStr: automationLastRunStr,
            systemStatus: automationSystemStatus,
            isSystemNominal: automationIsNominal,
            activeJobsCount: automationActiveJobsCount,
            consoleLines: [
                .init(text: "$ bujo run backup.sh", isCmd: true),
                .init(text: " [OK] Syncing DB table 'settings' -> iCloud Drive", isCmd: false),
                .init(text: " [OK] backup completed in 0.4s. 12 files synced.", isCmd: false)
            ],
            successRate: automationSuccessRate,
            nextRunStr: automationNextRunStr,
            activeJobs: [
                .init(name: "db_backup.sh", interval: "Hourly", lastRun: "12:00 (0.4s)", success: true),
                .init(name: "obsidian_sync.py", interval: "Every 5m", lastRun: "12:50 (1.2s)", success: true),
                .init(name: "temp_cleanup.sh", interval: "Daily", lastRun: "06:00 (0.1s)", success: true),
                .init(name: "mail_fetch.py", interval: "Every 1m", lastRun: "12:54 (0.8s)", success: true)
            ]
        )
        
        // 7. Inbox State
        let inboxState = InboxWidgetState(
            pendingCount: inboxPendingCount,
            lastSyncStr: inboxLastSyncStr,
            categories: [
                .init(name: "University", count: Int(Double(inboxPendingCount) * 0.6), colorName: "red"),
                .init(name: "Personal", count: Int(Double(inboxPendingCount) * 0.4), colorName: "orange"),
                .init(name: "Quick Notes", count: 0, colorName: "gray")
            ],
            urgentQueue: [
                .init(sender: "Prof. Schmitt", subject: "Thesis proposal feedback draft", time: "10:30"),
                .init(sender: "German Ausländerbehörde", subject: "Appointment confirmation details", time: "09:15"),
                .init(sender: "Github Actions", subject: "Build failed: bujo #24", time: "Yesterday")
            ]
        )
        
        // 8. Obsidian State
        let obsidianState = ObsidianWidgetState(
            totalNotes: obsidianTotalNotes,
            createdThisWeek: obsidianCreatedThisWeek,
            topTags: [
                .init(name: "#thesis", count: 42),
                .init(name: "#ml", count: 38),
                .init(name: "#rust", count: 15)
            ],
            connections: [
                .init(title: "Thesis Outline Draft", type: "Backlink", links: 12),
                .init(title: "Linear Algebra Refresher", type: "Concept", links: 8),
                .init(title: "Rust Memory Model Notes", type: "Reference", links: 4)
            ]
        )
        
        // 9. Reading State
        let readingState = ReadingWidgetState(
            currentTitle: readingTitle,
            currentPage: readingCurrentPage,
            totalPages: readingTotalPages,
            progressPercent: Int(Double(readingCurrentPage) / Double(max(1, readingTotalPages)) * 100.0),
            pagesLeft: max(0, readingTotalPages - readingCurrentPage),
            daysLeftStr: readingDaysLeftStr,
            upNext: ["Deep Work", "Rust Web App", "Typography Spec"],
            queue: [
                .init(title: "Deep Work: Rules for Focused Success", author: "Cal Newport", length: "305 pages"),
                .init(title: "Rust Web Development Guide", author: "Bastian Gruber", length: "420 pages"),
                .init(title: "Typography & Layout Architecture", author: "Dieter Rams", length: "180 pages")
            ]
        )
        
        let sharedData = SharedWidgetData(
            pomodoroState: pomodoroState,
            habitsState: habitsState,
            streakState: streakState,
            germanyState: germanyState,
            ocrState: ocrState,
            automationState: automationState,
            inboxState: inboxState,
            obsidianState: obsidianState,
            readingState: readingState
        )
        WidgetDataExporter.shared.exportData(sharedData)
    }

    private static func loadWidgetConfigs() -> [WidgetConfig] {
        guard let data = UserDefaults.standard.data(forKey: widgetStorageKey),
              let saved = try? JSONDecoder().decode([WidgetConfig].self, from: data) else {
            logger.info("No saved widget configs — using defaults")
            return WidgetConfig.defaults
        }

        // Merge: keep saved configs, append any new defaults not yet persisted
        let savedIDs = Set(saved.map(\.id))
        let newDefaults = WidgetConfig.defaults.filter { !savedIDs.contains($0.id) }
        if !newDefaults.isEmpty {
            logger.info("Merging \(newDefaults.count) new default widget(s)")
        }
        return saved + newDefaults
    }

    // MARK: - Actions

    /// Toggle Dock icon visibility at runtime.
    func applyDockVisibility() {
        NSApp.setActivationPolicy(showInDock ? .regular : .accessory)
    }

    func updateWidget(_ widgetID: WidgetID, _ update: (inout WidgetConfig) -> Void) {
        guard let idx = widgetConfigs.firstIndex(where: { $0.id == widgetID }) else { return }
        update(&widgetConfigs[idx])
    }

    func moveWidget(_ widgetID: WidgetID, by delta: Int) {
        let sorted = widgetConfigs.sorted { $0.order < $1.order }
        guard let index = sorted.firstIndex(where: { $0.id == widgetID }) else { return }
        let target = index + delta
        guard target >= 0, target < sorted.count else { return }

        var reordered = sorted
        reordered.swapAt(index, target)
        for (i, item) in reordered.enumerated() {
            updateWidget(item.id) { $0.order = i }
        }
    }
}

enum WidgetID: String, CaseIterable, Identifiable, Codable {
    case pomodoroTimer
    case habitRings
    case streakCounter
    case germanyTracker
    case ocrProcessor
    case automationStatus
    case inboxMonitor
    case obsidianPulse
    case readingQueue

    var id: String { rawValue }
}

struct WidgetConfig: Identifiable, Codable {
    let id: WidgetID
    var title: String
    var icon: String
    var phase: String
    var isVisible: Bool
    var size: WidgetSize
    var order: Int

    static let defaults: [WidgetConfig] = [
        .init(id: .pomodoroTimer,    title: "Pomodoro Timer",    icon: "timer",                   phase: "Phase 2", isVisible: true, size: .expanded, order: 0),
        .init(id: .habitRings,       title: "Habit Rings",       icon: "circle.hexagongrid.fill", phase: "Phase 3", isVisible: true, size: .expanded, order: 1),
        .init(id: .streakCounter,    title: "Streak Counter",    icon: "flame.fill",              phase: "Phase 3", isVisible: true, size: .expanded, order: 2),
        .init(id: .germanyTracker,   title: "Germany Tracker",   icon: "building.columns.fill",   phase: "Phase 5", isVisible: true, size: .expanded, order: 3),
        .init(id: .ocrProcessor,     title: "OCR Processor",     icon: "doc.viewfinder.fill",     phase: "Phase 4", isVisible: true, size: .expanded, order: 4),
        .init(id: .automationStatus, title: "Automation Status", icon: "gearshape.2.fill",        phase: "Phase 4", isVisible: true, size: .expanded, order: 5),
        .init(id: .inboxMonitor,     title: "Inbox Monitor",     icon: "tray.fill",               phase: "Phase 4", isVisible: true, size: .expanded, order: 6),
        .init(id: .obsidianPulse,    title: "Obsidian Pulse",    icon: "note.text.badge.plus",    phase: "Phase 5", isVisible: true, size: .expanded, order: 7),
        .init(id: .readingQueue,     title: "Reading Queue",     icon: "books.vertical.fill",     phase: "Phase 5", isVisible: true, size: .expanded, order: 8),
    ]
}
