import Foundation

final class RecordLessonProgressUseCase {
    private let progressRepository: ProgressRepositoryProtocol
    private let profileRepository: ChildProfileRepositoryProtocol

    init(
        progressRepository: ProgressRepositoryProtocol,
        profileRepository: ChildProfileRepositoryProtocol
    ) {
        self.progressRepository = progressRepository
        self.profileRepository = profileRepository
    }

    func execute(
        profileID: UUID,
        module: String,
        lessonID: String,
        accuracyScore: Double,
        starsEarned: Int
    ) async throws {
        let progress = LessonProgress(
            id: UUID(),
            moduleType: module,
            lessonIdentifier: lessonID,
            completedAt: Date(),
            accuracyScore: accuracyScore,
            starsEarned: starsEarned,
            attemptCount: 1
        )

        try await progressRepository.saveProgress(progress, for: profileID)

        if starsEarned > 0 {
            try await profileRepository.addStars(starsEarned, to: profileID)
        }
    }
}

final class ValidateStrokeAccuracyUseCase {
    private let mlService: MLServiceProtocol

    init(mlService: MLServiceProtocol) {
        self.mlService = mlService
    }

    func execute(
        drawnPoints: [CGPoint],
        referencePath: TracingPath,
        frameSize: CGSize
    ) -> StrokeValidationResult {
        mlService.validateStroke(
            drawnPoints: drawnPoints,
            referencePath: referencePath,
            frameSize: frameSize
        )
    }
}

final class RecognizeDrawnShapeUseCase {
    private let mlService: MLServiceProtocol

    init(mlService: MLServiceProtocol) {
        self.mlService = mlService
    }

    func execute(image: CGImage) async throws -> ShapeClassificationResult {
        try await mlService.classifyShape(image: image)
    }
}
