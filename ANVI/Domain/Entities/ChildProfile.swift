import Foundation

struct ChildProfile: Identifiable, Equatable {
    let id: UUID
    var name: String
    var avatarIdentifier: String
    var ageGroup: String
    var languageCode: String
    var totalStars: Int
    var screenTimeLimitMinutes: Int
    var difficultyLevel: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        avatarIdentifier: String = "avatar_robot",
        ageGroup: String = AppConstants.AgeGroup.early,
        languageCode: String = "en",
        totalStars: Int = 0,
        screenTimeLimitMinutes: Int = AppConstants.ScreenTime.defaultDailyLimitMinutes,
        difficultyLevel: String = "beginner",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.avatarIdentifier = avatarIdentifier
        self.ageGroup = ageGroup
        self.languageCode = languageCode
        self.totalStars = totalStars
        self.screenTimeLimitMinutes = screenTimeLimitMinutes
        self.difficultyLevel = difficultyLevel
        self.createdAt = createdAt
    }
}

enum AgeGroup: String, CaseIterable {
    case early = "3-5"
    case middle = "6-8"
    case upper = "9-11"

    var displayName: String {
        switch self {
        case .early: "Ages 3–5 (LKG–UKG)"
        case .middle: "Ages 6–8 (Grade 1–3)"
        case .upper: "Ages 9–11 (Grade 4–5)"
        }
    }

    var defaultDifficulty: String {
        switch self {
        case .early: "beginner"
        case .middle: "intermediate"
        case .upper: "advanced"
        }
    }
}
