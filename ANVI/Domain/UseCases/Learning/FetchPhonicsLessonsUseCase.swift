import Foundation

final class FetchPhonicsLessonsUseCase {
    private let repository: LessonRepositoryProtocol

    init(repository: LessonRepositoryProtocol) {
        self.repository = repository
    }

    func execute(ageGroup: String) async throws -> [PhonicsLesson] {
        try await repository.fetchPhonicsLessons(ageGroup: ageGroup)
    }
}

final class FetchStoriesUseCase {
    private let repository: LessonRepositoryProtocol

    init(repository: LessonRepositoryProtocol) {
        self.repository = repository
    }

    func execute(ageGroup: String) async throws -> [StoryContent] {
        try await repository.fetchStories(ageGroup: ageGroup)
    }
}

final class FetchWordsUseCase {
    private let repository: LessonRepositoryProtocol

    init(repository: LessonRepositoryProtocol) {
        self.repository = repository
    }

    func execute(ageGroup: String) async throws -> [WordItem] {
        try await repository.fetchWords(ageGroup: ageGroup)
    }
}

final class FetchDrawingTasksUseCase {
    private let repository: LessonRepositoryProtocol

    init(repository: LessonRepositoryProtocol) {
        self.repository = repository
    }

    func execute(ageGroup: String) async throws -> [DrawingTask] {
        try await repository.fetchDrawingTasks(ageGroup: ageGroup)
    }
}
