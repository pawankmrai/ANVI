import Speech
import AVFoundation
import OSLog

final class SpeechRecognitionService: SpeechRecognitionServiceProtocol {
    private var recognizer: SFSpeechRecognizer?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var resultContinuation: AsyncStream<SpeechResult>.Continuation?

    private(set) var isAvailable = false
    private(set) var isListening = false

    init(languageCode: String = "en-US") {
        let locale = Locale(identifier: languageCode)
        recognizer = SFSpeechRecognizer(locale: locale)
        recognizer?.supportsOnDeviceRecognition = true
        isAvailable = recognizer?.isAvailable ?? false
    }

    func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    func startListening() async throws -> AsyncStream<SpeechResult> {
        guard let recognizer, recognizer.isAvailable else {
            throw RecognitionError.notAvailable
        }

        stopListening()

        let stream = AsyncStream<SpeechResult> { continuation in
            self.resultContinuation = continuation
        }

        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        let inputNode = audioEngine.inputNode
        request = SFSpeechAudioBufferRecognitionRequest()

        guard let request else { throw RecognitionError.requestFailed }

        // On-device only — privacy requirement
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result {
                let transcript = result.bestTranscription.formattedString
                let confidence = Double(result.bestTranscription.segments.last?.confidence ?? 0)
                let speechResult = SpeechResult(
                    transcript: transcript,
                    confidence: confidence,
                    pronunciationScore: confidence
                )
                self.resultContinuation?.yield(speechResult)

                if result.isFinal {
                    self.resultContinuation?.finish()
                    self.isListening = false
                }
            }
            if error != nil || result?.isFinal == true {
                self.stopListening()
            }
        }

        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.request?.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()
        isListening = true

        return stream
    }

    func stopListening() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        request = nil
        isListening = false
        resultContinuation?.finish()
        resultContinuation = nil
    }

    func evaluatePronunciation(expected: String, recognized: String) -> Double {
        let expected = expected.lowercased().trimmingCharacters(in: .whitespaces)
        let recognized = recognized.lowercased().trimmingCharacters(in: .whitespaces)
        if expected == recognized { return 1.0 }
        let distance = levenshteinDistance(expected, recognized)
        let maxLength = max(expected.count, recognized.count)
        guard maxLength > 0 else { return 1.0 }
        return max(0, 1.0 - Double(distance) / Double(maxLength))
    }

    private func levenshteinDistance(_ s1: String, _ s2: String) -> Int {
        let s1 = Array(s1), s2 = Array(s2)
        let m = s1.count, n = s2.count
        var dp = [[Int]](repeating: [Int](repeating: 0, count: n + 1), count: m + 1)
        for i in 0...m { dp[i][0] = i }
        for j in 0...n { dp[0][j] = j }
        for i in 1...m {
            for j in 1...n {
                if s1[i-1] == s2[j-1] {
                    dp[i][j] = dp[i-1][j-1]
                } else {
                    dp[i][j] = 1 + min(dp[i-1][j], dp[i][j-1], dp[i-1][j-1])
                }
            }
        }
        return dp[m][n]
    }
}

enum RecognitionError: LocalizedError {
    case notAvailable
    case requestFailed
    case notAuthorized

    var errorDescription: String? {
        switch self {
        case .notAvailable: "Speech recognition is not available on this device."
        case .requestFailed: "Failed to create recognition request."
        case .notAuthorized: "Speech recognition permission was not granted."
        }
    }
}
