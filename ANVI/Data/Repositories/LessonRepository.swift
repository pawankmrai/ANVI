import Foundation

final class LessonRepository: LessonRepositoryProtocol {
    private let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func fetchPhonicsLessons(ageGroup: String) async throws -> [PhonicsLesson] {
        let all: [PhonicsLesson] = try loadJSON(filename: "PhonicsContent")
        return all  // All age groups get full alphabet; difficulty filters per lesson
    }

    func fetchWords(ageGroup: String) async throws -> [WordItem] {
        let all: [WordItem] = try loadJSON(filename: "WordList")
        return all.filter { $0.ageGroup == ageGroup || $0.ageGroup == "all" }
    }

    func fetchStories(ageGroup: String) async throws -> [StoryContent] {
        let all: [StoryContent] = try loadJSON(filename: "Stories")
        return all.filter { $0.ageGroup == ageGroup || $0.ageGroup == "all" }
    }

    func fetchDrawingTasks(ageGroup: String) async throws -> [DrawingTask] {
        let all: [DrawingTask] = try loadJSON(filename: "DrawingTasks")
        return all.filter { $0.ageGroup == ageGroup || $0.ageGroup == "all" }
    }

    func fetchTracingPath(letter: String) async throws -> TracingPath? {
        let all: [TracingPath] = try loadJSON(filename: "TracingPaths")
        return all.first { $0.letter.uppercased() == letter.uppercased() }
    }

    private func loadJSON<T: Decodable>(filename: String) throws -> T {
        guard let url = bundle.url(forResource: filename, withExtension: "json") else {
            throw RepositoryError.fileNotFound(filename)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
}

enum RepositoryError: LocalizedError {
    case fileNotFound(String)
    case decodingFailed(String)

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let name): "Content file '\(name).json' not found in bundle."
        case .decodingFailed(let name): "Failed to decode '\(name)'."
        }
    }
}
