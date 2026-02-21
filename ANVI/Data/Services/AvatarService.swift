import Foundation
import Observation
import OSLog

@Observable
@MainActor
final class AvatarService: AvatarServiceProtocol {
    private(set) var currentExpression: AvatarExpression = .idle
    private(set) var currentDialog: String = ""
    private(set) var isLipSyncing: Bool = false

    private var lipSyncTask: Task<Void, Never>?

    // MARK: - Expression FSM
    func setExpression(_ expression: AvatarExpression) {
        withAnimation(AppAnimations.standard) {
            currentExpression = expression
        }
        Logger.avatar.debug("Expression → \(expression.rawValue)")
    }

    // MARK: - Lip Sync
    func beginLipSync(wordBoundaryStream: AsyncStream<WordBoundaryEvent>) {
        isLipSyncing = true
        setExpression(.speaking)

        lipSyncTask = Task {
            for await _ in wordBoundaryStream {
                // Alternate mouth open/close for each word boundary
                let isOpen = Int.random(in: 0...1) == 0
                _ = isOpen
                // Real Lottie integration would control frame here
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
            await MainActor.run {
                self.isLipSyncing = false
                self.setExpression(.idle)
            }
        }
    }

    func endLipSync() {
        lipSyncTask?.cancel()
        lipSyncTask = nil
        isLipSyncing = false
        setExpression(.idle)
    }

    // MARK: - Dialog (Rule-based)
    func handleEvent(_ event: DialogEvent) -> String {
        let dialog = dialogResponse(for: event)
        currentDialog = dialog
        updateExpressionForEvent(event)
        return dialog
    }

    func triggerReward() {
        setExpression(.celebrating)
        currentDialog = Self.celebrationLines.randomElement() ?? "Amazing job!"
    }

    func triggerEncouragement() {
        setExpression(.encouraging)
        currentDialog = Self.encouragementLines.randomElement() ?? "You can do it!"
    }

    // MARK: - Private
    private func updateExpressionForEvent(_ event: DialogEvent) {
        switch event {
        case .appOpen, .greetChild:
            setExpression(.happy)
        case .lessonStart:
            setExpression(.thinking)
        case .correctAnswer:
            setExpression(.happy)
        case .wrongAnswer:
            setExpression(.encouraging)
        case .lessonComplete, .badgeUnlocked:
            setExpression(.celebrating)
        case .streakMilestone:
            setExpression(.celebrating)
        case .encourageRetry:
            setExpression(.encouraging)
        case .celebratePerfectScore:
            setExpression(.celebrating)
        }
    }

    private func dialogResponse(for event: DialogEvent) -> String {
        switch event {
        case .appOpen:
            return Self.greetingLines.randomElement() ?? "Hello! Let's learn together!"
        case .greetChild(let name):
            return "Hi \(name)! Ready to learn today?"
        case .lessonStart(let module):
            return "Let's work on \(module) together! You've got this!"
        case .correctAnswer:
            return Self.correctLines.randomElement() ?? "Great job!"
        case .wrongAnswer:
            return Self.tryAgainLines.randomElement() ?? "Good try! Let's try again."
        case .lessonComplete(let module):
            return "Wonderful! You finished \(module)! I'm so proud of you!"
        case .streakMilestone(let count):
            return "Wow, \(count) in a row! You're on fire! 🔥"
        case .badgeUnlocked(let title):
            return "You earned the \(title) badge! Brilliant work!"
        case .encourageRetry:
            return Self.encouragementLines.randomElement() ?? "Keep trying, you're doing great!"
        case .celebratePerfectScore:
            return "PERFECT! That was incredible! You're a superstar!"
        }
    }

    // MARK: - Dialog Lines
    private static let greetingLines = [
        "Hello! Let's learn something amazing today!",
        "Good to see you! Ready for some fun learning?",
        "Hi there, superstar! Let's get started!",
        "Welcome back! I've been waiting to learn with you!"
    ]

    private static let correctLines = [
        "Excellent! That's exactly right!",
        "Amazing work! You nailed it!",
        "Brilliant! You're so smart!",
        "Yes! That's perfect! Keep going!",
        "Wow, you got it! I knew you could!"
    ]

    private static let tryAgainLines = [
        "Good try! Let's give it another go.",
        "Almost there! Try one more time.",
        "That's okay! Every try makes you smarter.",
        "Don't worry! Practice makes perfect.",
        "You're learning! Try again — you can do it!"
    ]

    private static let encouragementLines = [
        "You can do it! I believe in you!",
        "Keep going! You're getting better every second!",
        "Don't give up! You're so close!",
        "I know it's a bit tricky, but you've got this!",
        "Every great learner practices. You're amazing!"
    ]

    private static let celebrationLines = [
        "AMAZING! You are a superstar!",
        "WOW! That was fantastic!",
        "Brilliant! I'm SO proud of you!",
        "INCREDIBLE! You did it!",
        "You're a champion learner! Hooray!"
    ]
}
