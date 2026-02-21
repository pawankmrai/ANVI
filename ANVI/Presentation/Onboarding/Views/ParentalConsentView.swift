import SwiftUI

struct ParentalConsentView: View {
    @Environment(AppRouter.self) private var router
    @Bindable var viewModel: OnboardingViewModel
    @State private var scrollOffset: CGFloat = 0

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: AppTheme.Spacing.sm) {
                    Image(systemName: AppIcons.shield)
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(AppTheme.Colors.secondary)

                    Text("Parent Setup")
                        .font(AppTheme.Typography.heading())
                        .foregroundColor(AppTheme.Colors.textPrimary)

                    Text("Please read and agree before your child uses ANVI")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppTheme.Spacing.xl)
                }
                .padding(.top, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.lg)

                // Consent text (scrollable)
                ScrollView {
                    ConsentTextView()
                        .padding(AppTheme.Spacing.lg)
                }
                .frame(maxHeight: 280)
                .background(AppTheme.Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
                .anviShadow(AppTheme.Shadow.small)
                .padding(.horizontal, AppTheme.Spacing.lg)

                // Privacy toggles
                VStack(spacing: AppTheme.Spacing.sm) {
                    PrivacyToggleRow(
                        title: "Voice Recording",
                        subtitle: "Allow ANVI to listen to your child's speech (always on-device, never stored)",
                        isOn: $viewModel.voiceDataOptIn,
                        icon: AppIcons.microphone,
                        color: AppTheme.Colors.readModule
                    )

                    PrivacyToggleRow(
                        title: "Cloud AI Features",
                        subtitle: "Enable optional cloud-powered AI (encrypted, opt-in only)",
                        isOn: $viewModel.cloudAIOptIn,
                        icon: AppIcons.cloud,
                        color: AppTheme.Colors.secondary
                    )
                }
                .padding(AppTheme.Spacing.lg)

                // Agree checkbox
                Button {
                    HapticManager.shared.selection()
                    viewModel.consentAgreed.toggle()
                } label: {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: viewModel.consentAgreed ? "checkmark.square.fill" : "square")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(viewModel.consentAgreed ? AppTheme.Colors.primary : AppTheme.Colors.textSecondary)

                        Text("I agree to ANVI's Privacy Policy and Terms of Use")
                            .font(AppTheme.Typography.body(14, weight: .medium))
                            .foregroundColor(AppTheme.Colors.textPrimary)
                            .multilineTextAlignment(.leading)

                        Spacer()
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                }

                Spacer()

                ANVIButton(
                    "Continue",
                    icon: "arrow.right",
                    isLoading: viewModel.isLoading
                ) {
                    router.push(.childProfileSetup)
                }
                .disabled(!viewModel.canSubmitConsent)
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { router.pop() } label: {
                    Image(systemName: AppIcons.back)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                }
            }
        }
    }
}

struct ConsentTextView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Text("Privacy & Data Policy")
                .font(AppTheme.Typography.subheading())
                .foregroundColor(AppTheme.Colors.textPrimary)

            Group {
                Text("**What we collect:** Only the data your child needs to learn — lesson progress, tracing accuracy, and drawing results. All stored locally on this device.")
                Text("**What we DON'T do:** We never sell data, show ads, or share personal information with third parties.")
                Text("**Voice data:** Speech recognition runs on-device only. Audio is processed in real-time and immediately discarded unless you opt in above.")
                Text("**Your control:** You can delete all data at any time from the Parent Dashboard.")
                Text("**Compliance:** ANVI is built to meet India's DPDP Act and international COPPA standards for children's privacy.")
                Text("**Age requirement:** This app is for children ages 3–11 and requires a parent or guardian to complete setup.")
            }
            .font(AppTheme.Typography.body(14))
            .foregroundColor(AppTheme.Colors.textPrimary)

            Text("By tapping 'I Agree', you confirm you are the parent or legal guardian of the child who will use this app.")
                .font(AppTheme.Typography.body(13, weight: .semibold))
                .foregroundColor(AppTheme.Colors.primary)
        }
    }
}

struct PrivacyToggleRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppTheme.Typography.body(14, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Text(subtitle)
                    .font(AppTheme.Typography.label(11))
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .lineLimit(2)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .tint(color)
                .labelsHidden()
        }
        .padding(AppTheme.Spacing.sm)
        .background(AppTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.sm))
        .anviShadow(AppTheme.Shadow.small)
    }
}
