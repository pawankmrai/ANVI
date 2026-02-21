import SwiftUI

struct LoadingView: View {
    let message: String

    init(_ message: String = "Loading...") {
        self.message = message
    }

    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            ProgressView()
                .scaleEffect(1.4)
                .tint(AppTheme.Colors.primary)
            Text(message)
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .padding(AppTheme.Spacing.xl)
        .fillParent()
    }
}

struct ErrorBannerView: View {
    let message: String
    let onDismiss: (() -> Void)?

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: AppIcons.warning)
                .foregroundColor(.white)
            Text(message)
                .font(AppTheme.Typography.body(14))
                .foregroundColor(.white)
                .lineLimit(2)
            Spacer()
            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: AppIcons.close)
                        .foregroundColor(.white)
                }
            }
        }
        .padding(AppTheme.Spacing.sm)
        .background(AppTheme.Colors.error)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.sm))
        .padding(.horizontal, AppTheme.Spacing.md)
    }
}
