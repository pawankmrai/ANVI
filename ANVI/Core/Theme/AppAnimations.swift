import SwiftUI

enum AppAnimations {
    // MARK: - Spring presets
    static let bouncy = Animation.spring(response: 0.4, dampingFraction: 0.6)
    static let snappy = Animation.spring(response: 0.3, dampingFraction: 0.7)
    static let gentle = Animation.spring(response: 0.6, dampingFraction: 0.8)
    static let wobbly = Animation.spring(response: 0.5, dampingFraction: 0.4)

    // MARK: - Ease animations
    static let quick = Animation.easeInOut(duration: 0.2)
    static let standard = Animation.easeInOut(duration: 0.35)
    static let slow = Animation.easeInOut(duration: 0.6)

    // MARK: - Repeat animations
    static let pulseRepeat = Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true)
    static let spinRepeat = Animation.linear(duration: 1.5).repeatForever(autoreverses: false)

    // MARK: - Durations (seconds)
    enum Duration {
        static let instant: Double = 0.1
        static let fast: Double = 0.2
        static let normal: Double = 0.35
        static let slow: Double = 0.6
        static let celebration: Double = 1.5
        static let avatarTransition: Double = 0.4
    }
}
