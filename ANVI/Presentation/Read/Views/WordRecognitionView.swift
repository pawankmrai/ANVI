import SwiftUI

struct WordRecognitionView: View {
    @Environment(AppRouter.self) private var router
    let wordID: String
    @State private var viewModel: WordRecognitionViewModel?

    var body: some View {
        Group {
            if let vm = viewModel {
                WordRecognitionContent(viewModel: vm)
            } else {
                LoadingView(message: "Loading word...")
            }
        }
        .onAppear {
            // ViewModel is injected via factory in RootNavigationView
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Content View
struct WordRecognitionContent: View {
    @Environment(AppRouter.self) private var router
    @Bindable var viewModel: WordRecognitionViewModel

    var body: some View {
        AdaptiveLayoutContainer { layout in
            ZStack {
                GradientBackground()

                VStack(spacing: AppTheme.Spacing.lg) {
                    // Header
                    WordRecognitionHeader(
                        currentIndex: viewModel.currentWordIndex,
                        total: viewModel.words.count,
                        stars: viewModel.starsEarned
                    ) {
                        router.pop()
                    }

                    Spacer()

                    // Word card
                    WordDisplayCard(
                        word: viewModel.currentWord,
                        isRevealed: viewModel.isWordRevealed,
                        layout: layout
                    )

                    // Options grid
                    if viewModel.isShowingOptions {
                        WordOptionsGrid(
                            options: viewModel.currentOptions,
                            correctWord: viewModel.currentWord?.word ?? "",
                            selectedOption: viewModel.selectedOption,
                            onSelect: { option in
                                Task { await viewModel.selectOption(option) }
                            }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    Spacer()

                    // Action button
                    if !viewModel.isShowingOptions {
                        ANVIButton(
                            viewModel.isWordRevealed ? "Choose the Word" : "Reveal Word",
                            style: .primary
                        ) {
                            withAnimation(AppAnimations.bouncy) {
                                if viewModel.isWordRevealed {
                                    viewModel.showOptions()
                                } else {
                                    Task { await viewModel.revealWord() }
                                }
                            }
                        }
                        .padding(.horizontal, AppTheme.Spacing.xl)
                    }

                    // Feedback banner
                    if let feedback = viewModel.feedbackMessage {
                        FeedbackBanner(message: feedback, isCorrect: viewModel.lastAnswerCorrect)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .padding(.bottom, AppTheme.Spacing.xxxl)
            }
        }
        .alert("Lesson Complete!", isPresented: $viewModel.isLessonComplete) {
            Button("See Results") {
                router.push(.readLessonCompletion(
                    stars: viewModel.starsEarned,
                    module: "Word Recognition"
                ))
            }
        } message: {
            Text("You earned \(viewModel.starsEarned) stars!")
        }
    }
}

// MARK: - Header
private struct WordRecognitionHeader: View {
    let currentIndex: Int
    let total: Int
    let stars: Int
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

            Spacer()

            ProgressBarView(
                value: Double(currentIndex),
                total: Double(total),
                color: AppTheme.Colors.readModule
            )
            .frame(maxWidth: 180)

            Spacer()

            HStack(spacing: AppTheme.Spacing.xs) {
                Image(systemName: AppIcons.starFilled)
                    .foregroundColor(AppTheme.Colors.star)
                Text("\(stars)")
                    .font(AppTheme.Typography.body(16, weight: .bold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
            }
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.top, AppTheme.Spacing.md)
    }
}

// MARK: - Word Display Card
private struct WordDisplayCard: View {
    let word: WordItem?
    let isRevealed: Bool
    let layout: LayoutContext

    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            // Image placeholder
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg)
                    .fill(AppTheme.Colors.readModule.opacity(0.1))
                    .frame(
                        width: layout.isIPad ? 240 : 180,
                        height: layout.isIPad ? 240 : 180
                    )

                Image(systemName: "photo")
                    .font(.system(size: layout.isIPad ? 80 : 60))
                    .foregroundColor(AppTheme.Colors.readModule.opacity(0.4))
            }

            // Word text
            if isRevealed, let word = word {
                Text(word.word.uppercased())
                    .font(AppTheme.Typography.display(layout.isIPad ? 56 : 44))
                    .foregroundColor(AppTheme.Colors.readModule)
                    .transition(.scale.combined(with: .opacity))

                Text(word.sentence)
                    .font(AppTheme.Typography.body(layout.isIPad ? 18 : 14))
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppTheme.Spacing.xl)
            } else {
                Text("?")
                    .font(AppTheme.Typography.display(layout.isIPad ? 72 : 56))
                    .foregroundColor(AppTheme.Colors.readModule.opacity(0.3))
            }
        }
        .padding(AppTheme.Spacing.xl)
        .cardStyle(cornerRadius: AppTheme.CornerRadius.xl)
        .padding(.horizontal, AppTheme.Spacing.xl)
        .animation(AppAnimations.bouncy, value: isRevealed)
    }
}

// MARK: - Options Grid
private struct WordOptionsGrid: View {
    let options: [String]
    let correctWord: String
    let selectedOption: String?
    let onSelect: (String) -> Void

    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Text("Which word is shown?")
                .font(AppTheme.Typography.body(16, weight: .semibold))
                .foregroundColor(AppTheme.Colors.textSecondary)

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: AppTheme.Spacing.sm
            ) {
                ForEach(options, id: \.self) { option in
                    OptionButton(
                        text: option,
                        state: optionState(for: option)
                    ) {
                        onSelect(option)
                    }
                }
            }
        }
        .padding(.horizontal, AppTheme.Spacing.xl)
    }

    private func optionState(for option: String) -> OptionState {
        guard let selected = selectedOption else { return .normal }
        if option == selected {
            return option == correctWord ? .correct : .wrong
        }
        if selected != correctWord && option == correctWord {
            return .correct
        }
        return .normal
    }
}

