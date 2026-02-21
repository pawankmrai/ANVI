import Foundation

final class RecordParentalConsentUseCase {
    private let consentRepository: ConsentRepositoryProtocol
    private let biometricService: BiometricServiceProtocol

    init(
        consentRepository: ConsentRepositoryProtocol,
        biometricService: BiometricServiceProtocol
    ) {
        self.consentRepository = consentRepository
        self.biometricService = biometricService
    }

    func execute(
        profileID: UUID,
        pin: String,
        voiceDataOptIn: Bool,
        cloudAIOptIn: Bool,
        dataRegion: String = "IN"
    ) async throws {
        guard pin.count == 4, pin.allSatisfy(\.isNumber) else {
            throw ValidationError.invalidPIN
        }

        let pinHash = biometricService.hashPIN(pin)
        let record = ParentalConsentRecord(
            profileID: profileID,
            consentVersion: AppConstants.Consent.currentVersion,
            consentGrantedAt: Date(),
            voiceDataOptIn: voiceDataOptIn,
            cloudAIOptIn: cloudAIOptIn,
            dataRegion: dataRegion,
            pinHash: pinHash
        )

        try await consentRepository.saveConsent(record)
    }
}
