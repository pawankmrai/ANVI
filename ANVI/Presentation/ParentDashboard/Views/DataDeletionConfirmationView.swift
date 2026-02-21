import SwiftUI

struct DataDeletionConfirmationView: View {
    @Environment(AppRouter.self) private var router
    @Bindable var viewModel: DashboardViewModel
    @State private var confirmed = false
    @State private var isDeleting = false

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()

                Image(systemName: AppIcons.delete)
                    .font(.system(size: 64, weight: .bold))
                    .foregroundColor(AppTheme.Colors.error)

                Text("Delete All Data?")
                    .font(AppTheme.Typography.heading())
                    .foregroundColor(AppTheme.Colors.textPrimary)

                Text("This will permanently delete all of \(viewModel.childName)'s:\n• Learning progress\n• Earned badges\n• All stored data\n\nThis action cannot be undone.")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppTheme.Spacing.xl)

                // Confirmation toggle
                Button {
                    confirmed.toggle()
                    HapticManager.shared.selection()
                } label: {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: confirmed ? "checkmark.square.fill" : "square")
                            .font(.system(size: 22))
                            .foregroundColor(confirmed ? AppTheme.Colors.error : AppTheme.Colors.textSecondary)
                        Text("I understand this cannot be undone")
                            .font(AppTheme.Typography.body(14, weight: .medium))
                            .foregroundColor(AppTheme.Colors.textPrimary)
                    }
                }

                Spacer()

                VStack(spacing: AppTheme.Spacing.sm) {
                    ANVIButton(
                        "Delete Everything",
                        icon: AppIcons.delete,
                        style: .danger,
                        isLoading: isDeleting
                    ) {
                        isDeleting = true
                        Task {
                            await viewModel.deleteAllData()
                            isDeleting = false
                            router.popToRoot()
                        }
                    }
                    .disabled(!confirmed || isDeleting)

                    ANVIButton("Cancel", style: .ghost) {
                        router.pop()
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xxxl)
            }
        }
        .navigationBarHidden(true)
    }
}
