import Foundation

struct PhonicsLesson: Identifiable, Codable {
    let id: String
    let letter: String          // "A"
    let phoneme: String         // "ay"
    let exampleWord: String     // "Apple"
    let imageName: String       // asset name (maps from JSON "exampleImageName")
    let audioFileName: String?  // bundled audio; nullable (JSON: "soundFile")
    let difficulty: Int

    enum CodingKeys: String, CodingKey {
        case id, letter, phoneme, exampleWord, difficulty
        case imageName = "exampleImageName"
        case audioFileName = "soundFile"
    }
}

struct WordItem: Identifiable, Codable {
    let id: String
    let word: String
    let imageName: String
    let phonemes: [String]      // ["A", "P", "P", "L", "E"]
    let syllables: [String]     // ["cat"] or ["ap", "ple"]
    let difficulty: Int
    let ageGroup: String
    let sentence: String?       // Example sentence for sentence writing practice
}

struct StoryContent: Identifiable, Codable {
    let id: String
    let title: String
    let pages: [StoryPage]
    let difficulty: Int
    let ageGroup: String
    let estimatedReadingMinutes: Int    // JSON: "estimatedMinutes"

    enum CodingKeys: String, CodingKey {
        case id, title, pages, difficulty, ageGroup
        case estimatedReadingMinutes = "estimatedMinutes"
    }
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
