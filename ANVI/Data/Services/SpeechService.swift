import AVFoundation
import OSLog

@MainActor
final class SpeechService: NSObject, SpeechServiceProtocol {
    private let synthesizer = AVSpeechSynthesizer()
    private var wordBoundaryContinuation: AsyncStream<WordBoundaryEvent>.Continuation?

    private(set) var isSpeaking = false

    lazy var wordBoundaryStream: AsyncStream<WordBoundaryEvent> = {
        AsyncStream { continuation in
            self.wordBoundaryContinuation = continuation
        }
    }()

    override init() {
        super.init()
        synthesizer.delegate = self
        configureAudioSession()
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .spokenAudio,
                options: [.duckOthers]
            )
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            Logger.speech.error("Audio session configuration failed: \(error)")
        }
    }

    func speak(_ text: String, languageCode: String = "en-US", rate: Float = AppConstants.Speech.childRate) async {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: languageCode)
        utterance.rate = rate
        utterance.pitchMultiplier = AppConstants.Speech.defaultPitch
        utterance.postUtteranceDelay = 0.1

        synthesizer.speak(utterance)
        isSpeaking = true
        Logger.speech.debug("Speaking: \(text)")
    }

    func speakPhoneme(_ phoneme: String) async {
        await speak(phoneme, languageCode: "en-US", rate: 0.3)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
    }

    func pause() {
        synthesizer.pauseSpeaking(at: .word)
    }

    func resume() {
        synthesizer.continueSpeaking()
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension SpeechService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        willSpeakRangeOfSpeechString characterRange: NSRange,
        utterance: AVSpeechUtterance
    ) {
        let word = (utterance.speechString as NSString).substring(with: characterRange)
        let event = WordBoundaryEvent(
            characterRange: characterRange,
            elapsedTime: 0,
            word: word
        )
        Task { @MainActor in
            self.wordBoundaryContinuation?.yield(event)
        }
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            self.isSpeaking = false
        }
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didCancel utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            self.isSpeaking = false
        }
    }
}
