import Foundation

// MARK: - Shared Payload

public struct SharedWidgetData: Codable {
    public var pomodoroState: PomodoroWidgetState?
    public var habitsState: HabitsWidgetState?
    public var streakState: StreakWidgetState?
    public var germanyState: GermanyWidgetState?
    public var ocrState: OCRWidgetState?
    public var automationState: AutomationWidgetState?
    public var inboxState: InboxWidgetState?
    public var obsidianState: ObsidianWidgetState?
    public var readingState: ReadingWidgetState?
    
    public init(
        pomodoroState: PomodoroWidgetState? = nil,
        habitsState: HabitsWidgetState? = nil,
        streakState: StreakWidgetState? = nil,
        germanyState: GermanyWidgetState? = nil,
        ocrState: OCRWidgetState? = nil,
        automationState: AutomationWidgetState? = nil,
        inboxState: InboxWidgetState? = nil,
        obsidianState: ObsidianWidgetState? = nil,
        readingState: ReadingWidgetState? = nil
    ) {
        self.pomodoroState = pomodoroState
        self.habitsState = habitsState
        self.streakState = streakState
        self.germanyState = germanyState
        self.ocrState = ocrState
        self.automationState = automationState
        self.inboxState = inboxState
        self.obsidianState = obsidianState
        self.readingState = readingState
    }
    
    public static func load() -> SharedWidgetData {
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsURL.appendingPathComponent("BujoWidgetData.json")
        
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(SharedWidgetData.self, from: data) else {
            return SharedWidgetData()
        }
        return decoded
    }
}

// MARK: - 1. Pomodoro State

public struct PomodoroWidgetState: Codable {
    public var phase: String
    public var timeRemainingStr: String
    public var progress: Double
    public var currentSession: Int
    public var totalSessions: Int
    public var subtitle: String
    public var isRunning: Bool
    /// Wall-clock time the running timer will hit zero. nil when paused/idle.
    /// Lets the widget render a live countdown without per-second app pings.
    public var endDate: Date?
    /// Length of the current block in seconds — used to derive ring progress.
    public var initialDuration: Double

    public init(phase: String, timeRemainingStr: String, progress: Double, currentSession: Int, totalSessions: Int, subtitle: String, isRunning: Bool, endDate: Date? = nil, initialDuration: Double = 1500) {
        self.phase = phase
        self.timeRemainingStr = timeRemainingStr
        self.progress = progress
        self.currentSession = currentSession
        self.totalSessions = totalSessions
        self.subtitle = subtitle
        self.isRunning = isRunning
        self.endDate = endDate
        self.initialDuration = initialDuration
    }

    /// True when the current phase is a short or long break.
    public var isBreak: Bool {
        phase == "shortBreak" || phase == "longBreak"
    }
}

// MARK: - 2. Habits State

public struct HabitsWidgetState: Codable {
    public struct HabitItem: Codable {
        public var name: String
        public var progress: Double
        public var streak: Int
        public var colorName: String // "green", "cyan", "purple", "orange"
        
        public init(name: String, progress: Double, streak: Int, colorName: String) {
            self.name = name
            self.progress = progress
            self.streak = streak
            self.colorName = colorName
        }
    }
    public var overallRate: Double
    public var habits: [HabitItem]
    
    public init(overallRate: Double, habits: [HabitItem]) {
        self.overallRate = overallRate
        self.habits = habits
    }
}

// MARK: - 3. Streak State

public struct StreakWidgetState: Codable {
    public var currentStreak: Int
    public var bestStreak: Int
    public var consistencyRate: Double
    public var history28Days: [Bool]
    public var history90Days: [Bool]
    
    public init(currentStreak: Int, bestStreak: Int, consistencyRate: Double, history28Days: [Bool], history90Days: [Bool]) {
        self.currentStreak = currentStreak
        self.bestStreak = bestStreak
        self.consistencyRate = consistencyRate
        self.history28Days = history28Days
        self.history90Days = history90Days
    }
}

// MARK: - 4. Germany State

public struct GermanyWidgetState: Codable {
    public struct Requirement: Codable {
        public var text: String
        public var checked: Bool
        public init(text: String, checked: Bool) {
            self.text = text
            self.checked = checked
        }
    }
    public var daysToPR: Int
    public var progressPercent: Int
    public var nextMilestone: String
    public var requirements: [Requirement]
    
    public init(daysToPR: Int, progressPercent: Int, nextMilestone: String, requirements: [Requirement]) {
        self.daysToPR = daysToPR
        self.progressPercent = progressPercent
        self.nextMilestone = nextMilestone
        self.requirements = requirements
    }
}

// MARK: - 5. OCR State

public struct OCRWidgetState: Codable {
    public struct RecentDoc: Codable {
        public var name: String
        public var words: String
        public var time: String
        public init(name: String, words: String, time: String) {
            self.name = name
            self.words = words
            self.time = time
        }
    }
    public var status: String // e.g. "ACTIVE", "IDLE"
    public var queueCount: Int
    public var engineStatus: String // e.g. "Ready"
    public var currentFile: String
    public var progress: Double
    public var wordCount: Int
    public var confidence: String
    public var languages: String
    public var syncStatus: String
    public var recentDocs: [RecentDoc]
    
