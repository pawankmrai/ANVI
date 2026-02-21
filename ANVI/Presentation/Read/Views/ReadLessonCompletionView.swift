import SwiftUI

struct ReadLessonCompletionView: View {
    @Environment(AppRouter.self) private var router
    let stars: Int
    let module: String
    @State private var showConfetti = false

    var body: some View {
        ZStack {
            GradientBackground()

            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
            }

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()

                Image(systemName: AppIcons.celebration)
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(AppTheme.Colors.star)
                    .scaleEffect(showConfetti ? 1.1 : 0.5)
                    .animation(AppAnimations.wobbly, value: showConfetti)

                Text("Amazing Work!")
                    .font(AppTheme.Typography.display())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("You completed \(module)!")
                    .font(AppTheme.Typography.subheading())
                    .foregroundColor(AppTheme.Colors.textSecondary)

                StarRatingView(earned: stars, size: 48)

                Text("+\(stars) ⭐ earned!")
                    .font(AppTheme.Typography.heading(24))
                    .foregroundColor(AppTheme.Colors.star)

                Spacer()

                VStack(spacing: AppTheme.Spacing.sm) {
                    ANVIButton("Keep Learning! 🚀") {
                        router.navigateToHome()
                    }

                    ANVIButton("See My Badges", style: .secondary) {
                        router.popToRoot()
                        router.push(.badgeGallery)
                    }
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
            }
        }
    }
}
