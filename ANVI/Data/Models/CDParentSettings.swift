import SwiftData
import Foundation

@Model
final class CDParentSettings {
    @Attribute(.unique) var id: UUID
    var screenTimeLimitMinutes: Int
    var languageCode: String
    var difficultyOverride: String?
    var cloudAIEnabled: Bool
    var voiceDataEnabled: Bool
    var lastModifiedAt: Date
    var profile: CDChildProfile?

    init(
        id: UUID = UUID(),
        screenTimeLimitMinutes: Int = AppConstants.ScreenTime.defaultDailyLimitMinutes,
        languageCode: String = "en",
        difficultyOverride: String? = nil,
        cloudAIEnabled: Bool = false,
        voiceDataEnabled: Bool = false,
        lastModifiedAt: Date = Date()
    ) {
        self.id = id
        self.screenTimeLimitMinutes = screenTimeLimitMinutes
        self.languageCode = languageCode
        self.difficultyOverride = difficultyOverride
        self.cloudAIEnabled = cloudAIEnabled
        self.voiceDataEnabled = voiceDataEnabled
        self.lastModifiedAt = lastModifiedAt
    }
}
