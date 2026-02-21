import SwiftUI
import SwiftData

/// Centralized dependency injection container.
/// Owns all service and repository instances; passed into views via environment or init injection.
@MainActor
final class ServiceContainer {

    // MARK: - Shared / Singleton
    static let shared = ServiceContainer()

    // MARK: - SwiftData
    let modelContainer: ModelContainer = ANVIModelContainer.shared.modelContainer

    // MARK: - Services
    let encryptionService: any EncryptionServiceProtocol
    let biometricService: any BiometricServiceProtocol
    let speechService: any SpeechServiceProtocol
    let speechRecognitionService: any SpeechRecognitionServiceProtocol
    let avatarService: any AvatarServiceProtocol
    let mlService: any MLServiceProtocol
    let screenTimeService: ScreenTimeService

    // MARK: - Repositories
    let childProfileRepository: any ChildProfileRepositoryProtocol
    let lessonRepository: any LessonRepositoryProtocol
    let progressRepository: any ProgressRepositoryProtocol
    let rewardsRepository: any RewardsRepositoryProtocol
    let consentRepository: any ConsentRepositoryProtocol
    let parentSettingsRepository: any ParentSettingsRepositoryProtocol

    // MARK: - Use Cases
    let createChildProfileUseCase: CreateChildProfileUseCase
    let recordParentalConsentUseCase: RecordParentalConsentUseCase
    let recordLessonProgressUseCase: RecordLessonProgressUseCase
    let awardStarsUseCase: AwardStarsUseCase
    let unlockBadgeUseCase: UnlockBadgeUseCase
    let validateParentPINUseCase: ValidateParentPINUseCase
    let deleteChildDataUseCase: DeleteChildDataUseCase
    let fetchWeeklyProgressUseCase: FetchWeeklyProgressUseCase
    let updateScreenTimeLimitUseCase: UpdateScreenTimeLimitUseCase

    // MARK: - Init
    private init() {
        let context = ANVIModelContainer.shared.modelContainer.mainContext

        // Services
        let enc = EncryptionService()
        self.encryptionService = enc
        self.biometricService = BiometricService()
        self.speechService = SpeechService()
        self.speechRecognitionService = SpeechRecognitionService()
        self.avatarService = AvatarService()
        self.mlService = MLService()
        self.screenTimeService = ScreenTimeService()

        // Repositories
        let childRepo = ChildProfileRepository(context: context, encryptionService: enc)
        let lessonRepo = LessonRepository()
        let progressRepo = ProgressRepository(context: context)
        let rewardsRepo = RewardsRepository(context: context)
        let consentRepo = ConsentRepository(context: context, encryptionService: enc)
        let settingsRepo = ParentSettingsRepository(context: context)

        self.childProfileRepository = childRepo
        self.lessonRepository = lessonRepo
        self.progressRepository = progressRepo
        self.rewardsRepository = rewardsRepo
        self.consentRepository = consentRepo
        self.parentSettingsRepository = settingsRepo

        // Use Cases
        self.createChildProfileUseCase = CreateChildProfileUseCase(repository: childRepo)
        self.recordParentalConsentUseCase = RecordParentalConsentUseCase(
            repository: consentRepo,
            biometricService: BiometricService()
        )
        self.recordLessonProgressUseCase = RecordLessonProgressUseCase(
            progressRepository: progressRepo,
            childRepository: childRepo
        )
        let awardUC = AwardStarsUseCase(
            childRepository: childRepo,
            rewardsRepository: rewardsRepo
        )
        self.awardStarsUseCase = awardUC
        self.unlockBadgeUseCase = UnlockBadgeUseCase(rewardsRepository: rewardsRepo)
        self.validateParentPINUseCase = ValidateParentPINUseCase(
            consentRepository: consentRepo,
            biometricService: BiometricService()
        )
        self.deleteChildDataUseCase = DeleteChildDataUseCase(
            childRepository: childRepo,
            progressRepository: progressRepo,
            rewardsRepository: rewardsRepo,
            consentRepository: consentRepo
        )
        self.fetchWeeklyProgressUseCase = FetchWeeklyProgressUseCase(
            progressRepository: progressRepo
        )
        self.updateScreenTimeLimitUseCase = UpdateScreenTimeLimitUseCase(
            settingsRepository: settingsRepo
        )
    }

