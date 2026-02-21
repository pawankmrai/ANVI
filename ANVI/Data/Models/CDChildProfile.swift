import SwiftData
import Foundation

@Model
final class CDChildProfile {
    @Attribute(.unique) var id: UUID
    var encryptedName: String       // AES-256 encrypted
    var avatarIdentifier: String
    var ageGroup: String
    var languageCode: String
    var totalStars: Int
    var screenTimeLimitMinutes: Int
    var difficultyLevel: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \CDLessonProgress.profile)
    var lessonProgress: [CDLessonProgress]

    @Relationship(deleteRule: .cascade, inverse: \CDDailyActivity.profile)
    var dailyActivity: [CDDailyActivity]

    @Relationship(deleteRule: .cascade, inverse: \CDReward.profile)
    var rewards: [CDReward]

    @Relationship(deleteRule: .cascade, inverse: \CDParentalConsent.profile)
    var consent: CDParentalConsent?

    @Relationship(deleteRule: .cascade, inverse: \CDParentSettings.profile)
    var settings: CDParentSettings?

    init(
        id: UUID = UUID(),
        encryptedName: String,
        avatarIdentifier: String,
        ageGroup: String,
        languageCode: String,
        totalStars: Int = 0,
        screenTimeLimitMinutes: Int = AppConstants.ScreenTime.defaultDailyLimitMinutes,
        difficultyLevel: String = "beginner",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.encryptedName = encryptedName
        self.avatarIdentifier = avatarIdentifier
        self.ageGroup = ageGroup
        self.languageCode = languageCode
        self.totalStars = totalStars
        self.screenTimeLimitMinutes = screenTimeLimitMinutes
        self.difficultyLevel = difficultyLevel
        self.createdAt = createdAt
        self.lessonProgress = []
        self.dailyActivity = []
        self.rewards = []
    }
}
