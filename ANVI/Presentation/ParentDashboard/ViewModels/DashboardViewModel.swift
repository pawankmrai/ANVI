import Foundation
import Observation

@Observable
@MainActor
final class DashboardViewModel {
    var weeklyProgress: WeeklyProgress?
    var childProfile: ChildProfile?
    var parentSettings: ParentSettings?
    var consent: ParentalConsentRecord?
    var isLoading = false
    var errorMessage: String?
    var showDeleteConfirmation = false

    private let fetchProgressUseCase: FetchWeeklyProgressUseCase
    private let profileRepository: ChildProfileRepositoryProtocol
    private let settingsRepository: ParentSettingsRepositoryProtocol
    private let consentRepository: ConsentRepositoryProtocol
    private let deleteUseCase: DeleteChildDataUseCase
    private let updateScreenTimeUseCase: UpdateScreenTimeLimitUseCase

    init(
        fetchProgressUseCase: FetchWeeklyProgressUseCase,
        profileRepository: ChildProfileRepositoryProtocol,
        settingsRepository: ParentSettingsRepositoryProtocol,
        consentRepository: ConsentRepositoryProtocol,
        deleteUseCase: DeleteChildDataUseCase,
        updateScreenTimeUseCase: UpdateScreenTimeLimitUseCase
    ) {
        self.fetchProgressUseCase = fetchProgressUseCase
        self.profileRepository = profileRepository
        self.settingsRepository = settingsRepository
        self.consentRepository = consentRepository
        self.deleteUseCase = deleteUseCase
        self.updateScreenTimeUseCase = updateScreenTimeUseCase
    }

    func onAppear() {
        Task { await loadAll() }
    }

    private func loadAll() async {
        isLoading = true
        do {
            childProfile = try await profileRepository.fetch()
            guard let profile = childProfile else { isLoading = false; return }
            async let progress = fetchProgressUseCase.execute(for: profile.id)
            async let settings = settingsRepository.fetchSettings(for: profile.id)
            async let consentRecord = consentRepository.fetchConsent(for: profile.id)
            (weeklyProgress, parentSettings, consent) = try await (progress, settings, consentRecord)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func updateScreenTimeLimit(_ minutes: Int) {
        guard let profile = childProfile else { return }
        Task {
            try? await updateScreenTimeUseCase.execute(minutes: minutes, for: profile.id)
            parentSettings?.screenTimeLimitMinutes = minutes
        }
    }

    func updatePrivacySettings(voiceOptIn: Bool, cloudAIOptIn: Bool) {
        guard let profile = childProfile else { return }
        Task {
            try? await consentRepository.updatePrivacySettings(
                voiceOptIn: voiceOptIn,
                cloudAIOptIn: cloudAIOptIn,
                for: profile.id
            )
        }
    }

    func deleteAllData() async {
        guard let profile = childProfile else { return }
        try? await deleteUseCase.execute(profileID: profile.id)
    }

    var childName: String { childProfile?.name ?? "Your Child" }
    var totalStars: Int { childProfile?.totalStars ?? 0 }
    var weeklyStars: Int { weeklyProgress?.totalStars ?? 0 }
    var weeklyMinutes: Int { weeklyProgress?.totalMinutes ?? 0 }
}
