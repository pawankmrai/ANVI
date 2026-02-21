import Foundation
import Observation

@Observable
@MainActor
final class AvatarViewModel {
    private let avatarService: AvatarServiceProtocol
    private let speechService: SpeechServiceProtocol

    var expression: AvatarExpression = .idle
    var dialog: String = ""
    var isLipSyncing: Bool = false
    var isSpeaking: Bool = false

    init(avatarService: AvatarServiceProtocol, speechService: SpeechServiceProtocol) {
        self.avatarService = avatarService
        self.speechService = speechService
    }

    func greet(childName: String) {
        let text = avatarService.handleEvent(.greetChild(name: childName))
        Task {
            await speakWithLipSync(text)
        }
    }

    func handleEvent(_ event: DialogEvent) {
        let text = avatarService.handleEvent(event)
        Task {
            await speakWithLipSync(text)
        }
    }

    func speakText(_ text: String) {
        Task {
            await speakWithLipSync(text)
        }
    }

    private func speakWithLipSync(_ text: String) async {
        dialog = text
        expression = avatarService.currentExpression
        avatarService.beginLipSync(wordBoundaryStream: speechService.wordBoundaryStream)
        isLipSyncing = true
        isSpeaking = true
        await speechService.speak(text, languageCode: "en-US", rate: AppConstants.Speech.childRate)
        avatarService.endLipSync()
        isLipSyncing = false
        isSpeaking = false
        expression = .idle
    }

    func stopSpeaking() {
        speechService.stop()
        avatarService.endLipSync()
        isLipSyncing = false
        isSpeaking = false
    }

    func setExpression(_ expression: AvatarExpression) {
        self.expression = expression
        avatarService.setExpression(expression)
    }
}
