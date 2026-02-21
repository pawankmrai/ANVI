import SwiftUI

struct SentenceWritingView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: SentenceWritingViewModel

    var body: some View {
        AdaptiveLayoutContainer { layout in
            ZStack {
                GradientBackground()

                VStack(spacing: AppTheme.Spacing.md) {
                    // Header
                    SentenceWriteHeader(
                        progress: viewModel.progress,
                        starsEarned: viewModel.starsEarned
                    ) { router.pop() }

                    // Sentence prompt
                    SentencePromptCard(
                        sentence: viewModel.currentSentence,
                        layout: layout
                    ) {
                        Task { await viewModel.speakSentence() }
                    }

                    // Writing area
                    SentenceWritingArea(
                        viewModel: viewModel,
                        layout: layout
                    )

                    Spacer()

                    // Submit
                    ANVIButton(
                        "Check Writing",
                        icon: AppIcons.correct,
                        style: .primary,
                        isLoading: viewModel.isChecking
                    ) {
                        Task {
                            await viewModel.checkSentence()
                            if viewModel.isLessonComplete {
                                router.push(.writeLessonCompletion(
                                    stars: viewModel.starsEarned,
                                    module: "Sentence Writing"
                                ))
                            }
                        }
                    }
                    .disabled(viewModel.writtenText.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isChecking)
                    .padding(.horizontal, AppTheme.Spacing.xl)
                    .padding(.bottom, AppTheme.Spacing.xxxl)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Header
private struct SentenceWriteHeader: View {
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

            ProgressBarView(value: progress * 5, total: 5, color: AppTheme.Colors.writeModule)
                .frame(maxWidth: .infinity)

            HStack(spacing: AppTheme.Spacing.xs) {
                Image(systemName: AppIcons.starFilled).foregroundColor(AppTheme.Colors.star)
                Text("\(starsEarned)").font(AppTheme.Typography.body(16, weight: .bold))
            }
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.top, AppTheme.Spacing.md)
    }
}

// MARK: - Sentence Prompt Card
private struct SentencePromptCard: View {
    let sentence: String
    let layout: LayoutContext
    let onSpeak: () -> Void

    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            HStack {
                Text("Copy this sentence:")
                    .font(AppTheme.Typography.body(14, weight: .medium))
                    .foregroundColor(AppTheme.Colors.textSecondary)

                Spacer()

                Button(action: onSpeak) {
                    Image(systemName: AppIcons.speaker)
                        .font(.system(size: 18))
                        .foregroundColor(AppTheme.Colors.writeModule)
                        .padding(AppTheme.Spacing.sm)
                        .background(AppTheme.Colors.writeModule.opacity(0.1))
                        .clipShape(Circle())
                }
            }

            Text(sentence)
                .font(AppTheme.Typography.body(layout.isIPad ? 22 : 18, weight: .medium))
                .foregroundColor(AppTheme.Colors.textPrimary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(AppTheme.Spacing.lg)
        .cardStyle()
        .padding(.horizontal, AppTheme.Spacing.lg)
    }
}

// MARK: - Writing Area
private struct SentenceWritingArea: View {
    @Bindable var viewModel: SentenceWritingViewModel
    let layout: LayoutContext

    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Text("Type what you see above:")
                .font(AppTheme.Typography.body(13, weight: .medium))
                .foregroundColor(AppTheme.Colors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppTheme.Spacing.lg)

            // Text editor for sentence writing (keyboard-based for sentence length)
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg)
                    .fill(AppTheme.Colors.surface)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

                if viewModel.writtenText.isEmpty {
                    Text("Start writing here...")
                        .font(AppTheme.Typography.body(layout.isIPad ? 20 : 16))
                        .foregroundColor(AppTheme.Colors.textSecondary.opacity(0.5))
                        .padding(AppTheme.Spacing.md)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $viewModel.writtenText)
                    .font(AppTheme.Typography.body(layout.isIPad ? 20 : 16))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .padding(AppTheme.Spacing.xs)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .frame(minHeight: layout.isIPad ? 160 : 120)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)

            // Score feedback
            if let score = viewModel.lastScore {
                ScoreFeedbackView(score: score)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}

// MARK: - Score Feedback
private struct ScoreFeedbackView: View {
    let score: Double

    var feedbackText: String {
        switch score {
        case 90...100: return "Perfect! Amazing writing!"
        case 70..<90: return "Great job! Almost perfect!"
        case 50..<70: return "Good try! Keep practicing!"
        default: return "Keep going! You can do it!"
        }
    }

    var feedbackColor: Color {
        switch score {
        case 70...100: return AppTheme.Colors.success
        case 50..<70: return AppTheme.Colors.warning
        default: return AppTheme.Colors.error
        }
    }

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: score >= 70 ? AppIcons.correct : "pencil")
                .foregroundColor(.white)
            Text(feedbackText)
                .font(AppTheme.Typography.body(14, weight: .semibold))
                .foregroundColor(.white)
            Spacer()
            Text("\(Int(score))%")
                .font(AppTheme.Typography.body(14, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(AppTheme.Spacing.md)
        .background(feedbackColor)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
        .padding(.horizontal, AppTheme.Spacing.lg)
    }
}

// MARK: - ViewModel
@Observable
@MainActor
final class SentenceWritingViewModel {
    private(set) var sentences: [String] = []
    private(set) var currentIndex: Int = 0
    var writtenText: String = ""
    var isChecking: Bool = false
    var lastScore: Double? = nil
    var starsEarned: Int = 0
    var isLessonComplete: Bool = false

    var currentSentence: String {
        sentences.isEmpty ? "The cat sat on the mat." : sentences[min(currentIndex, sentences.count - 1)]
    }

    var progress: Double {
        sentences.isEmpty ? 0 : Double(currentIndex) / Double(sentences.count)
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
        Task { await loadSentences() }
    }

    private func loadSentences() async {
        do {
            let words = try await lessonRepository.fetchWords(ageGroup: AppConstants.AgeGroup.early)
            sentences = Array(words.compactMap { $0.sentence }.filter { !$0.isEmpty }.shuffled().prefix(5))
        } catch {
            sentences = [
                "The cat sat on the mat.",
                "I see a big red ball.",
                "The dog runs in the park.",
                "A bird sings in the tree.",
                "We read books every day."
            ]
        }
    }

    func speakSentence() async {
        await speechService.speak(currentSentence, languageCode: "en-US", rate: 0.45)
    }

    func checkSentence() async {
        isChecking = true
        defer { isChecking = false }

        let written = writtenText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let target = currentSentence.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // Simple similarity check — Levenshtein ratio
        let score = calculateSimilarity(written, target) * 100

        withAnimation(AppAnimations.bouncy) {
            lastScore = score
        }

        if score >= 50 {
            starsEarned += 1
            HapticManager.shared.correctAnswer()
        } else {
            HapticManager.shared.wrongAnswer()
        }

        try? await Task.sleep(nanoseconds: 1_500_000_000)

        withAnimation {
            lastScore = nil
            writtenText = ""
        }

        if currentIndex + 1 < sentences.count {
            currentIndex += 1
        } else {
            do {
                try await progressUseCase.execute(
                    profileID: profileID,
                    module: "write",
                    lessonID: "sentence_writing",
                    accuracyScore: Double(starsEarned) / Double(max(1, sentences.count)) * 100,
                    starsEarned: starsEarned
                )
                try await rewardsUseCase.execute(stars: starsEarned, to: profileID)
            } catch {
                ANVILogger.persistence.error("Failed to save sentence writing progress: \(error)")
            }
            isLessonComplete = true
        }
    }

    private func calculateSimilarity(_ a: String, _ b: String) -> Double {
        if a == b { return 1.0 }
        if a.isEmpty || b.isEmpty { return 0.0 }
        let maxLen = max(a.count, b.count)
        let distance = levenshteinDistance(a, b)
        return 1.0 - Double(distance) / Double(maxLen)
    }

    private func levenshteinDistance(_ s: String, _ t: String) -> Int {
        let sArr = Array(s)
        let tArr = Array(t)
        var matrix = [[Int]](repeating: [Int](repeating: 0, count: tArr.count + 1), count: sArr.count + 1)
        for i in 0...sArr.count { matrix[i][0] = i }
        for j in 0...tArr.count { matrix[0][j] = j }
        for i in 1...sArr.count {
            for j in 1...tArr.count {
                if sArr[i-1] == tArr[j-1] {
                    matrix[i][j] = matrix[i-1][j-1]
                } else {
                    matrix[i][j] = min(matrix[i-1][j-1], min(matrix[i-1][j], matrix[i][j-1])) + 1
                }
            }
        }
        return matrix[sArr.count][tArr.count]
    }
}
