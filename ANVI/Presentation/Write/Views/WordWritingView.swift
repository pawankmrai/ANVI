import SwiftUI
import PencilKit

struct WordWritingView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: WordWritingViewModel

    var body: some View {
        AdaptiveLayoutContainer { layout in
            ZStack {
                GradientBackground()

                if layout.isIPad && layout.canShowSideBySide {
                    HStack(spacing: AppTheme.Spacing.xl) {
                        // Left panel: word info + avatar hint
                        WordWritingInfoPanel(viewModel: viewModel, layout: layout)
                            .frame(maxWidth: layout.size.width * 0.38)

                        // Right panel: canvas
                        WordWritingCanvasPanel(viewModel: viewModel, layout: layout) {
                            router.push(.writeLessonCompletion(stars: viewModel.starsEarned, module: "Word Writing"))
                        }
                    }
                    .padding(AppTheme.Spacing.xl)
                } else {
                    VStack(spacing: AppTheme.Spacing.md) {
                        WriteTopBar(
                            progress: viewModel.progress,
                            starsEarned: viewModel.starsEarned
                        ) { router.pop() }

                        WordWritingInfoPanel(viewModel: viewModel, layout: layout)
                            .frame(maxHeight: 180)

                        WordWritingCanvasPanel(viewModel: viewModel, layout: layout) {
                            router.push(.writeLessonCompletion(stars: viewModel.starsEarned, module: "Word Writing"))
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.bottom, AppTheme.Spacing.xxxl)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Info Panel
private struct WordWritingInfoPanel: View {
    @Bindable var viewModel: WordWritingViewModel
    let layout: LayoutContext

    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            // Target word
            VStack(spacing: AppTheme.Spacing.xs) {
                Text("Write this word:")
                    .font(AppTheme.Typography.body(14, weight: .medium))
                    .foregroundColor(AppTheme.Colors.textSecondary)

                Text(viewModel.currentWord.uppercased())
                    .font(AppTheme.Typography.display(layout.isIPad ? 48 : 36))
                    .foregroundColor(AppTheme.Colors.writeModule)

                // Syllable breakdown
                HStack(spacing: AppTheme.Spacing.xs) {
                    ForEach(viewModel.syllables, id: \.self) { syllable in
                        Text(syllable)
                            .font(AppTheme.Typography.body(14))
                            .foregroundColor(AppTheme.Colors.textSecondary)
                            .padding(.horizontal, AppTheme.Spacing.xs)
                            .padding(.vertical, 2)
                            .background(AppTheme.Colors.writeModule.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(AppTheme.Spacing.md)
            .cardStyle()

            // Listen button
            ANVIButton(
                "Hear it",
                icon: AppIcons.speaker,
                style: .secondary
            ) {
                Task { await viewModel.speakCurrentWord() }
            }
        }
    }
}

// MARK: - Canvas Panel
private struct WordWritingCanvasPanel: View {
    @Bindable var viewModel: WordWritingViewModel
    let layout: LayoutContext
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            // Dotted lines guide
            ZStack(alignment: .bottom) {
                // Canvas
                DrawingCanvasView(onStrokeCompleted: { _ in
                    // Word writing just checks if something is drawn
                    viewModel.hasDrawnSomething = true
                })
                .frame(
                    width: layout.canvasSize.width,
                    height: layout.canvasSize.height * 0.6
                )
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg)
                        .stroke(AppTheme.Colors.writeModule.opacity(0.3), lineWidth: 2)
                )
                .overlay(alignment: .bottom) {
                    // Baseline guide
                    Rectangle()
                        .fill(AppTheme.Colors.writeModule.opacity(0.3))
                        .frame(height: 2)
                        .padding(.horizontal, AppTheme.Spacing.md)
                        .padding(.bottom, layout.canvasSize.height * 0.15)
                }

                // Ghost word guide (faint)
                if viewModel.showGuide {
                    Text(viewModel.currentWord)
                        .font(.system(size: layout.isIPad ? 72 : 56, weight: .thin, design: .monospaced))
                        .foregroundColor(AppTheme.Colors.writeModule.opacity(0.08))
                        .allowsHitTesting(false)
                }
            }

            // Action buttons
            HStack(spacing: AppTheme.Spacing.md) {
                ANVIButton("Guide", style: .ghost) {
                    withAnimation { viewModel.showGuide.toggle() }
                }

                ANVIButton(
                    "Submit",
                    icon: AppIcons.correct,
                    style: .primary,
                    isLoading: viewModel.isSubmitting
                ) {
                    Task { await viewModel.submitWord(onComplete: onComplete) }
                }
                .disabled(!viewModel.hasDrawnSomething || viewModel.isSubmitting)
            }
        }
    }
}

// MARK: - Top Bar
private struct WriteTopBar: View {
    let progress: Double
    let starsEarned: Int
    let onBack: () -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: AppIcons.back)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .padding(AppTheme.Spacing.sm)
                    .background(AppTheme.Colors.surface)
                    .clipShape(Circle())
            }

            ProgressBarView(value: progress * 10, total: 10, color: AppTheme.Colors.writeModule)
                .frame(maxWidth: .infinity)

            HStack(spacing: AppTheme.Spacing.xs) {
                Image(systemName: AppIcons.starFilled).foregroundColor(AppTheme.Colors.star)
                Text("\(starsEarned)").font(AppTheme.Typography.body(16, weight: .bold))
            }
        }
        .padding(.top, AppTheme.Spacing.md)
    }
}

