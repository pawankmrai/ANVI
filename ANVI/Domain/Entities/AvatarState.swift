import Foundation

enum AvatarExpression: String, CaseIterable {
    case idle = "avatar_idle"
    case happy = "avatar_happy"
    case thinking = "avatar_thinking"
    case encouraging = "avatar_encouraging"
    case celebrating = "avatar_celebrating"
    case listening = "avatar_listening"
    case speaking = "avatar_speaking"

    var lottieFileName: String { rawValue }

    var displayName: String {
        switch self {
        case .idle: "Resting"
        case .happy: "Happy"
        case .thinking: "Thinking"
        case .encouraging: "Encouraging"
        case .celebrating: "Celebrating"
        case .listening: "Listening"
        case .speaking: "Speaking"
        }
    }
}

enum DialogEvent {
    case appOpen
    case lessonStart(module: String)
    case correctAnswer
    case wrongAnswer
    case lessonComplete(module: String)
    case streakMilestone(count: Int)
    case badgeUnlocked(title: String)
    case greetChild(name: String)
    case encourageRetry
    case celebratePerfectScore
}

struct AvatarState {
    var expression: AvatarExpression
    var currentDialog: String
    var isLipSyncing: Bool
    var isListening: Bool

    static let initial = AvatarState(
        expression: .idle,
        currentDialog: "",
        isLipSyncing: false,
        isListening: false
    )
}

struct WordBoundaryEvent {
    let characterRange: NSRange
    let elapsedTime: TimeInterval
    let word: String
}
