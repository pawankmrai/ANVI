import SwiftUI

struct ANVIButton: View {
    enum Style {
        case primary, secondary, ghost, danger
    }

    let title: String
    let icon: String?
    let style: Style
    let isLoading: Bool
    let action: () -> Void

    init(
        _ title: String,
        icon: String? = nil,
        style: Style = .primary,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticManager.shared.buttonTap()
            action()
        }) {
            HStack(spacing: AppTheme.Spacing.xs) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: foregroundColor))
                        .scaleEffect(0.8)
                } else {
                    if let icon {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    Text(title)
                        .font(AppTheme.Typography.body(16, weight: .semibold))
                }
            }
            .foregroundColor(foregroundColor)
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(borderColor, lineWidth: style == .ghost ? 2 : 0)
            )
            .anviShadow(style == .primary ? AppTheme.Shadow.colored : AppTheme.Shadow.small)
        }
        .buttonStyle(BounceButtonStyle(scale: 0.96))
        .disabled(isLoading)
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: AppTheme.Colors.textOnPrimary
        case .secondary: AppTheme.Colors.primary
        case .ghost: AppTheme.Colors.primary
        case .danger: .white
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: AppTheme.Colors.primary
        case .secondary: AppTheme.Colors.primaryLight.opacity(0.15)
        case .ghost: .clear
        case .danger: AppTheme.Colors.error
        }
    }

    private var borderColor: Color {
        switch style {
        case .ghost: AppTheme.Colors.primary
        default: .clear
        }
    }
}

// MARK: - Small icon button
struct ANVIIconButton: View {
    let icon: String
    let size: CGFloat
    let color: Color
    let action: () -> Void

    init(
        _ icon: String,
        size: CGFloat = 44,
        color: Color = AppTheme.Colors.primary,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.size = size
        self.color = color
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticManager.shared.buttonTap()
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: size * 0.45, weight: .semibold))
                .foregroundColor(color)
                .frame(width: size, height: size)
                .background(color.opacity(0.12))
                .clipShape(Circle())
        }
        .buttonStyle(BounceButtonStyle(scale: 0.92))
    }
}
