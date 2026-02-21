import Foundation
import Observation

@Observable
@MainActor
final class PhonicsLessonViewModel {
    var currentIndex = 0
    var isPlaying = false
    var starsEarned = 0
    var isCompleted = false

    private let lessons: [PhonicsLesson]
    private let speechService: SpeechServiceProtocol
    private let avatarViewModel: AvatarViewModel
    private let recordProgressUseCase: RecordLessonProgressUseCase
    private let profileID: UUID

    var currentLesson: PhonicsLesson? { lessons.indices.contains(currentIndex) ? lessons[currentIndex] : nil }
    var progress: Double { lessons.isEmpty ? 0 : Double(currentIndex) / Double(lessons.count) }
    var isLastLesson: Bool { currentIndex >= lessons.count - 1 }

    init(
        lessons: [PhonicsLesson],
        speechService: SpeechServiceProtocol,
        avatarViewModel: AvatarViewModel,
        recordProgressUseCase: RecordLessonProgressUseCase,
        profileID: UUID
    ) {
        self.lessons = lessons
        self.speechService = speechService
        self.avatarViewModel = avatarViewModel
        self.recordProgressUseCase = recordProgressUseCase
        self.profileID = profileID
    }

    func onAppear() {
        guard let lesson = currentLesson else { return }
        avatarViewModel.handleEvent(.lessonStart(module: "reading"))
        playPhoneme(lesson.letter)
    }

    func playPhoneme(_ letter: String) {
        guard !isPlaying else { return }
        isPlaying = true
        Task {
            await speechService.speak(
                "\(letter)… \(letter.phoneme)… \(currentLesson?.exampleWord ?? "")",
                languageCode: "en-US",
                rate: AppConstants.Speech.childRate
            )
            isPlaying = false
        }
    }

    func playCurrentLetter() {
        guard let lesson = currentLesson else { return }
        playPhoneme(lesson.letter)
    }

    func nextLesson() {
        starsEarned += 1
        avatarViewModel.handleEvent(.correctAnswer)

        if isLastLesson {
            completeModule()
        } else {
            currentIndex += 1
            if let lesson = currentLesson {
                playPhoneme(lesson.letter)
            }
        }
    }

    private func completeModule() {
        isCompleted = true
        avatarViewModel.triggerReward()
        Task {
            try? await recordProgressUseCase.execute(
                profileID: profileID,
                module: AppConstants.Module.read,
                lessonID: "phonics_complete",
                accuracyScore: 100,
                starsEarned: min(starsEarned, 3)
            )
        }
    }
}