// MARK: - ViewModel
@Observable
@MainActor
final class WordWritingViewModel {
    private(set) var words: [WordItem] = []
    private(set) var currentIndex: Int = 0
    var hasDrawnSomething: Bool = false
    var showGuide: Bool = false
    var isSubmitting: Bool = false
    var starsEarned: Int = 0

    var currentWord: String {
        words.isEmpty ? "cat" : words[min(currentIndex, words.count - 1)].word
    }

    var syllables: [String] {
        words.isEmpty ? ["cat"] : words[min(currentIndex, words.count - 1)].syllables
    }

    var progress: Double {
        words.isEmpty ? 0 : Double(currentIndex) / Double(words.count)
    }

    private let lessonRepository: any LessonRepositoryProtocol
    private let progressUseCase: RecordLessonProgressUseCase
    private let rewardsUseCase: AwardStarsUseCase
    private let speechService: any SpeechServiceProtocol
    private let profileID: UUID

    init(
        lessonRepository: any LessonRepositoryProtocol,
        progressUseCase: RecordLessonProgressUseCase,
        rewardsUseCase: AwardStarsUseCase,
        speechService: any SpeechServiceProtocol,
        profileID: UUID
    ) {
        self.lessonRepository = lessonRepository
        self.progressUseCase = progressUseCase
        self.rewardsUseCase = rewardsUseCase
        self.speechService = speechService
        self.profileID = profileID
        Task { await loadWords() }
    }

    private func loadWords() async {
        do {
            let all = try await lessonRepository.fetchWords(ageGroup: AppConstants.AgeGroup.early)
            // Select easy words for writing practice
            words = Array(all.filter { $0.syllables.count <= 2 }.shuffled().prefix(5))
        } catch {
            words = []
        }
    }

    func speakCurrentWord() async {
        await speechService.speak(currentWord, languageCode: "en-US", rate: 0.4)
    }

    func submitWord(onComplete: () -> Void) async {
        isSubmitting = true
        defer { isSubmitting = false }

        // Award a star for attempting (word writing is practice, not scored precisely)
        starsEarned += 1
        HapticManager.shared.correctAnswer()

        try? await Task.sleep(nanoseconds: 500_000_000)
        hasDrawnSomething = false

        if currentIndex + 1 < words.count {
            currentIndex += 1
        } else {
            // All words done
            do {
                try await progressUseCase.execute(
                    profileID: profileID,
                    module: "write",
                    lessonID: "word_writing",
                    accuracyScore: Double(starsEarned) / Double(max(1, words.count)) * 100,
                    starsEarned: starsEarned
                )
                try await rewardsUseCase.execute(stars: starsEarned, to: profileID)
            } catch {
                ANVILogger.persistence.error("Failed to save word writing progress: \(error)")
            }
            onComplete()
        }
    }
}
