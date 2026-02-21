import UIKit

@MainActor
final class HapticManager {
    static let shared = HapticManager()
    private init() {}

    // MARK: - Impact
    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    func lightImpact() { impact(.light) }
    func mediumImpact() { impact(.medium) }
    func heavyImpact() { impact(.heavy) }

    // MARK: - Notification
    func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
    }

    func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.error)
    }

    // MARK: - Selection
    func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    // MARK: - Semantic helpers
    func correctAnswer() { success() }
    func wrongAnswer() { error() }
    func lessonComplete() {
        success()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            self.success()
        }
    }
    func buttonTap() { lightImpact() }
    func strokeOnTrack() { selection() }
    func strokeOffTrack() { warning() }
}
