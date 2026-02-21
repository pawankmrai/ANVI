import SwiftUI

struct RewardsCelebrationView: View {
    @Environment(AppRouter.self) private var router
    let stars: Int
    let message: String
    @State private var showConfetti = false
    @State private var scale: CGFloat = 0.5

    var body: some View {
        ZStack {
            GradientBackground()
            if showConfetti { ConfettiView().ignoresSafeArea() }

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(AppTheme.Colors.rewardGradient)
                        .frame(width: 160, height: 160)
                        .anviShadow(AppTheme.Shadow.large)

                    Image(systemName: AppIcons.trophy)
                        .font(.system(size: 72, weight: .bold))
                        .foregroundColor(.white)
                }
                .scaleEffect(scale)
                .animation(AppAnimations.wobbly.delay(0.1), value: showConfetti)

                Text(message)
                    .font(AppTheme.Typography.display(36))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppTheme.Spacing.xl)

                StarRatingView(earned: stars, size: 52)

                Text("+\(stars) star\(stars == 1 ? "" : "s") earned!")
                    .font(AppTheme.Typography.heading())
                    .foregroundColor(AppTheme.Colors.star)

                Spacer()

                ANVIButton("Keep Going! 🚀") {
                    router.dismissRewardCelebration()
                }
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xxxl)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            HapticManager.shared.lessonComplete()
            withAnimation {
                showConfetti = true
                scale = 1.0
            }
        }
    }
}
