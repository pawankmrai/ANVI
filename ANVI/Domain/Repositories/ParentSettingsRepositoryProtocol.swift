import Foundation

protocol ParentSettingsRepositoryProtocol {
    func fetchSettings(for profileID: UUID) async throws -> ParentSettings
    func saveSettings(_ settings: ParentSettings) async throws
}

struct ParentSettings {
    let profileID: UUID
    var screenTimeLimitMinutes: Int
    var languageCode: String
    var difficultyOverride: String?
    var cloudAIEnabled: Bool
    var voiceDataEnabled: Bool
}
