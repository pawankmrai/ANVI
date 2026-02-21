import SwiftUI

/// PIN setup screen (reusing "AgeGroupSelection" route for the PIN setup step)
struct AgeGroupSelectionView: View {
    @Environment(AppRouter.self) private var router
    @Bindable var viewModel: OnboardingViewModel
    @State private var pinFocused = false

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: AppTheme.Spacing.xl) {
                // Header
                VStack(spacing: AppTheme.Spacing.sm) {
                    Image(systemName: AppIcons.lock)
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(AppTheme.Colors.primary)

                    Text("Create a Parent PIN")
                        .font(AppTheme.Typography.heading())
                        .foregroundColor(AppTheme.Colors.textPrimary)

                    Text("This PIN protects the Parent Dashboard")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, AppTheme.Spacing.xxxl)

                // PIN entry
                VStack(spacing: AppTheme.Spacing.lg) {
                    PINEntryView(title: "Enter 4-digit PIN", pin: $viewModel.pin)
                    PINEntryView(title: "Confirm PIN", pin: $viewModel.confirmPin)

                    if let error = viewModel.pinError {
                        Text(error)
                            .font(AppTheme.Typography.body(13))
                            .foregroundColor(AppTheme.Colors.error)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.xl)
                .onChange(of: viewModel.pin) { _, _ in viewModel.validatePIN() }
                .onChange(of: viewModel.confirmPin) { _, _ in viewModel.validatePIN() }

                Spacer()

                if let error = viewModel.errorMessage {
                    ErrorBannerView(message: error, onDismiss: { viewModel.errorMessage = nil })
                }

                ANVIButton(
                    "Complete Setup! 🎉",
                    icon: "checkmark",
                    isLoading: viewModel.isLoading
                ) {
                    Task { await viewModel.submitProfileAndConsent() }
                }
                .disabled(!viewModel.canSubmitPIN)
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { router.pop() } label: {
                    Image(systemName: AppIcons.back).foregroundColor(AppTheme.Colors.textPrimary)
                }
            }
        }
        .onChange(of: viewModel.createdProfile) { _, profile in
            if profile != nil {
                router.navigateToHome()
            }
        }
    }
}

struct PINEntryView: View {
    let title: String
    @Binding var pin: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text(title)
                .font(AppTheme.Typography.body(14, weight: .semibold))
                .foregroundColor(AppTheme.Colors.textSecondary)

            HStack(spacing: AppTheme.Spacing.md) {
                ForEach(0..<4, id: \.self) { i in
                    ZStack {
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.sm)
                            .stroke(i < pin.count ? AppTheme.Colors.primary : AppTheme.Colors.backgroundSecondary, lineWidth: 2)
                            .frame(width: 56, height: 64)
                            .background(
                                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.sm)
                                    .fill(AppTheme.Colors.surface)
                            )

                        if i < pin.count {
                            Circle()
                                .fill(AppTheme.Colors.primary)
                                .frame(width: 14, height: 14)
                        }
                    }
                    .animation(AppAnimations.bouncy, value: pin.count)
                }
            }

            // Hidden text field for input
            TextField("", text: $pin)
                .keyboardType(.numberPad)
                .frame(width: 1, height: 1)
                .opacity(0.01)
                .onChange(of: pin) { _, newValue in
                    if newValue.count > 4 {
                        pin = String(newValue.prefix(4))
                    }
                    pin = newValue.filter(\.isNumber)
                }
        }
    }
}
