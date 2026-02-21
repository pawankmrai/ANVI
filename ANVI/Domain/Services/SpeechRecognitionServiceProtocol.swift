import Foundation

protocol SpeechRecognitionServiceProtocol: AnyObject {
    var isAvailable: Bool { get }
    var isListening: Bool { get }

    func requestAuthorization() async -> Bool
    func startListening() async throws -> AsyncStream<SpeechResult>
    func stopListening()
    func evaluatePronunciation(expected: String, recognized: String) -> Double
}
