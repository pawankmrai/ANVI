import SwiftData
import Foundation

final class ParentSettingsRepository: ParentSettingsRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchSettings(for profileID: UUID) async throws -> ParentSettings {
        let descriptor = FetchDescriptor<CDParentSettings>(
            predicate: #Predicate { $0.profile?.id == profileID }
        )
        if let cd = try modelContext.fetch(descriptor).first {
            return ParentSettings(
                profileID: profileID,
                screenTimeLimitMinutes: cd.screenTimeLimitMinutes,
                languageCode: cd.languageCode,
                difficultyOverride: cd.difficultyOverride,
                cloudAIEnabled: cd.cloudAIEnabled,
                voiceDataEnabled: cd.voiceDataEnabled
            )
        }
        // Return defaults if no settings saved yet
        return ParentSettings(
            profileID: profileID,
            screenTimeLimitMinutes: AppConstants.ScreenTime.defaultDailyLimitMinutes,
            languageCode: "en",
            difficultyOverride: nil,
            cloudAIEnabled: false,
            voiceDataEnabled: false
        )
    }

    func saveSettings(_ settings: ParentSettings) async throws {
        let profileDescriptor = FetchDescriptor<CDChildProfile>(
            predicate: #Predicate { $0.id == settings.profileID }
        )
        guard let profile = try modelContext.fetch(profileDescriptor).first else { return }

        let descriptor = FetchDescriptor<CDParentSettings>(
            predicate: #Predicate { $0.profile?.id == settings.profileID }
        )
        if let existing = try modelContext.fetch(descriptor).first {
            existing.screenTimeLimitMinutes = settings.screenTimeLimitMinutes
            existing.languageCode = settings.languageCode
            existing.difficultyOverride = settings.difficultyOverride
            existing.cloudAIEnabled = settings.cloudAIEnabled
            existing.voiceDataEnabled = settings.voiceDataEnabled
            existing.lastModifiedAt = Date()
        } else {
            let cd = CDParentSettings(
                screenTimeLimitMinutes: settings.screenTimeLimitMinutes,
                languageCode: settings.languageCode,
                difficultyOverride: settings.difficultyOverride,
                cloudAIEnabled: settings.cloudAIEnabled,
                voiceDataEnabled: settings.voiceDataEnabled
            )
            cd.profile = profile
            modelContext.insert(cd)
        }
        try modelContext.save()
    }
}
