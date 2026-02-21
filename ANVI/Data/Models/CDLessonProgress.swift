import SwiftData
import Foundation

@Model
final class CDLessonProgress {
    @Attribute(.unique) var id: UUID
    var moduleType: String          // "read", "write", "draw"
    var lessonIdentifier: String
    var completedAt: Date?
    var accuracyScore: Double
    var starsEarned: Int
    var attemptCount: Int
    var profile: CDChildProfile?

    init(
        id: UUID = UUID(),
        moduleType: String,
        lessonIdentifier: String,
        completedAt: Date? = nil,
        accuracyScore: Double = 0,
        starsEarned: Int = 0,
        attemptCount: Int = 1
    ) {
        self.id = id
        self.moduleType = moduleType
        self.lessonIdentifier = lessonIdentifier
        self.completedAt = completedAt
        self.accuracyScore = accuracyScore
        self.starsEarned = starsEarned
        self.attemptCount = attemptCount
    }
}
