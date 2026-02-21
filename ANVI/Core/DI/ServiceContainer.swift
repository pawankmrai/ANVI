import SwiftUI
import SwiftData

/// Centralized dependency injection container.
/// Owns all service and repository instances; factory methods create ViewModels on demand.
@MainActor
final class ServiceContainer {

    // MARK: - Shared singleton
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

    // MARK: - Shared coordinator (used by DeleteChildDataUseCase)
    let coordinator: NavigationCoordinator = NavigationCoordinator()

    // MARK: - Use Cases
    let createChildProfileUseCase: CreateChildProfileUseCase
    let recordParentalConsentUseCase: RecordParentalConsentUseCase
    let recordLessonProgressUseCase: RecordLessonProgressUseCase
    let awardStarsUseCase: AwardStarsUseCase
    let validateParentPINUseCase: ValidateParentPINUseCase
    let deleteChildDataUseCase: DeleteChildDataUseCase
    let fetchWeeklyProgressUseCase: FetchWeeklyProgressUseCase
    let updateScreenTimeLimitUseCase: UpdateScreenTimeLimitUseCase

    // MARK: - Init
    private init() {
        let context = ANVIModelContainer.shared.modelContainer.mainContext

        // Services
        let enc = EncryptionService()
        let bio = BiometricService()
        encryptionService        = enc
        biometricService         = bio
        speechService            = SpeechService()
        speechRecognitionService = SpeechRecognitionService()
        avatarService            = AvatarService()
        mlService                = MLService()
        screenTimeService        = ScreenTimeService()

        // Repositories — exact parameter labels from each concrete type
        let childRepo    = ChildProfileRepository(modelContext: context, encryptionService: enc)
        let lessonRepo   = LessonRepository()
        let progressRepo = ProgressRepository(modelContext: context)
        let rewardsRepo  = RewardsRepository(modelContext: context)
        let consentRepo  = ConsentRepository(modelContext: context, encryptionService: enc)
        let settingsRepo = ParentSettingsRepository(modelContext: context)

        childProfileRepository   = childRepo
        lessonRepository         = lessonRepo
        progressRepository       = progressRepo
        rewardsRepository        = rewardsRepo
        consentRepository        = consentRepo
        parentSettingsRepository = settingsRepo

        // Navigation coordinator shared with delete use case
        let nav = NavigationCoordinator()

        // Use Cases — exact parameter labels from each concrete type
        createChildProfileUseCase   = CreateChildProfileUseCase(repository: childRepo)
        recordParentalConsentUseCase = RecordParentalConsentUseCase(
            consentRepository: consentRepo,
            biometricService: bio
        )
        recordLessonProgressUseCase = RecordLessonProgressUseCase(
            progressRepository: progressRepo,
            profileRepository: childRepo
        )
        awardStarsUseCase = AwardStarsUseCase(
            profileRepository: childRepo,
            rewardsRepository: rewardsRepo
        )
        validateParentPINUseCase = ValidateParentPINUseCase(
            consentRepository: consentRepo,
            biometricService: bio
        )
        deleteChildDataUseCase       = DeleteChildDataUseCase(profileRepository: childRepo, coordinator: nav)
        fetchWeeklyProgressUseCase   = FetchWeeklyProgressUseCase(progressRepository: progressRepo)
        updateScreenTimeLimitUseCase = UpdateScreenTimeLimitUseCase(settingsRepository: settingsRepo)
    }

    // MARK: - ViewModel Factories

    func makeOnboardingViewModel() -> OnboardingViewModel {
        OnboardingViewModel(
            createProfileUseCase: createChildProfileUseCase,
            recordConsentUseCase: recordParentalConsentUseCase,
            coordinator: coordinator
        )
    }

    /// HomeViewModel does not take profileID in its init — it loads the profile itself.
    func makeHomeViewModel(profileID: UUID) -> HomeViewModel {
        HomeViewModel(
            profileRepository: childProfileRepository,
            screenTimeService: screenTimeService,
            avatarViewModel: makeAvatarViewModel()
        )
    }

    func makeAvatarViewModel() -> AvatarViewModel {
        AvatarViewModel(avatarService: avatarService, speechService: speechService)
    }

    /// ParentGateViewModel requires the real profileID.
    func makeParentGateViewModel(profileID: UUID) -> ParentGateViewModel {
        ParentGateViewModel(validatePINUseCase: validateParentPINUseCase, profileID: profileID)
    }

    func makeDashboardViewModel(profileID: UUID) -> DashboardViewModel {
        DashboardViewModel(
            fetchProgressUseCase: fetchWeeklyProgressUseCase,
            profileRepository: childProfileRepository,
            settingsRepository: parentSettingsRepository,
            consentRepository: consentRepository,
            deleteUseCase: deleteChildDataUseCase,
            updateScreenTimeUseCase: updateScreenTimeLimitUseCase
        )
    }

    /// PhonicsLessonViewModel takes a pre-loaded [PhonicsLesson] list.
    /// Pass empty array; it will appear as "lesson not found" until ReadModuleViewModel feeds it.
    func makePhonicsLessonViewModel(lessonID: String, profileID: UUID) -> PhonicsLessonViewModel {
        PhonicsLessonViewModel(
            lessons: [],
            speechService: speechService,
            avatarViewModel: makeAvatarViewModel(),
            recordProgressUseCase: recordLessonProgressUseCase,
            profileID: profileID
        )
    }

    /// StoryReaderViewModel takes a pre-loaded StoryContent struct.
    func makeStoryReaderViewModel(story: StoryContent, profileID: UUID) -> StoryReaderViewModel {
        StoryReaderViewModel(
            story: story,
            speechService: speechService,
            recordProgressUseCase: recordLessonProgressUseCase,
            profileID: profileID
        )
    }

    /// PronunciationFeedbackViewModel only needs expectedWord + recognition service.
    func makePronunciationFeedbackViewModel(expectedText: String, profileID: UUID) -> PronunciationFeedbackViewModel {
        PronunciationFeedbackViewModel(
            expectedWord: expectedText,
            recognitionService: speechRecognitionService
        )
    }

    func makeLetterTracingViewModel(letter: String, profileID: UUID) -> LetterTracingViewModel {
        LetterTracingViewModel(
            letter: letter,
            lessonRepository: lessonRepository,
            strokeValidator: StrokeValidator(mlService: mlService),
            recordProgressUseCase: recordLessonProgressUseCase,
            profileID: profileID,
            avatarViewModel: makeAvatarViewModel()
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
            recordProgressUseCase: recordLessonProgressUseCase,
            profileID: profileID
        )
    }

    func makeDrawModuleViewModel(profileID: UUID) -> DrawModuleViewModel {
        DrawModuleViewModel(
            fetchTasksUseCase: FetchDrawingTasksUseCase(repository: lessonRepository),
            ageGroup: AppConstants.AgeGroup.early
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
            rewardsRepository: rewardsRepository,
            profileRepository: childProfileRepository,
            profileID: profileID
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

    func makeReadModuleViewModel(ageGroup: String = AppConstants.AgeGroup.early) -> ReadModuleViewModel {
        ReadModuleViewModel(
            fetchPhonicsUseCase: FetchPhonicsLessonsUseCase(repository: lessonRepository),
            fetchWordsUseCase: FetchWordsUseCase(repository: lessonRepository),
            fetchStoriesUseCase: FetchStoriesUseCase(repository: lessonRepository),
            ageGroup: ageGroup
        )
    }
}
