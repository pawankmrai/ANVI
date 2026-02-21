import SwiftUI

struct ParentGateView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: ParentGateViewModel

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: AppTheme.Spacing.xl) {
                // Header
                VStack(spacing: AppTheme.Spacing.sm) {
                    Image(systemName: AppIcons.parent)
                        .font(.system(size: 56, weight: .bold))
                        .foregroundColor(AppTheme.Colors.primary)
                        .padding(.top, AppTheme.Spacing.xxxl)

                    Text("Parent Corner")
                        .font(AppTheme.Typography.heading())
                        .foregroundColor(AppTheme.Colors.textPrimary)

                    Text("Enter your PIN to continue")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }

                // Biometric button if available
                if viewModel.attemptsRemaining == 3 {
                    Button {
                        Task { await viewModel.authenticateWithBiometrics() }
                    } label: {
                        HStack(spacing: AppTheme.Spacing.xs) {
                            Image(systemName: AppIcons.fingerprint)
                            Text("Use Face/Touch ID")
                                .font(AppTheme.Typography.body(15, weight: .semibold))
                        }
                        .foregroundColor(AppTheme.Colors.primary)
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .padding(.vertical, AppTheme.Spacing.sm)
                        .background(AppTheme.Colors.primary.opacity(0.1))
                        .clipShape(Capsule())
                    }
                }

                // PIN dots
                HStack(spacing: AppTheme.Spacing.lg) {
                    ForEach(0..<4, id: \.self) { i in
                        Circle()
                            .fill(i < viewModel.enteredPIN.count
                                  ? AppTheme.Colors.primary
                                  : AppTheme.Colors.backgroundSecondary)
                            .frame(width: 18, height: 18)
                            .animation(AppAnimations.bouncy, value: viewModel.enteredPIN.count)
                    }
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(AppTheme.Typography.body(13))
                        .foregroundColor(AppTheme.Colors.error)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppTheme.Spacing.xl)
                }

                // Number pad
                NumericPadView { digit in
                    viewModel.addDigit(digit)
                } onDelete: {
                    viewModel.deleteDigit()
                }

                Spacer()

                Button { router.dismissParentGate() } label: {
                    Text("Back to Learning")
                        .font(AppTheme.Typography.body(14))
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        .onChange(of: viewModel.isAuthenticated) { _, authenticated in
            if authenticated {
                router.dismissParentGate()
                router.push(.parentDashboard)
            }
        }
        .task {
            await viewModel.authenticateWithBiometrics()
        }
    }
}

struct NumericPadView: View {
    let onDigit: (String) -> Void
    let onDelete: () -> Void

    private let layout: [[String]] = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["", "0", "⌫"]
    ]

    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            ForEach(layout, id: \.self) { row in
                HStack(spacing: AppTheme.Spacing.md) {
                    ForEach(row, id: \.self) { key in
                        if key.isEmpty {
                            Color.clear.frame(width: 72, height: 72)
                        } else if key == "⌫" {
                            Button { onDelete() } label: {
                                Image(systemName: "delete.left")
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundColor(AppTheme.Colors.textPrimary)
                                    .frame(width: 72, height: 72)
                                    .background(AppTheme.Colors.backgroundSecondary)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(BounceButtonStyle(scale: 0.9))
                        } else {
                            Button { onDigit(key) } label: {
                                Text(key)
                                    .font(AppTheme.Typography.heading(24))
                                    .foregroundColor(AppTheme.Colors.textPrimary)
                                    .frame(width: 72, height: 72)
                                    .background(AppTheme.Colors.surface)
                                    .clipShape(Circle())
                                    .anviShadow(AppTheme.Shadow.small)
                            }
                            .buttonStyle(BounceButtonStyle(scale: 0.92))
                        }
                    }
                }
            }
        }
    }
}
