import Foundation
import Observation

@Observable
@MainActor
final class ReadModuleViewModel {
    var phonicsLessons: [PhonicsLesson] = []
    var words: [WordItem] = []
    var stories: [StoryContent] = []
    var isLoading = false
    var errorMessage: String?

    private let fetchPhonicsUseCase: FetchPhonicsLessonsUseCase
    private let fetchWordsUseCase: FetchWordsUseCase
    private let fetchStoriesUseCase: FetchStoriesUseCase
    private let ageGroup: String

    init(
        fetchPhonicsUseCase: FetchPhonicsLessonsUseCase,
        fetchWordsUseCase: FetchWordsUseCase,
        fetchStoriesUseCase: FetchStoriesUseCase,
        ageGroup: String
    ) {
        self.fetchPhonicsUseCase = fetchPhonicsUseCase
        self.fetchWordsUseCase = fetchWordsUseCase
        self.fetchStoriesUseCase = fetchStoriesUseCase
        self.ageGroup = ageGroup
    }

    func onAppear() {
        Task { await loadContent() }
    }

    private func loadContent() async {
        isLoading = true
        do {
            async let lessons = fetchPhonicsUseCase.execute(ageGroup: ageGroup)
            async let wordList = fetchWordsUseCase.execute(ageGroup: ageGroup)
            async let storyList = fetchStoriesUseCase.execute(ageGroup: ageGroup)
            (phonicsLessons, words, stories) = try await (lessons, wordList, storyList)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
