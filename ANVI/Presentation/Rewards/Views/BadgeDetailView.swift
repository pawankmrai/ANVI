import SwiftUI

struct BadgeDetailView: View {
    @Environment(AppRouter.self) private var router
    let badge: RewardBadge

    @State private var animateIn = false
    @State private var showConfetti = false

    var body: some View {
        ZStack {
            GradientBackground()

            if showConfetti && badge.isEarned {
                ConfettiView().ignoresSafeArea().allowsHitTesting(false)
            }

            VStack(spacing: AppTheme.Spacing.xl) {
                // Close button
                HStack {
                    Spacer()
                    Button {
                        router.pop()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.top, AppTheme.Spacing.lg)

                Spacer()

                // Badge icon
                ZStack {
                    Circle()
                        .fill(
                            badge.isEarned
                                ? LinearGradient(
                                    colors: [AppTheme.Colors.star, AppTheme.Colors.star.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(
                                    colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                        )
                        .frame(width: 160, height: 160)
                        .shadow(
                            color: badge.isEarned ? AppTheme.Colors.star.opacity(0.4) : Color.clear,
                            radius: 20
                        )

                    if badge.isEarned {
                        Image(systemName: badge.imageName)
                            .font(.system(size: 72, weight: .bold))
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: AppIcons.lock)
                            .font(.system(size: 60))
                            .foregroundColor(Color.gray.opacity(0.6))
                    }
                }
                .scaleEffect(animateIn ? 1.0 : 0.5)
                .opacity(animateIn ? 1.0 : 0.0)

                // Info
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text(badge.title)
                        .font(AppTheme.Typography.heading())
                        .foregroundColor(AppTheme.Colors.textPrimary)

                    Text(badge.description)
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppTheme.Spacing.xl)

                    if badge.isEarned, let earnedAt = badge.earnedAt {
                        Text("Earned on \(earnedAt, style: .date)")
                            .font(AppTheme.Typography.body(13))
                            .foregroundColor(AppTheme.Colors.star)
                    } else {
                        // Requirements
                        HStack(spacing: AppTheme.Spacing.xs) {
                            Image(systemName: AppIcons.starFilled)
                                .foregroundColor(AppTheme.Colors.star)
                            Text("Earn \(badge.requiredStars) stars to unlock")
                                .font(AppTheme.Typography.body(14, weight: .medium))
                                .foregroundColor(AppTheme.Colors.textSecondary)
                        }
                        .padding(AppTheme.Spacing.sm)
                        .background(AppTheme.Colors.star.opacity(0.1))
                        .clipShape(Capsule())
                    }
                }
                .opacity(animateIn ? 1.0 : 0.0)

                Spacer()

                ANVIButton("Back to Badges", style: .primary) {
                    router.pop()
                }
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xxxl)
                .opacity(animateIn ? 1.0 : 0.0)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(AppAnimations.bouncy.delay(0.1)) {
                animateIn = true
            }
            if badge.isEarned {
                withAnimation(.easeIn(duration: 0.3).delay(0.5)) {
                    showConfetti = true
                }
                HapticManager.shared.lessonComplete()
            }
        }
    }
}
