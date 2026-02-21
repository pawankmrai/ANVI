import SwiftUI

@Observable
@MainActor
final class WriteModuleViewModel {
    var letters: [String] = (65...90).compactMap { Unicode.Scalar($0).map { String($0) } }
    var recentLetters: [String] = []
    var totalStars: Int = 0
    var isLoading: Bool = false

    private let lessonRepository: any LessonRepositoryProtocol
    private let progressUseCase: RecordLessonProgressUseCase
    private let profileID: UUID

    init(
        lessonRepository: any LessonRepositoryProtocol,
        progressUseCase: RecordLessonProgressUseCase,
        profileID: UUID
    ) {
        self.lessonRepository = lessonRepository
        self.progressUseCase = progressUseCase
        self.profileID = profileID
        Task { await loadProgress() }
    }

    private func loadProgress() async {
        isLoading = true
        defer { isLoading = false }
        // In a real implementation, load recent practice data from repository
    }

    func difficulty(for letter: String) -> Int {
        // Assign relative difficulty based on letter complexity
        let easy = "ILTVWXYZiltwvxyz"
        let hard = "BDGOQRSbdgopqrs"
        if easy.contains(letter) { return 1 }
        if hard.contains(letter) { return 3 }
        return 2
    }
}
