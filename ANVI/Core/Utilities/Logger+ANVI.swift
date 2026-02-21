import OSLog

extension Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.anvi.app"

    static let app = Logger(subsystem: subsystem, category: "App")
    static let navigation = Logger(subsystem: subsystem, category: "Navigation")
    static let speech = Logger(subsystem: subsystem, category: "Speech")
    static let recognition = Logger(subsystem: subsystem, category: "SpeechRecognition")
    static let avatar = Logger(subsystem: subsystem, category: "Avatar")
    static let ml = Logger(subsystem: subsystem, category: "ML")
    static let persistence = Logger(subsystem: subsystem, category: "Persistence")
    static let encryption = Logger(subsystem: subsystem, category: "Encryption")
    static let rewards = Logger(subsystem: subsystem, category: "Rewards")
    static let screenTime = Logger(subsystem: subsystem, category: "ScreenTime")
    static let privacy = Logger(subsystem: subsystem, category: "Privacy")
    static let parent = Logger(subsystem: subsystem, category: "ParentDashboard")
}
