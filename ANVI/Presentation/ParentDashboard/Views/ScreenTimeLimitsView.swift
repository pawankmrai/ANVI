import SwiftUI

struct ScreenTimeLimitsView: View {
    @Bindable var viewModel: DashboardViewModel
    @State private var selectedMinutes: Int = 30

    var body: some View {
        Form {
            Section {
                Text("Set how many minutes per day your child can use ANVI.")
                    .font(AppTheme.Typography.body(14))
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }

            Section("Daily Limit") {
                Stepper(
                    "\(selectedMinutes) minutes",
                    value: $selectedMinutes,
                    in: AppConstants.ScreenTime.minimumLimitMinutes...AppConstants.ScreenTime.maximumLimitMinutes,
                    step: 5
                )
                .onChange(of: selectedMinutes) { _, newValue in
                    viewModel.updateScreenTimeLimit(newValue)
                }

                Text("Min: \(AppConstants.ScreenTime.minimumLimitMinutes) min | Max: \(AppConstants.ScreenTime.maximumLimitMinutes) min")
                    .font(AppTheme.Typography.label())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
        }
        .navigationTitle("Screen Time")
        .onAppear {
            selectedMinutes = viewModel.parentSettings?.screenTimeLimitMinutes ?? AppConstants.ScreenTime.defaultDailyLimitMinutes
        }
    }
}
