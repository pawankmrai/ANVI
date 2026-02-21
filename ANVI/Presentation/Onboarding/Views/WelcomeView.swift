import SwiftUI

struct WelcomeView: View {
    @Environment(AppRouter.self) private var router
    @State private var animateIn = false

    var body: some View {
        ZStack {
            AppTheme.Colors.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()

                // Logo / Avatar placeholder
                ZStack {
                    Circle()
                        .fill(AppTheme.Colors.primaryGradient)
                        .frame(width: 140, height: 140)
                        .anviShadow(AppTheme.Shadow.large)

                    Text("🤖")
                        .font(.system(size: 72))
                }
                .scaleEffect(animateIn ? 1 : 0.5)
                .opacity(animateIn ? 1 : 0)

                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("Welcome to ANVI")
                        .font(AppTheme.Typography.display(40))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text("Your AI-powered learning friend!")
                        .font(AppTheme.Typography.subheading())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 20)

                // Feature highlights
                VStack(spacing: AppTheme.Spacing.md) {
                    FeatureRow(icon: AppIcons.read, color: AppTheme.Colors.readModule, text: "Read stories & learn phonics")
                    FeatureRow(icon: AppIcons.write, color: AppTheme.Colors.writeModule, text: "Trace letters & write words")
                    FeatureRow(icon: AppIcons.draw, color: AppTheme.Colors.drawModule, text: "Draw & create amazing art")
                    FeatureRow(icon: AppIcons.shield, color: AppTheme.Colors.secondary, text: "100% private & safe for kids")
                }
                .opacity(animateIn ? 1 : 0)
                .padding(.horizontal, AppTheme.Spacing.xl)

                Spacer()

                ANVIButton("Let's Get Started! 🚀") {
                    router.push(.parentalConsent)
                }
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
        }
        .onAppear {
            withAnimation(AppAnimations.gentle.delay(0.2)) {
                animateIn = true
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.12))
                .clipShape(Circle())

            Text(text)
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.textPrimary)

            Spacer()
        }
    }
}
