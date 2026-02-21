import SwiftUI

struct DrawModuleHomeView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: DrawModuleViewModel

    var body: some View {
        ZStack {
            GradientBackground()

            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Header
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: AppIcons.draw)
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(AppTheme.Colors.drawModule)

                        Text("Drawing")
                            .font(AppTheme.Typography.heading())
                            .foregroundColor(AppTheme.Colors.textPrimary)

                        Text("Create amazing art and drawings!")
                            .font(AppTheme.Typography.body())
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                    .padding(.top, AppTheme.Spacing.xl)

                    // Free draw card
                    DrawModeCard(
                        title: "Free Drawing",
                        subtitle: "Draw anything you like!",
                        icon: AppIcons.brush,
                        gradient: AppTheme.Colors.drawGradient,
                        action: { router.push(.freeDrawing) }
                    )

                    // Guided tasks
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        SectionHeaderView(
                            title: "Drawing Challenges",
                            subtitle: "Follow the instructions",
                            icon: AppIcons.magic,
                            color: AppTheme.Colors.drawModule
                        )

                        ForEach(viewModel.drawingTasks) { task in
                            Button {
                                router.push(.guidedDrawingTask(taskID: task.id))
                            } label: {
                                DrawingTaskRowView(task: task)
                            }
                            .buttonStyle(BounceButtonStyle(scale: 0.97))
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                }
                .padding(.bottom, AppTheme.Spacing.xxxl)
            }
        }
        .navigationTitle("Draw")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.onAppear() }
    }
}

struct DrawModeCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let gradient: LinearGradient
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.lg) {
                Image(systemName: icon)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(.white.opacity(0.2))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppTheme.Typography.subheading())
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(AppTheme.Typography.body(14))
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .foregroundColor(.white)
            }
            .padding(AppTheme.Spacing.lg)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg))
            .anviShadow(AppTheme.Shadow.medium)
        }
        .buttonStyle(BounceButtonStyle(scale: 0.97))
        .padding(.horizontal, AppTheme.Spacing.lg)
    }
}

struct DrawingTaskRowView: View {
    let task: DrawingTask

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: AppIcons.magic)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 52, height: 52)
                .background(AppTheme.Colors.drawModule)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.sm))

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(AppTheme.Typography.body(15, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Text(task.prompt)
                    .font(AppTheme.Typography.label())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(AppTheme.Colors.textSecondary)
        }
        .padding(AppTheme.Spacing.md)
        .cardStyle()
    }
}
