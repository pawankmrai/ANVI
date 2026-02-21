import SwiftUI

extension View {
    // MARK: - Conditional modifier
    @ViewBuilder
    func `if`<Transform: View>(
        _ condition: Bool,
        transform: (Self) -> Transform
    ) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    // MARK: - Shadow helper
    func anviShadow(_ style: ShadowStyle) -> some View {
        self.shadow(color: style.color, radius: style.radius, x: style.x, y: style.y)
    }

    // MARK: - Rounded card
    func cardStyle(
        background: Color = AppTheme.Colors.surface,
        cornerRadius: CGFloat = AppTheme.CornerRadius.md,
        shadow: ShadowStyle = AppTheme.Shadow.small
    ) -> some View {
        self
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .anviShadow(shadow)
    }

    // MARK: - Bounce tap effect
    func bounceTap(scale: CGFloat = 0.95) -> some View {
        self.buttonStyle(BounceButtonStyle(scale: scale))
    }

    // MARK: - Hide keyboard
    func hideKeyboard() -> some View {
        self.onTapGesture {
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil, from: nil, for: nil
            )
        }
    }

    // MARK: - Full width
    func expandWidth(alignment: Alignment = .center) -> some View {
        self.frame(maxWidth: .infinity, alignment: alignment)
    }

    // MARK: - Full height
    func expandHeight(alignment: Alignment = .center) -> some View {
        self.frame(maxHeight: .infinity, alignment: alignment)
    }

    // MARK: - Fill parent
    func fillParent(alignment: Alignment = .center) -> some View {
        self.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
    }
}

// MARK: - Bounce button style
struct BounceButtonStyle: ButtonStyle {
    let scale: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(AppAnimations.bouncy, value: configuration.isPressed)
    }
}
