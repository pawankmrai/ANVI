import SwiftUI

struct BadgeGalleryView: View {
    @State var viewModel: RewardsViewModel

    var body: some View {
        ZStack {
            GradientBackground()

            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Stars header
                    VStack(spacing: AppTheme.Spacing.sm) {
                        HStack(spacing: AppTheme.Spacing.xs) {
                            Image(systemName: AppIcons.star)
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(AppTheme.Colors.star)
                            Text("\(viewModel.totalStars)")
                                .font(AppTheme.Typography.display(48))
                                .foregroundColor(AppTheme.Colors.textPrimary)
                        }
                        Text("Total Stars")
                            .font(AppTheme.Typography.subheading())
                            .foregroundColor(AppTheme.Colors.textSecondary)

                        if viewModel.starsToNextBadge > 0 {
                            Text("\(viewModel.starsToNextBadge) more ⭐ to next badge!")
                                .font(AppTheme.Typography.body(13))
                                .foregroundColor(AppTheme.Colors.primary)
                        }
                    }
                    .padding(.top, AppTheme.Spacing.xl)

                    // Badge grid
                    AdaptiveLayoutContainer { layout in
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: layout.gridSpacing), count: min(layout.columns + 1, 5)),
                            spacing: layout.gridSpacing
                        ) {
                            ForEach(viewModel.catalogWithStatus) { badge in
                                BadgeCellView(badge: badge)
                            }
                        }
                        .padding(.horizontal, layout.horizontalPadding)
                    }
                    .frame(minHeight: 400)
                }
                .padding(.bottom, AppTheme.Spacing.xxxl)
            }
        }
        .navigationTitle("My Badges")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.onAppear() }
    }
}

struct BadgeCellView: View {
    let badge: RewardBadge

    var body: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            ZStack {
                Circle()
                    .fill(badge.isEarned
                          ? AppTheme.Colors.rewardGradient
                          : LinearGradient(colors: [Color.gray.opacity(0.15), Color.gray.opacity(0.1)],
                                           startPoint: .top, endPoint: .bottom))
                    .frame(width: 72, height: 72)
                    .anviShadow(badge.isEarned ? AppTheme.Shadow.medium : AppTheme.Shadow.small)

                Image(systemName: badge.isEarned ? AppIcons.badge : AppIcons.lock)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(badge.isEarned ? AppTheme.Colors.star : .gray.opacity(0.5))
            }

            Text(badge.title)
                .font(AppTheme.Typography.label(11, weight: badge.isEarned ? .semibold : .regular))
                .foregroundColor(badge.isEarned ? AppTheme.Colors.textPrimary : AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            if !badge.isEarned {
                Text("\(badge.requiredStars) ⭐")
                    .font(AppTheme.Typography.label(10))
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
        }
        .opacity(badge.isEarned ? 1.0 : 0.6)
        .animation(AppAnimations.standard, value: badge.isEarned)
    }
}
