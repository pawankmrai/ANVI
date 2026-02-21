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
                ParentGateView(viewModel: container.makeParentGateViewModel(profileID: activeProfileID ?? UUID()))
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
            // Protocol uses fetch() not fetchProfile()
            if let profile = try? await container.childProfileRepository.fetch() {
                activeProfileID = profile.id
                // Start screen time tracking — fetchSettings requires profileID
                let limit: Int
                if let settings = try? await container.parentSettingsRepository.fetchSettings(for: profile.id) {
                    limit = settings.screenTimeLimitMinutes
                } else {
                    limit = AppConstants.ScreenTime.defaultLimitMinutes
                }
                container.screenTimeService.startSession(dailyLimitMinutes: limit)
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
            // StoryReaderViewModel requires a loaded StoryContent struct.
            // Use an async-loading wrapper so the route can stay ID-based.
            StoryLoaderView(storyID: storyID, profileID: profileID)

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

        case .wordWriting(_):
            WordWritingView(viewModel: container.makeWordWritingViewModel(profileID: profileID))

        case .sentenceWriting(_):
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

        case .shapeRecognitionResult(let label, let confidence):
            ObjectRecognitionResultView(label: label, confidence: confidence)

        case .objectRecognitionResult(let label, let confidence):
            ObjectRecognitionResultView(label: label, confidence: confidence)

        // MARK: Rewards
        case .rewardsCelebration(let stars, let message):
            RewardsCelebrationView(stars: stars, message: message)

        case .badgeGallery:
            BadgeGalleryView(viewModel: container.makeRewardsViewModel(profileID: profileID))

        case .badgeDetail(let badgeID):
            // Look up badge from catalog by ID
            if let badge = RewardBadge.catalog.first(where: { $0.id == badgeID }) {
                BadgeDetailView(badge: badge)
            } else {
                BadgeDetailView(badge: RewardBadge.catalog[0])
            }

        // MARK: Parent Dashboard
        case .parentGate:
            ParentGateView(viewModel: container.makeParentGateViewModel(profileID: profileID))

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

        case .difficultyControl:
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

// MARK: - Story Loader View
/// Async-loads a StoryContent by ID before presenting StoryReaderView.
/// This bridges the gap between the ID-based AppRoute and the StoryReaderViewModel
/// which requires a pre-loaded StoryContent struct.
struct StoryLoaderView: View {
    let storyID: String
    let profileID: UUID

    @State private var story: StoryContent?
    @State private var isLoading = true

    private let container = ServiceContainer.shared

    var body: some View {
        Group {
            if let story {
                StoryReaderView(
                    viewModel: container.makeStoryReaderViewModel(story: story, profileID: profileID)
                )
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(GradientBackground())
            } else {
                // Fallback: story not found
                VStack(spacing: 16) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("Story not found")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(GradientBackground())
            }
        }
        .task {
            await loadStory()
        }
    }

    private func loadStory() async {
        isLoading = true
        do {
            let stories = try await container.lessonRepository.fetchStories(ageGroup: AppConstants.AgeGroup.early)
            story = stories.first { $0.id == storyID }
        } catch {
            story = nil
        }
        isLoading = false
    }
}
