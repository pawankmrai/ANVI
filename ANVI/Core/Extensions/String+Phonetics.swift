import Foundation

extension String {
    // MARK: - Phoneme helpers
    var phoneme: String {
        guard let first = self.uppercased().first else { return self }
        return String.phonemeMap[String(first)] ?? self.uppercased()
    }

    var syllableCount: Int {
        let vowels = CharacterSet(charactersIn: "aeiouAEIOU")
        var count = 0
        var prevWasVowel = false
        for char in self.unicodeScalars {
            let isVowel = vowels.contains(char)
            if isVowel && !prevWasVowel { count += 1 }
            prevWasVowel = isVowel
        }
        return max(1, count)
    }

    // Returns word split into syllable groups for highlight-as-you-read
    var syllables: [String] {
        // Simple vowel-cluster based split for MVP (English only)
        var result: [String] = []
        var current = ""
        let vowels = "aeiouAEIOU"
        for char in self {
            current.append(char)
            if vowels.contains(char) && current.count > 1 {
                result.append(current)
                current = ""
            }
        }
        if !current.isEmpty { result.append(current) }
        return result.isEmpty ? [self] : result
    }

    // Check if string is a valid child name (letters + spaces only)
    var isValidChildName: Bool {
        !self.trimmingCharacters(in: .whitespaces).isEmpty &&
        self.unicodeScalars.allSatisfy { CharacterSet.letters.union(.whitespaces).contains($0) }
    }

    // Clean whitespace
    var trimmed: String {
        self.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let phonemeMap: [String: String] = [
        "A": "ay", "B": "buh", "C": "kuh", "D": "duh",
        "E": "ee", "F": "fuh", "G": "guh", "H": "huh",
        "I": "eye", "J": "jay", "K": "kay", "L": "luh",
        "M": "muh", "N": "nuh", "O": "oh", "P": "puh",
        "Q": "kwuh", "R": "ruh", "S": "suh", "T": "tuh",
        "U": "yoo", "V": "vuh", "W": "wuh", "X": "ex",
        "Y": "yuh", "Z": "zuh"
    ]
}
