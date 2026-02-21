import SwiftUI

struct HomeGridView: View {
    let viewModel: HomeViewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        AdaptiveLayoutContainer { layout in
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: layout.gridSpacing), count: layout.columns),
                spacing: layout.gridSpacing
            ) {
                ModuleCardView(
                    title: "Read",
                    subtitle: "Letters & Stories",
                    icon: AppIcons.read,
                    gradient: AppTheme.Colors.readGradient
                ) {
                    router.push(.readModuleHome)
                }

                ModuleCardView(
                    title: "Write",
                    subtitle: "Trace & Write",
                    icon: AppIcons.write,
                    gradient: AppTheme.Colors.writeGradient
                ) {
                    router.push(.writeModuleHome)
                }

                ModuleCardView(
                    title: "Draw",
                    subtitle: "Create Art",
                    icon: AppIcons.draw,
                    gradient: AppTheme.Colors.drawGradient
                ) {
                    router.push(.drawModuleHome)
                }

                ModuleCardView(
                    title: "Badges",
                    subtitle: "My Rewards",
                    icon: AppIcons.badge,
                    gradient: AppTheme.Colors.rewardGradient
                ) {
                    router.push(.badgeGallery)
                }
            }
            .padding(.horizontal, layout.horizontalPadding)
            .padding(.vertical, AppTheme.Spacing.lg)
        }
        .frame(minHeight: 400)
    }
}

struct ModuleCardView: View {
    let title: String
    let subtitle: String
    let icon: String
    let gradient: LinearGradient
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: {
            HapticManager.shared.mediumImpact()
            action()
        }) {
            VStack(spacing: AppTheme.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.2))
                        .frame(width: 64, height: 64)

                    Image(systemName: icon)
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(.white)
                }

                Text(title)
                    .font(AppTheme.Typography.subheading(18))
                    .foregroundColor(.white)

                Text(subtitle)
                    .font(AppTheme.Typography.label(12))
                    .foregroundColor(.white.opacity(0.85))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppTheme.Spacing.xl)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg))
            .anviShadow(AppTheme.Shadow.medium)
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(AppAnimations.bouncy) { isPressed = true }
                }
                .onEnded { _ in
                    withAnimation(AppAnimations.bouncy) { isPressed = false }
                }
        )
    }
}
