import Foundation

protocol SpeechServiceProtocol: AnyObject {
    var wordBoundaryStream: AsyncStream<WordBoundaryEvent> { get }
    var isSpeaking: Bool { get }

    func speak(_ text: String, languageCode: String, rate: Float) async
    func speakPhoneme(_ phoneme: String) async
    func stop()
    func pause()
    func resume()
}
