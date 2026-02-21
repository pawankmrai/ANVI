import SwiftUI

struct AvatarHeaderView: View {
    let viewModel: HomeViewModel
    let avatarViewModel: AvatarViewModel

    var body: some View {
        AdaptiveLayoutContainer { layout in
            VStack(spacing: AppTheme.Spacing.md) {
                HStack {
                    // Star counter
                    HStack(spacing: 6) {
                        Image(systemName: AppIcons.star)
                            .foregroundColor(AppTheme.Colors.star)
                            .font(.system(size: 18, weight: .bold))
                        Text("\(viewModel.totalStars)")
                            .font(AppTheme.Typography.body(18, weight: .bold))
                            .foregroundColor(AppTheme.Colors.textPrimary)
                    }
                    .padding(.horizontal, AppTheme.Spacing.sm)
                    .padding(.vertical, AppTheme.Spacing.xxs)
                    .background(AppTheme.Colors.accent.opacity(0.2))
                    .clipShape(Capsule())

                    Spacer()

                    // Parent button
                    ParentGateButton()
                }
                .padding(.horizontal, layout.horizontalPadding)

                // Avatar
                AvatarSceneView(
                    viewModel: avatarViewModel,
                    size: layout.isIPad ? 160 : 120
                )

                // Greeting text
                Text("\(viewModel.greeting), \(viewModel.childFirstName)! 👋")
                    .font(AppTheme.Typography.heading(layout.isIPad ? 28 : 22))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                // Screen time bar
                if viewModel.screenTimeProgress > 0 {
                    VStack(spacing: 4) {
                        ProgressBarView(
                            value: viewModel.screenTimeProgress,
                            color: viewModel.isScreenTimeLimitReached
                                ? AppTheme.Colors.error
                                : AppTheme.Colors.secondary,
                            height: 6
                        )
                        .frame(maxWidth: 200)

                        Text("\(viewModel.remainingMinutes) min left today")
                            .font(AppTheme.Typography.label())
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                }
            }
            .padding(.top, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.md)
        }
        .frame(height: 280)
    }
}

struct ParentGateButton: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        Button {
            router.presentParentGate()
        } label: {
            Image(systemName: AppIcons.parent)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(AppTheme.Colors.textSecondary)
                .frame(width: 44, height: 44)
                .background(AppTheme.Colors.backgroundSecondary)
                .clipShape(Circle())
        }
    }
}