    public init(status: String, queueCount: Int, engineStatus: String, currentFile: String, progress: Double, wordCount: Int, confidence: String, languages: String, syncStatus: String, recentDocs: [RecentDoc]) {
        self.status = status
        self.queueCount = queueCount
        self.engineStatus = engineStatus
        self.currentFile = currentFile
        self.progress = progress
        self.wordCount = wordCount
        self.confidence = confidence
        self.languages = languages
        self.syncStatus = syncStatus
        self.recentDocs = recentDocs
    }
}

// MARK: - 6. Automation State

public struct AutomationWidgetState: Codable {
    public struct ConsoleLine: Codable {
        public var text: String
        public var isCmd: Bool
        public init(text: String, isCmd: Bool) {
            self.text = text
            self.isCmd = isCmd
        }
    }
    public struct CronJob: Codable {
        public var name: String
        public var interval: String
        public var lastRun: String
        public var success: Bool
        public init(name: String, interval: String, lastRun: String, success: Bool) {
            self.name = name
            self.interval = interval
            self.lastRun = lastRun
            self.success = success
        }
    }
    public var statusText: String // e.g. "CRON: OK"
    public var lastRunStr: String
    public var systemStatus: String // e.g. "All systems nominal"
    public var isSystemNominal: Bool
    public var activeJobsCount: Int
    public var consoleLines: [ConsoleLine]
    public var successRate: String // e.g. "100%"
    public var nextRunStr: String
    public var activeJobs: [CronJob]
    
    public init(statusText: String, lastRunStr: String, systemStatus: String, isSystemNominal: Bool, activeJobsCount: Int, consoleLines: [ConsoleLine], successRate: String, nextRunStr: String, activeJobs: [CronJob]) {
        self.statusText = statusText
        self.lastRunStr = lastRunStr
        self.systemStatus = systemStatus
        self.isSystemNominal = isSystemNominal
        self.activeJobsCount = activeJobsCount
        self.consoleLines = consoleLines
        self.successRate = successRate
        self.nextRunStr = nextRunStr
        self.activeJobs = activeJobs
    }
}

// MARK: - 7. Inbox State

public struct InboxWidgetState: Codable {
    public struct CategoryItem: Codable {
        public var name: String
        public var count: Int
        public var colorName: String // "red", "orange", "gray"
        public init(name: String, count: Int, colorName: String) {
            self.name = name
            self.count = count
            self.colorName = colorName
        }
    }
    public struct UrgentItem: Codable {
        public var sender: String
        public var subject: String
        public var time: String
        public init(sender: String, subject: String, time: String) {
            self.sender = sender
            self.subject = subject
            self.time = time
        }
    }
    public var pendingCount: Int
    public var lastSyncStr: String
    public var categories: [CategoryItem]
    public var urgentQueue: [UrgentItem]
    
    public init(pendingCount: Int, lastSyncStr: String, categories: [CategoryItem], urgentQueue: [UrgentItem]) {
        self.pendingCount = pendingCount
        self.lastSyncStr = lastSyncStr
        self.categories = categories
        self.urgentQueue = urgentQueue
    }
}

// MARK: - 8. Obsidian State

public struct ObsidianWidgetState: Codable {
    public struct TagItem: Codable {
        public var name: String
        public var count: Int
        public init(name: String, count: Int) {
            self.name = name
            self.count = count
        }
    }
    public struct LinkItem: Codable {
        public var title: String
        public var type: String
        public var links: Int
        public init(title: String, type: String, links: Int) {
            self.title = title
            self.type = type
            self.links = links
        }
    }
    public var totalNotes: Int
    public var createdThisWeek: Int
    public var topTags: [TagItem]
    public var connections: [LinkItem]
    
    public init(totalNotes: Int, createdThisWeek: Int, topTags: [TagItem], connections: [LinkItem]) {
        self.totalNotes = totalNotes
        self.createdThisWeek = createdThisWeek
        self.topTags = topTags
        self.connections = connections
    }
}

// MARK: - 9. Reading State

public struct ReadingWidgetState: Codable {
    public struct QueueBook: Codable {
        public var title: String
        public var author: String
        public var length: String
        public init(title: String, author: String, length: String) {
            self.title = title
            self.author = author
            self.length = length
        }
    }
    public var currentTitle: String
    public var currentPage: Int
    public var totalPages: Int
    public var progressPercent: Int
    public var pagesLeft: Int
    public var daysLeftStr: String // e.g. "Est. 12 days left"
    public var upNext: [String] // Array of book titles
    public var queue: [QueueBook]
    
    public init(currentTitle: String, currentPage: Int, totalPages: Int, progressPercent: Int, pagesLeft: Int, daysLeftStr: String, upNext: [String], queue: [QueueBook]) {
        self.currentTitle = currentTitle
        self.currentPage = currentPage
        self.totalPages = totalPages
        self.progressPercent = progressPercent
        self.pagesLeft = pagesLeft
        self.daysLeftStr = daysLeftStr
        self.upNext = upNext
        self.queue = queue
    }
}

// MARK: - Utilities

public extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
