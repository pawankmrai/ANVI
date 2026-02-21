import Foundation

enum AppRoute: Hashable {
    // MARK: - Onboarding
    case welcome
    case parentalConsent
    case childProfileSetup
    case ageGroupSelection

    // MARK: - Home
    case home

    // MARK: - Read Module
    case readModuleHome
    case phonicsLesson(lessonID: String)
    case wordRecognition(wordID: String)
    case storyReader(storyID: String)
    case pronunciationFeedback(expected: String)
    case readLessonCompletion(stars: Int, module: String)

    // MARK: - Write Module
    case writeModuleHome
    case letterTracing(letter: String)
    case wordWriting(wordID: String)
    case sentenceWriting(sentenceID: String)
    case writeLessonCompletion(stars: Int, module: String)

    // MARK: - Draw Module
    case drawModuleHome
    case freeDrawing
    case guidedDrawingTask(taskID: String)
    case shapeRecognitionResult(label: String, confidence: Double)
    case objectRecognitionResult(label: String, confidence: Double)

    // MARK: - Rewards
    case rewardsCelebration(stars: Int, message: String)
    case badgeGallery
    case badgeDetail(badgeID: String)

    // MARK: - Parent Dashboard
    case parentGate
    case parentDashboard
    case progressSummary
    case skillHeatmap
    case screenTimeLimits
    case languageSelection
    case difficultyControl
    case privacySettings
    case dataDeleteConfirmation
}
