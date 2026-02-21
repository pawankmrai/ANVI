import Foundation

struct LessonProgress: Identifiable {
    let id: UUID
    let moduleType: String          // "read", "write", "draw"
    let lessonIdentifier: String
    var completedAt: Date?
    var accuracyScore: Double       // 0.0 – 100.0
    var starsEarned: Int            // 0–3
    var attemptCount: Int

    var isCompleted: Bool { completedAt != nil }
}

struct DailyActivity: Identifiable {
    let id: UUID
    let date: Date
    var totalMinutes: Int
    var readLessonsCompleted: Int
    var writeLessonsCompleted: Int
    var drawLessonsCompleted: Int
    var starsEarned: Int

    var totalLessonsCompleted: Int {
        readLessonsCompleted + writeLessonsCompleted + drawLessonsCompleted
    }
}

struct WeeklyProgress {
    let week: Date                  // Start of week (Monday)
    let days: [DailyActivity]
    let totalStars: Int
    let totalMinutes: Int
    let moduleBreakdown: ModuleBreakdown
    let strongestModule: String?
    let improvementAreas: [String]
}

struct ModuleBreakdown {
    let readLessons: Int
    let writeLessons: Int
    let drawLessons: Int
    let readAccuracy: Double
    let writeAccuracy: Double
    let drawAccuracy: Double
}

struct SpeechResult {
    let transcript: String
    let confidence: Double
    let pronunciationScore: Double  // 0.0 – 1.0 compared to expected
}
