import Foundation

final class FetchWeeklyProgressUseCase {
    private let progressRepository: ProgressRepositoryProtocol

    init(progressRepository: ProgressRepositoryProtocol) {
        self.progressRepository = progressRepository
    }

    func execute(for profileID: UUID) async throws -> WeeklyProgress {
        try await progressRepository.fetchWeeklyProgress(for: profileID)
    }
}

final class UpdateScreenTimeLimitUseCase {
    private let settingsRepository: ParentSettingsRepositoryProtocol

    init(settingsRepository: ParentSettingsRepositoryProtocol) {
        self.settingsRepository = settingsRepository
    }

    func execute(minutes: Int, for profileID: UUID) async throws {
        var settings = try await settingsRepository.fetchSettings(for: profileID)
        settings.screenTimeLimitMinutes = max(
            AppConstants.ScreenTime.minimumLimitMinutes,
            min(AppConstants.ScreenTime.maximumLimitMinutes, minutes)
        )
        try await settingsRepository.saveSettings(settings)
    }
}

final class DeleteChildDataUseCase {
    private let profileRepository: ChildProfileRepositoryProtocol
    private let coordinator: NavigationCoordinator

    init(
        profileRepository: ChildProfileRepositoryProtocol,
        coordinator: NavigationCoordinator
    ) {
        self.profileRepository = profileRepository
        self.coordinator = coordinator
    }

    @MainActor
    func execute(profileID: UUID) async throws {
        try await profileRepository.delete(profileID)
        coordinator.resetOnboarding()
    }
}

final class ValidateParentPINUseCase {
    private let consentRepository: ConsentRepositoryProtocol
    private let biometricService: BiometricServiceProtocol

    init(
        consentRepository: ConsentRepositoryProtocol,
        biometricService: BiometricServiceProtocol
    ) {
        self.consentRepository = consentRepository
        self.biometricService = biometricService
    }

    func execute(pin: String, profileID: UUID) async throws -> Bool {
        let consent = try await consentRepository.fetchConsent(for: profileID)
        guard let consent else { return false }
        return biometricService.validatePIN(pin, storedHash: consent.pinHash)
    }

    func executeBiometric(reason: String) async throws -> Bool {
        try await biometricService.authenticate(reason: reason)
    }
}