    // MARK: - ViewModel Factories

    func makeOnboardingViewModel() -> OnboardingViewModel {
        OnboardingViewModel(
            createProfileUseCase: createChildProfileUseCase,
            recordConsentUseCase: recordParentalConsentUseCase
        )
    }

    func makeHomeViewModel(profileID: UUID) -> HomeViewModel {
        HomeViewModel(
            profileID: profileID,
            childRepository: childProfileRepository,
            screenTimeService: screenTimeService,
            avatarService: avatarService
        )
    }

    func makeAvatarViewModel() -> AvatarViewModel {
        AvatarViewModel(
            avatarService: avatarService,
            speechService: speechService
        )
    }

    func makeParentGateViewModel() -> ParentGateViewModel {
        ParentGateViewModel(validatePINUseCase: validateParentPINUseCase)
    }

    func makeDashboardViewModel(profileID: UUID) -> DashboardViewModel {
        DashboardViewModel(
            profileID: profileID,
            fetchWeeklyProgressUseCase: fetchWeeklyProgressUseCase,
            updateScreenTimeLimitUseCase: updateScreenTimeLimitUseCase,
            deleteChildDataUseCase: deleteChildDataUseCase,
            childRepository: childProfileRepository,
            settingsRepository: parentSettingsRepository
        )
    }

    func makePhonicsLessonViewModel(lessonID: String, profileID: UUID) -> PhonicsLessonViewModel {
        PhonicsLessonViewModel(
            lessonID: lessonID,
            lessonRepository: lessonRepository,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            speechService: speechService,
            avatarService: avatarService,
            profileID: profileID
        )
    }

    func makeStoryReaderViewModel(storyID: String, profileID: UUID) -> StoryReaderViewModel {
        StoryReaderViewModel(
            storyID: storyID,
            lessonRepository: lessonRepository,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            speechService: speechService,
            profileID: profileID
        )
    }

    func makePronunciationFeedbackViewModel(expectedText: String, profileID: UUID) -> PronunciationFeedbackViewModel {
        PronunciationFeedbackViewModel(
            expectedText: expectedText,
            speechRecognitionService: speechRecognitionService,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            avatarService: avatarService,
            profileID: profileID
        )
    }

    func makeLetterTracingViewModel(letter: String, profileID: UUID) -> LetterTracingViewModel {
        LetterTracingViewModel(
            letter: letter,
            lessonRepository: lessonRepository,
            mlService: mlService,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            speechService: speechService,
            avatarService: avatarService,
            profileID: profileID
        )
    }

    func makeWordWritingViewModel(profileID: UUID) -> WordWritingViewModel {
        WordWritingViewModel(
            lessonRepository: lessonRepository,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            speechService: speechService,
            profileID: profileID
        )
    }

    func makeSentenceWritingViewModel(profileID: UUID) -> SentenceWritingViewModel {
        SentenceWritingViewModel(
            lessonRepository: lessonRepository,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            speechService: speechService,
            profileID: profileID
        )
    }

    func makeFreeDrawingViewModel(profileID: UUID) -> FreeDrawingViewModel {
        FreeDrawingViewModel(
            mlService: mlService,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            profileID: profileID
        )
    }

    func makeGuidedDrawingViewModel(taskID: String, profileID: UUID) -> GuidedDrawingViewModel {
        GuidedDrawingViewModel(
            taskID: taskID,
            lessonRepository: lessonRepository,
            mlService: mlService,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            profileID: profileID
        )
    }

    func makeRewardsViewModel(profileID: UUID) -> RewardsViewModel {
        RewardsViewModel(
            profileID: profileID,
            rewardsRepository: rewardsRepository,
            childRepository: childProfileRepository
        )
    }

    func makeDrawModuleViewModel(profileID: UUID) -> DrawModuleViewModel {
        DrawModuleViewModel(
            profileID: profileID,
            lessonRepository: lessonRepository
        )
    }

    func makeWordRecognitionViewModel(wordID: String, profileID: UUID) -> WordRecognitionViewModel {
        WordRecognitionViewModel(
            wordID: wordID,
            lessonRepository: lessonRepository,
            progressUseCase: recordLessonProgressUseCase,
            rewardsUseCase: awardStarsUseCase,
            avatarService: avatarService,
            profileID: profileID
        )
    }
}
