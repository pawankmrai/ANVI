import Foundation
import Observation

@Observable
@MainActor
final class StoryReaderViewModel {
    var currentPageIndex = 0
    var highlightedRange: NSRange?
    var isReading = false

    private let story: StoryContent
    private let speechService: SpeechServiceProtocol
    private let recordProgressUseCase: RecordLessonProgressUseCase
    private let profileID: UUID
    private var readingTask: Task<Void, Never>?

    var currentPage: StoryPage? {
        story.pages.indices.contains(currentPageIndex) ? story.pages[currentPageIndex] : nil
    }

    var isLastPage: Bool { currentPageIndex >= story.pages.count - 1 }
    var progress: Double { story.pages.isEmpty ? 0 : Double(currentPageIndex + 1) / Double(story.pages.count) }

    init(
        story: StoryContent,
        speechService: SpeechServiceProtocol,
        recordProgressUseCase: RecordLessonProgressUseCase,
        profileID: UUID
    ) {
        self.story = story
        self.speechService = speechService
        self.recordProgressUseCase = recordProgressUseCase
        self.profileID = profileID
    }

    func readCurrentPage() {
        guard let page = currentPage else { return }
        stopReading()
        isReading = true

        readingTask = Task {
            // Listen to word boundaries for highlight-as-you-read
            let stream = speechService.wordBoundaryStream
            Task {
                for await event in stream {
                    if !Task.isCancelled {
                        self.highlightedRange = event.characterRange
                    }
                }
            }
            await speechService.speak(page.text, languageCode: "en-US", rate: AppConstants.Speech.childRate)
            self.isReading = false
            self.highlightedRange = nil
        }
    }

    func stopReading() {
        readingTask?.cancel()
        readingTask = nil
        speechService.stop()
        isReading = false
        highlightedRange = nil
    }

    func nextPage() {
        stopReading()
        if isLastPage {
            completeStory()
        } else {
            currentPageIndex += 1
        }
    }

    func previousPage() {
        stopReading()
        if currentPageIndex > 0 {
            currentPageIndex -= 1
        }
    }

    private func completeStory() {
        Task {
            try? await recordProgressUseCase.execute(
                profileID: profileID,
                module: AppConstants.Module.read,
                lessonID: story.id,
                accuracyScore: 100,
                starsEarned: 3
            )
        }
    }
}
