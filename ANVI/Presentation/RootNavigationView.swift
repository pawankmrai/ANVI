import SwiftUI

/// Root navigation shell — decides between onboarding and home.
/// All ViewModels are created via ServiceContainer factories.
struct RootNavigationView: View {
    @Bindable var coordinator: NavigationCoordinator
    @Bindable var router: AppRouter

    // Resolved after onboarding; nil until profile exists
    @State private var activeProfileID: UUID?

    private let container = ServiceContainer.shared

    var body: some View {
        NavigationStack(path: $router.path) {
            if coordinator.hasCompletedOnboarding {
                HomeContainerView(
                    viewModel: container.makeHomeViewModel(profileID: activeProfileID ?? UUID()),
                    avatarViewModel: container.makeAvatarViewModel()
                )
                .navigationDestination(for: AppRoute.self) { route in
                    destination(for: route)
                }
                .onAppear { loadActiveProfile() }
            } else {
                WelcomeView()
                    .navigationDestination(for: AppRoute.self) { route in
                        destination(for: route)
                    }
            }
        }
        .sheet(isPresented: $router.isShowingParentGate) {
            NavigationStack {
                ParentGateView(viewModel: container.makeParentGateViewModel())
            }
        }
        .fullScreenCover(isPresented: $router.isShowingRewardsCelebration) {
            RewardsCelebrationView(
                stars: router.pendingRewardStars,
                message: router.pendingRewardMessage
            )
        }
    }

    // MARK: - Profile loading
    private func loadActiveProfile() {
        guard activeProfileID == nil else { return }
        Task {
            if let profile = try? await container.childProfileRepository.fetchProfile() {
                activeProfileID = profile.id
                // Start screen time tracking
                let settings = try? await container.parentSettingsRepository.fetchSettings()
                let limit = settings?.screenTimeLimitMinutes ?? AppConstants.ScreenTime.defaultLimitMinutes
                container.screenTimeService.startSession(limitMinutes: limit)
            }
        }
    }

    // MARK: - Route destinations
    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        let profileID = activeProfileID ?? UUID()
        switch route {

        // MARK: Onboarding
        case .welcome:
            WelcomeView()

        case .parentalConsent:
            ParentalConsentView(viewModel: container.makeOnboardingViewModel())

        case .childProfileSetup:
            let ovm = container.makeOnboardingViewModel()
            ChildProfileSetupView(viewModel: ovm)
                .onDisappear {
                    // After setup completes, reload profile ID
                    loadActiveProfile()
                }

        case .ageGroupSelection:
            AgeGroupSelectionView(viewModel: container.makeOnboardingViewModel())

        // MARK: Home
        case .home:
            HomeContainerView(
                viewModel: container.makeHomeViewModel(profileID: profileID),
                avatarViewModel: container.makeAvatarViewModel()
            )

        // MARK: Read
        case .readModuleHome:
            ReadModuleHomeView(viewModel: makeReadModuleViewModel(profileID: profileID))

        case .phonicsLesson(let lessonID):
            PhonicsLessonView(
                viewModel: container.makePhonicsLessonViewModel(lessonID: lessonID, profileID: profileID)
            )

        case .wordRecognition(let wordID):
            WordRecognitionContent(
                viewModel: container.makeWordRecognitionViewModel(wordID: wordID, profileID: profileID)
            )

        case .storyReader(let storyID):
            StoryReaderView(
                viewModel: container.makeStoryReaderViewModel(storyID: storyID, profileID: profileID)
            )

        case .pronunciationFeedback(let expected):
            PronunciationFeedbackView(
                viewModel: container.makePronunciationFeedbackViewModel(expectedText: expected, profileID: profileID)
            )

        case .readLessonCompletion(let stars, let module):
            ReadLessonCompletionView(stars: stars, module: module)

        // MARK: Write
        case .writeModuleHome:
            WriteModuleHomeView()

        case .letterTracing(let letter):
            LetterTracingView(
                viewModel: container.makeLetterTracingViewModel(letter: letter, profileID: profileID)
            )

        case .wordWriting:
            WordWritingView(viewModel: container.makeWordWritingViewModel(profileID: profileID))

        case .sentenceWriting:
            SentenceWritingView(viewModel: container.makeSentenceWritingViewModel(profileID: profileID))

        case .writeLessonCompletion(let stars, let module):
            WriteLessonCompletionView(stars: stars, accuracy: 0)

        // MARK: Draw
        case .drawModuleHome:
            DrawModuleHomeView(viewModel: container.makeDrawModuleViewModel(profileID: profileID))

        case .freeDrawing:
            FreeDrawingView(viewModel: container.makeFreeDrawingViewModel(profileID: profileID))

        case .guidedDrawingTask(let taskID):
            GuidedDrawingTaskView(
                viewModel: container.makeGuidedDrawingViewModel(taskID: taskID, profileID: profileID)
            )

        case .objectRecognitionResult(let label, let confidence):
            ObjectRecognitionResultView(label: label, confidence: confidence)

        // MARK: Rewards
        case .rewardsCelebration(let stars, let message):
            RewardsCelebrationView(stars: stars, message: message)

        case .badgeGallery:
            BadgeGalleryView(viewModel: container.makeRewardsViewModel(profileID: profileID))

        case .badgeDetail(let badge):
            BadgeDetailView(badge: badge)

        // MARK: Parent Dashboard
        case .parentGate:
            ParentGateView(viewModel: container.makeParentGateViewModel())

        case .parentDashboard:
            DashboardContainerView(viewModel: container.makeDashboardViewModel(profileID: profileID))

        case .progressSummary:
            ProgressSummaryView(viewModel: container.makeDashboardViewModel(profileID: profileID))

        case .skillHeatmap:
            SkillMasteryHeatmapView(viewModel: container.makeDashboardViewModel(profileID: profileID))

        case .screenTimeLimits:
            ScreenTimeLimitsView(viewModel: container.makeDashboardViewModel(profileID: profileID))

        case .languageSelection:
            LanguageSelectionView(viewModel: container.makeDashboardViewModel(profileID: profileID))

        case .privacySettings:
            PrivacySettingsView(viewModel: container.makeDashboardViewModel(profileID: profileID))

        case .dataDeleteConfirmation:
            DataDeletionConfirmationView(
                viewModel: container.makeDashboardViewModel(profileID: profileID)
            )
        }
    }

    // MARK: - Helpers
    private func makeReadModuleViewModel(profileID: UUID) -> ReadModuleViewModel {
        ReadModuleViewModel(
            fetchPhonicsUseCase: FetchPhonicsLessonsUseCase(repository: container.lessonRepository),
            fetchWordsUseCase: FetchWordsUseCase(repository: container.lessonRepository),
            fetchStoriesUseCase: FetchStoriesUseCase(repository: container.lessonRepository),
            ageGroup: AppConstants.AgeGroup.early
        )
    }
}