private enum OptionState {
    case normal, correct, wrong
}

private struct OptionButton: View {
    let text: String
    let state: OptionState
    let action: () -> Void

    var backgroundColor: Color {
        switch state {
        case .normal: return AppTheme.Colors.surface
        case .correct: return AppTheme.Colors.success.opacity(0.15)
        case .wrong: return AppTheme.Colors.error.opacity(0.15)
        }
    }

    var borderColor: Color {
        switch state {
        case .normal: return Color.clear
        case .correct: return AppTheme.Colors.success
        case .wrong: return AppTheme.Colors.error
        }
    }

    var body: some View {
        Button(action: action) {
            Text(text.uppercased())
                .font(AppTheme.Typography.body(16, weight: .semibold))
                .foregroundColor(AppTheme.Colors.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(AppTheme.Spacing.md)
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md)
                        .stroke(borderColor, lineWidth: 2)
                )
        }
        .disabled(state != .normal)
        .animation(AppAnimations.snappy, value: state)
    }
}

// MARK: - Feedback Banner
private struct FeedbackBanner: View {
    let message: String
    let isCorrect: Bool

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: isCorrect ? AppIcons.correct : AppIcons.wrong)
            Text(message)
                .font(AppTheme.Typography.body(14, weight: .semibold))
        }
        .foregroundColor(.white)
        .padding(AppTheme.Spacing.md)
        .background(isCorrect ? AppTheme.Colors.success : AppTheme.Colors.error)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
        .padding(.horizontal, AppTheme.Spacing.xl)
    }
}

// MARK: - ViewModel
@Observable
@MainActor
final class WordRecognitionViewModel {
    var words: [WordItem] = []
    var currentWordIndex: Int = 0
    var isWordRevealed: Bool = false
    var isShowingOptions: Bool = false
    var currentOptions: [String] = []
    var selectedOption: String? = nil
    var feedbackMessage: String? = nil
    var lastAnswerCorrect: Bool = false
    var starsEarned: Int = 0
    var isLessonComplete: Bool = false

    var currentWord: WordItem? {
        guard currentWordIndex < words.count else { return nil }
        return words[currentWordIndex]
    }

    private let lessonRepository: any LessonRepositoryProtocol
    private let progressUseCase: RecordLessonProgressUseCase
    private let rewardsUseCase: AwardStarsUseCase
    private let avatarService: any AvatarServiceProtocol
    private let profileID: UUID

    init(
        wordID: String,
        lessonRepository: any LessonRepositoryProtocol,
        progressUseCase: RecordLessonProgressUseCase,
        rewardsUseCase: AwardStarsUseCase,
        avatarService: any AvatarServiceProtocol,
        profileID: UUID
    ) {
        self.lessonRepository = lessonRepository
        self.progressUseCase = progressUseCase
        self.rewardsUseCase = rewardsUseCase
        self.avatarService = avatarService
        self.profileID = profileID
        Task { await loadWords() }
    }

    private func loadWords() async {
        do {
            let allWords = try await lessonRepository.fetchWords(ageGroup: AppConstants.AgeGroup.early)
            // Filter by difficulty/category as needed; for now show all
            self.words = Array(allWords.shuffled().prefix(5))
            generateOptions()
        } catch {
            ANVILogger.persistence.error("Failed to load words: \(error)")
        }
    }

    func revealWord() async {
        withAnimation(AppAnimations.bouncy) {
            isWordRevealed = true
        }
        if let word = currentWord {
            avatarService.handleEvent(.speakWord(word.word))
        }
    }

    func showOptions() {
        withAnimation(AppAnimations.bouncy) {
            isShowingOptions = true
        }
    }

    func selectOption(_ option: String) async {
        guard selectedOption == nil, let word = currentWord else { return }
        selectedOption = option
        let isCorrect = option == word.word

        withAnimation(AppAnimations.bouncy) {
            lastAnswerCorrect = isCorrect
            feedbackMessage = isCorrect
                ? "Great job! That's correct!"
                : "Almost! The word is \(word.word)"
        }

        if isCorrect {
            starsEarned += 1
            HapticManager.shared.correctAnswer()
            avatarService.handleEvent(.correctAnswer)
        } else {
            HapticManager.shared.wrongAnswer()
            avatarService.handleEvent(.incorrectAnswer)
        }

        // Advance after delay
        try? await Task.sleep(nanoseconds: 1_800_000_000)
        await advanceToNextWord()
    }

    private func advanceToNextWord() async {
        withAnimation(AppAnimations.snappy) {
            feedbackMessage = nil
            selectedOption = nil
            isWordRevealed = false
            isShowingOptions = false
        }

        if currentWordIndex + 1 < words.count {
            currentWordIndex += 1
            generateOptions()
        } else {
            await completLesson()
        }
    }

    private func generateOptions() {
        guard let current = currentWord else { return }
        var options = [current.word]
        let otherWords = words.filter { $0.id != current.id }.map { $0.word }
        let distractors = Array(otherWords.shuffled().prefix(3))
        options.append(contentsOf: distractors)
        while options.count < 4 {
            options.append("word\(options.count)")
        }
        currentOptions = Array(options.shuffled().prefix(4))
    }

    private func completLesson() async {
        do {
            try await progressUseCase.execute(
                profileID: profileID,
                module: "read",
                lessonID: "word_recognition",
                accuracyScore: Double(starsEarned) / Double(max(1, words.count)) * 100,
                starsEarned: starsEarned
            )
            try await rewardsUseCase.execute(stars: starsEarned, to: profileID)
        } catch {
            ANVILogger.persistence.error("Failed to save word recognition progress: \(error)")
        }
        isLessonComplete = true
    }
}
