import SwiftUI

struct PrivacySettingsView: View {
    @Bindable var viewModel: DashboardViewModel

    var body: some View {
        Form {
            Section("Data & Privacy") {
                if let consent = viewModel.consent {
                    Toggle(isOn: Binding(
                        get: { consent.voiceDataOptIn },
                        set: { newVal in viewModel.updatePrivacySettings(voiceOptIn: newVal, cloudAIOptIn: consent.cloudAIOptIn) }
                    )) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label("Voice Data", systemImage: AppIcons.microphone)
                            Text("Allow saving voice recordings for improvement")
                                .font(AppTheme.Typography.label())
                                .foregroundColor(AppTheme.Colors.textSecondary)
                        }
                    }
                    .tint(AppTheme.Colors.readModule)

                    Toggle(isOn: Binding(
                        get: { consent.cloudAIOptIn },
                        set: { newVal in viewModel.updatePrivacySettings(voiceOptIn: consent.voiceDataOptIn, cloudAIOptIn: newVal) }
                    )) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label("Cloud AI", systemImage: AppIcons.cloud)
                            Text("Enable optional cloud-powered AI features")
                                .font(AppTheme.Typography.label())
                                .foregroundColor(AppTheme.Colors.textSecondary)
                        }
                    }
                    .tint(AppTheme.Colors.secondary)
                }
            }

            Section("What we promise") {
                PrivacyPointRow(icon: AppIcons.shield, text: "No ads, ever")
                PrivacyPointRow(icon: AppIcons.privacy, text: "No third-party data sharing")
                PrivacyPointRow(icon: "house.fill", text: "Data stays on your device by default")
                PrivacyPointRow(icon: "checkmark.seal.fill", text: "COPPA & DPDP Act compliant")
            }

            Section("Delete Data") {
                Button(role: .destructive) {
                    viewModel.showDeleteConfirmation = true
                } label: {
                    Label("Delete All Child Data", systemImage: AppIcons.delete)
                        .foregroundColor(AppTheme.Colors.error)
                }
            }
        }
        .navigationTitle("Privacy Settings")
    }
}

struct PrivacyPointRow: View {
    let icon: String
    let text: String

    var body: some View {
        Label(text, systemImage: icon)
            .font(AppTheme.Typography.body(14))
            .foregroundColor(AppTheme.Colors.textPrimary)
    }
}
