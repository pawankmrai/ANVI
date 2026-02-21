import SwiftUI

struct WriteLessonCompletionView: View {
    @Environment(AppRouter.self) private var router
    let stars: Int
    let accuracy: Double
    @State private var showConfetti = false

    var body: some View {
        ZStack {
            GradientBackground()

            if showConfetti { ConfettiView().ignoresSafeArea() }

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()

                Image(systemName: AppIcons.write)
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(AppTheme.Colors.writeModule)
                    .scaleEffect(showConfetti ? 1.1 : 0.5)
                    .animation(AppAnimations.wobbly, value: showConfetti)

                Text("Well Done!")
                    .font(AppTheme.Typography.display())
                    .foregroundColor(AppTheme.Colors.textPrimary)

                Text("Accuracy: \(Int(accuracy))%")
                    .font(AppTheme.Typography.subheading())
                    .foregroundColor(AppTheme.Colors.textSecondary)

                StarRatingView(earned: stars, size: 48)

                Spacer()

                VStack(spacing: AppTheme.Spacing.sm) {
                    ANVIButton("Keep Practicing! 🚀") { router.navigateToHome() }
                    ANVIButton("Home", style: .secondary) { router.navigateToHome() }
                }
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xxxl)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            HapticManager.shared.lessonComplete()
            withAnimation { showConfetti = true }
        }
    }
}
