import Foundation

protocol LessonRepositoryProtocol {
    func fetchPhonicsLessons(ageGroup: String) async throws -> [PhonicsLesson]
    func fetchWords(ageGroup: String) async throws -> [WordItem]
    func fetchStories(ageGroup: String) async throws -> [StoryContent]
    func fetchDrawingTasks(ageGroup: String) async throws -> [DrawingTask]
    func fetchTracingPath(letter: String) async throws -> TracingPath?
}
