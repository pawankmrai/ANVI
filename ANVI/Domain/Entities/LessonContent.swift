import Foundation

struct PhonicsLesson: Identifiable, Codable {
    let id: String
    let letter: String          // "A"
    let phoneme: String         // "ay"
    let exampleWord: String     // "Apple"
    let imageName: String       // asset name
    let audioFileName: String   // bundled audio or TTS fallback
    let difficulty: String
}

struct WordItem: Identifiable, Codable {
    let id: String
    let word: String
    let imageName: String
    let phonemes: [String]      // ["A", "P", "P", "L", "E"]
    let difficulty: String
    let ageGroup: String
}

struct StoryContent: Identifiable, Codable {
    let id: String
    let title: String
    let pages: [StoryPage]
    let difficulty: String
    let ageGroup: String
    let estimatedReadingMinutes: Int
}

struct StoryPage: Identifiable, Codable {
    let id: String
    let text: String
    let imageName: String
    let highlightWords: [HighlightWord]
}

struct HighlightWord: Codable {
    let word: String
    let startIndex: Int
    let endIndex: Int
}

struct LessonCompletion {
    let lessonID: String
    let moduleType: String
    let accuracyScore: Double
    let starsEarned: Int
    let completedAt: Date
}
