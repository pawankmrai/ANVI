import Foundation
import Observation

@Observable
@MainActor
final class PronunciationFeedbackViewModel {
    var isListening = false
    var transcript = ""
    var pronunciationScore: Double = 0
    var isAuthorized = false
    var errorMessage: String?

    let expectedWord: String
    private let recognitionService: SpeechRecognitionServiceProtocol
    private var listenTask: Task<Void, Never>?

    init(expectedWord: String, recognitionService: SpeechRecognitionServiceProtocol) {
        self.expectedWord = expectedWord
        self.recognitionService = recognitionService
    }

    var scoreLabel: String {
        switch pronunciationScore {
        case 0.9...: "Excellent!"
        case 0.7..<0.9: "Good job!"
        case 0.5..<0.7: "Keep practicing!"
        default: "Try again!"
        }
    }

    var scoreColor: Color {
        switch pronunciationScore {
        case 0.9...: AppTheme.Colors.success
        case 0.7..<0.9: AppTheme.Colors.accent
        case 0.5..<0.7: AppTheme.Colors.warning
        default: AppTheme.Colors.error
        }
    }

    func requestAuthorization() async {
        isAuthorized = await recognitionService.requestAuthorization()
    }

    func startListening() {
        guard isAuthorized, !isListening else { return }
        isListening = true
        transcript = ""
        pronunciationScore = 0

        listenTask = Task {
            do {
                let stream = try await recognitionService.startListening()
                for await result in stream {
                    self.transcript = result.transcript
                    self.pronunciationScore = self.recognitionService.evaluatePronunciation(
                        expected: self.expectedWord,
                        recognized: result.transcript
                    )
                }
                self.isListening = false
            } catch {
                self.errorMessage = error.localizedDescription
                self.isListening = false
            }
        }
    }

    func stopListening() {
        listenTask?.cancel()
        listenTask = nil
        recognitionService.stopListening()
        isListening = false
    }
}

import SwiftUI  // for Color in scoreColor
