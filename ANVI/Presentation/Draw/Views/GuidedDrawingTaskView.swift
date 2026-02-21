import SwiftUI
import PencilKit

struct GuidedDrawingTaskView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: GuidedDrawingViewModel

    var body: some View {
        AdaptiveLayoutContainer { layout in
            ZStack {
                GradientBackground()

                if layout.isIPad && layout.canShowSideBySide {
                    HStack(spacing: AppTheme.Spacing.xl) {
                        GuidedDrawingInfoPanel(viewModel: viewModel)
                            .frame(maxWidth: layout.size.width * 0.35)
                        GuidedDrawingCanvasPanel(viewModel: viewModel, layout: layout, router: router)
                    }
                    .padding(AppTheme.Spacing.xl)
                } else {
                    VStack(spacing: AppTheme.Spacing.md) {
                        GuidedDrawingHeader(viewModel: viewModel) { router.pop() }
                        GuidedDrawingInfoPanel(viewModel: viewModel)
                            .frame(maxHeight: 200)
                        GuidedDrawingCanvasPanel(viewModel: viewModel, layout: layout, router: router)
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.bottom, AppTheme.Spacing.xxxl)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Header
private struct GuidedDrawingHeader: View {
    let viewModel: GuidedDrawingViewModel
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

            Text(viewModel.task?.title ?? "Guided Drawing")
                .font(AppTheme.Typography.body(18, weight: .bold))
                .foregroundColor(AppTheme.Colors.textPrimary)

            Spacer()

            // Stars
            HStack(spacing: AppTheme.Spacing.xs) {
                Image(systemName: AppIcons.starFilled).foregroundColor(AppTheme.Colors.star)
                Text("\(viewModel.starsEarned)").font(AppTheme.Typography.body(16, weight: .bold))
            }
        }
        .padding(.top, AppTheme.Spacing.md)
    }
}

// MARK: - Info Panel
private struct GuidedDrawingInfoPanel: View {
    let viewModel: GuidedDrawingViewModel

    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            if let task = viewModel.task {
                // Target image preview
                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md)
                        .fill(AppTheme.Colors.drawModule.opacity(0.1))
                        .frame(width: 100, height: 100)
                    Image(systemName: "paintbrush.fill")
                        .font(.system(size: 40))
                        .foregroundColor(AppTheme.Colors.drawModule.opacity(0.5))
                }

                // Instruction
                VStack(spacing: AppTheme.Spacing.xs) {
                    Text(task.title)
                        .font(AppTheme.Typography.body(18, weight: .bold))
                        .foregroundColor(AppTheme.Colors.textPrimary)

                    Text(task.instruction)
                        .font(AppTheme.Typography.body(14))
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }

                // Step hints
                if viewModel.showHints, !task.hints.isEmpty {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                        ForEach(Array(task.hints.enumerated()), id: \.offset) { index, hint in
                            HStack(spacing: AppTheme.Spacing.xs) {
                                Text("\(index + 1).")
                                    .font(AppTheme.Typography.body(13, weight: .bold))
                                    .foregroundColor(AppTheme.Colors.drawModule)
                                Text(hint)
                                    .font(AppTheme.Typography.body(13))
                                    .foregroundColor(AppTheme.Colors.textSecondary)
                            }
                        }
                    }
                    .padding(AppTheme.Spacing.md)
                    .background(AppTheme.Colors.drawModule.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.sm))
                }
            } else {
                ProgressView()
            }
        }
        .padding(AppTheme.Spacing.md)
        .cardStyle()
    }
}

// MARK: - Canvas Panel
private struct GuidedDrawingCanvasPanel: View {
    @Bindable var viewModel: GuidedDrawingViewModel
    let layout: LayoutContext
    let router: AppRouter

    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            // Canvas
            FreeDrawCanvasView(
                selectedColor: .constant(AppTheme.Colors.drawModule),
                brushSize: .constant(4),
                isErasing: .constant(false),
                onDrawingChanged: { drawing in
                    viewModel.hasDrawnSomething = !drawing.strokes.isEmpty
                }
            )
            .frame(
                width: layout.canvasSize.width,
                height: layout.canvasSize.height * 0.65
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg)
                    .stroke(AppTheme.Colors.drawModule.opacity(0.3), lineWidth: 2)
            )
            .background(Color.white.clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg)))

            // Buttons
            HStack(spacing: AppTheme.Spacing.md) {
                ANVIButton("Hints", style: .ghost) {
                    withAnimation { viewModel.showHints.toggle() }
                }

                ANVIButton(
                    "Check Drawing",
                    icon: "sparkles",
                    style: .primary,
                    isLoading: viewModel.isAnalyzing
                ) {
                    Task {
                        await viewModel.analyzeDrawing()
                        if viewModel.recognitionResult != nil {
                            if let result = viewModel.recognitionResult {
                                router.push(.objectRecognitionResult(
                                    label: result.label,
                                    confidence: result.confidence
                                ))
                            }
                        }
                    }
                }
                .disabled(!viewModel.hasDrawnSomething || viewModel.isAnalyzing)
            }
        }
    }
}

// MARK: - ViewModel
@Observable
@MainActor
final class GuidedDrawingViewModel {
    private(set) var task: DrawingTask?
    var hasDrawnSomething: Bool = false
    var showHints: Bool = false
    var isAnalyzing: Bool = false
    var recognitionResult: ObjectRecognitionResult?
    var starsEarned: Int = 0

    private let taskID: String
    private let lessonRepository: any LessonRepositoryProtocol
    private let mlService: any MLServiceProtocol
    private let progressUseCase: RecordLessonProgressUseCase
    private let rewardsUseCase: AwardStarsUseCase
    private let profileID: UUID

    init(
        taskID: String,
        lessonRepository: any LessonRepositoryProtocol,
        mlService: any MLServiceProtocol,
        progressUseCase: RecordLessonProgressUseCase,
        rewardsUseCase: AwardStarsUseCase,
        profileID: UUID
    ) {
        self.taskID = taskID
        self.lessonRepository = lessonRepository
        self.mlService = mlService
        self.progressUseCase = progressUseCase
        self.rewardsUseCase = rewardsUseCase
        self.profileID = profileID
        Task { await loadTask() }
    }

    private func loadTask() async {
        do {
            let tasks = try await lessonRepository.fetchDrawingTasks(ageGroup: AppConstants.AgeGroup.early)
            task = tasks.first(where: { $0.id == taskID }) ?? tasks.first
        } catch {
            ANVILogger.persistence.error("Failed to load drawing task: \(error)")
        }
    }

    func analyzeDrawing() async {
        guard let task = task else { return }
        isAnalyzing = true
        defer { isAnalyzing = false }

        // In a real app, we'd pass the PKDrawing image here
        // For now, simulate recognition
        let result = ObjectRecognitionResult(
            label: task.targetLabel,
            confidence: 0.85,
            alternativeLabels: []
        )

        recognitionResult = result
        starsEarned = result.confidence > 0.7 ? 3 : (result.confidence > 0.5 ? 2 : 1)
        HapticManager.shared.lessonComplete()

        do {
            try await progressUseCase.execute(
                profileID: profileID,
                module: "draw",
                lessonID: "guided_\(task.id)",
                accuracyScore: result.confidence * 100,
                starsEarned: starsEarned
            )
            try await rewardsUseCase.execute(stars: starsEarned, to: profileID)
        } catch {
            ANVILogger.persistence.error("Failed to save guided drawing progress: \(error)")
        }
    }
}
