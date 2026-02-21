import SwiftData
import Foundation

final class ConsentRepository: ConsentRepositoryProtocol {
    private let modelContext: ModelContext
    private let encryptionService: EncryptionServiceProtocol

    init(modelContext: ModelContext, encryptionService: EncryptionServiceProtocol) {
        self.modelContext = modelContext
        self.encryptionService = encryptionService
    }

    func saveConsent(_ consent: ParentalConsentRecord) async throws {
        let profileDescriptor = FetchDescriptor<CDChildProfile>(
            predicate: #Predicate { $0.id == consent.profileID }
        )
        guard let profile = try modelContext.fetch(profileDescriptor).first else { return }

        let encryptedHash = try encryptionService.encryptString(consent.pinHash)
        let cd = CDParentalConsent(
            consentVersion: consent.consentVersion,
            consentGrantedAt: consent.consentGrantedAt,
            voiceDataOptIn: consent.voiceDataOptIn,
            cloudAIOptIn: consent.cloudAIOptIn,
            dataRegion: consent.dataRegion,
            encryptedPINHash: encryptedHash
        )
        cd.profile = profile
        modelContext.insert(cd)
        try modelContext.save()
    }

    func fetchConsent(for profileID: UUID) async throws -> ParentalConsentRecord? {
        let descriptor = FetchDescriptor<CDParentalConsent>(
            predicate: #Predicate { $0.profile?.id == profileID }
        )
        guard let cd = try modelContext.fetch(descriptor).first else { return nil }
        let pinHash = try encryptionService.decryptString(cd.encryptedPINHash)
        return ParentalConsentRecord(
            profileID: profileID,
            consentVersion: cd.consentVersion,
            consentGrantedAt: cd.consentGrantedAt,
            voiceDataOptIn: cd.voiceDataOptIn,
            cloudAIOptIn: cd.cloudAIOptIn,
            dataRegion: cd.dataRegion,
            pinHash: pinHash
        )
    }

    func hasValidConsent(for profileID: UUID) async throws -> Bool {
        let consent = try await fetchConsent(for: profileID)
        return consent?.consentVersion == AppConstants.Consent.currentVersion
    }

    func updatePrivacySettings(voiceOptIn: Bool, cloudAIOptIn: Bool, for profileID: UUID) async throws {
        let descriptor = FetchDescriptor<CDParentalConsent>(
            predicate: #Predicate { $0.profile?.id == profileID }
        )
        guard let cd = try modelContext.fetch(descriptor).first else { return }
        cd.voiceDataOptIn = voiceOptIn
        cd.cloudAIOptIn = cloudAIOptIn
        try modelContext.save()
    }
}
