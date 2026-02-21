import Foundation

protocol ConsentRepositoryProtocol {
    func saveConsent(_ consent: ParentalConsentRecord) async throws
    func fetchConsent(for profileID: UUID) async throws -> ParentalConsentRecord?
    func hasValidConsent(for profileID: UUID) async throws -> Bool
    func updatePrivacySettings(voiceOptIn: Bool, cloudAIOptIn: Bool, for profileID: UUID) async throws
}

struct ParentalConsentRecord {
    let profileID: UUID
    let consentVersion: String
    let consentGrantedAt: Date
    var voiceDataOptIn: Bool
    var cloudAIOptIn: Bool
    let dataRegion: String
    let pinHash: String
}
