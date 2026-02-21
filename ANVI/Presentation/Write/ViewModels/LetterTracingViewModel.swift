import Foundation
import PencilKit
import CoreGraphics
import Observation

@Observable
@MainActor
final class LetterTracingViewModel {
    var drawing = PKDrawing()
    var currentAccuracy: Double = 0
    var isOnTrack: Bool = true
    var isCompleted = false
    var referencePath: TracingPath?
    var isLoading = false
    var canvasSize: CGSize = .zero

    let letter: String
    private let lessonRepository: LessonRepositoryProtocol
    private let strokeValidator: StrokeValidator
    private let recordProgressUseCase: RecordLessonProgressUseCase
    private let profileID: UUID
    private let avatarViewModel: AvatarViewModel

    var starsEarned: Int {
        StrokeValidationResult(
            accuracyScore: currentAccuracy,
            isOnTrack: isOnTrack,
            offTrackSegments: []
        ).starsEarned
    }

    init(
        letter: String,
        lessonRepository: LessonRepositoryProtocol,
        strokeValidator: StrokeValidator,
        recordProgressUseCase: RecordLessonProgressUseCase,
        profileID: UUID,
        avatarViewModel: AvatarViewModel
    ) {
        self.letter = letter
        self.lessonRepository = lessonRepository
        self.strokeValidator = strokeValidator
        self.recordProgressUseCase = recordProgressUseCase
        self.profileID = profileID
        self.avatarViewModel = avatarViewModel
    }

    func onAppear() {
        Task { await loadReferencePath() }
        avatarViewModel.handleEvent(.lessonStart(module: "tracing \(letter)"))
    }

    private func loadReferencePath() async {
        isLoading = true
        referencePath = try? await lessonRepository.fetchTracingPath(letter: letter)
        isLoading = false
    }

    func onStrokeCompleted(points: [CGPoint]) {
        guard let path = referencePath, canvasSize != .zero else { return }
        let result = strokeValidator.validate(
            drawnPoints: points,
            referencePath: path,
            canvasSize: canvasSize
        )
        currentAccuracy = max(currentAccuracy, result.accuracyScore)
        isOnTrack = result.isOnTrack

        if isOnTrack {
            HapticManager.shared.strokeOnTrack()
            avatarViewModel.handleEvent(.correctAnswer)
        } else {
            HapticManager.shared.strokeOffTrack()
        }
    }

    func clearDrawing() {
        drawing = PKDrawing()
        currentAccuracy = 0
        isOnTrack = true
    }

    func completeLesson() {
        isCompleted = true
        HapticManager.shared.lessonComplete()
        avatarViewModel.triggerReward()
        Task {
            try? await recordProgressUseCase.execute(
                profileID: profileID,
                module: AppConstants.Module.write,
                lessonID: "trace_\(letter)",
                accuracyScore: currentAccuracy,
                starsEarned: starsEarned
            )
        }
    }
}
