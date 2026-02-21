import SwiftUI

struct KidButtonStyle: ButtonStyle {
    var background: Color = AppTheme.Colors.primary
    var foreground: Color = .white
    var cornerRadius: CGFloat = AppTheme.CornerRadius.lg

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(foreground)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(AppAnimations.bouncy, value: configuration.isPressed)
    }
}

struct BounceAnimation: ViewModifier {
    @State private var isAnimating = false
    let trigger: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(isAnimating ? 1.15 : 1.0)
            .onChange(of: trigger) { _, newValue in
                if newValue {
                    withAnimation(AppAnimations.bouncy) {
                        isAnimating = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        withAnimation(AppAnimations.bouncy) {
                            isAnimating = false
                        }
                    }
                }
            }
    }
}

extension View {
    func bounceEffect(trigger: Bool) -> some View {
        modifier(BounceAnimation(trigger: trigger))
    }
}

// Pulse effect for the microphone button when listening
struct PulseModifier: ViewModifier {
    @State private var scale: CGFloat = 1.0
    let isActive: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onChange(of: isActive) { _, active in
                if active {
                    withAnimation(AppAnimations.pulseRepeat) {
                        scale = 1.2
                    }
                } else {
                    withAnimation {
                        scale = 1.0
                    }
                }
            }
    }
}

extension View {
    func pulseEffect(isActive: Bool) -> some View {
        modifier(PulseModifier(isActive: isActive))
    }
}
