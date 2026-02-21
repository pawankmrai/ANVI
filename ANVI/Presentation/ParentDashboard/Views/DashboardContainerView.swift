import SwiftUI
import Charts

struct DashboardContainerView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.horizontalSizeClass) private var hSizeClass
    @State var viewModel: DashboardViewModel

    var body: some View {
        Group {
            if hSizeClass == .regular {
                NavigationSplitView {
                    dashboardSidebar
                } detail: {
                    ProgressSummaryView(viewModel: viewModel)
                }
            } else {
                List {
                    summarySection
                    modulesSection
                    settingsSection
                    privacySection
                    dangerSection
                }
                .listStyle(.insetGrouped)
                .navigationTitle("\(viewModel.childName)'s Dashboard")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
        .onAppear { viewModel.onAppear() }
        .confirmationDialog(
            "Delete All Data?",
            isPresented: $viewModel.showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Everything", role: .destructive) {
                Task { await viewModel.deleteAllData() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all of \(viewModel.childName)'s progress, badges, and data. This cannot be undone.")
        }
    }

    // MARK: - iPad Sidebar
    private var dashboardSidebar: some View {
        List {
            Section {
                Label("Progress Summary", systemImage: AppIcons.chart)
                Label("Skill Heatmap", systemImage: AppIcons.heatmap)
                Label("Screen Time", systemImage: AppIcons.timer)
            }
            Section("Settings") {
                Label("Language", systemImage: AppIcons.language)
                Label("Difficulty", systemImage: "slider.horizontal.3")
                Label("Privacy", systemImage: AppIcons.privacy)
            }
            Section {
                Button(role: .destructive) {
                    viewModel.showDeleteConfirmation = true
                } label: {
                    Label("Delete All Data", systemImage: AppIcons.delete)
                        .foregroundColor(AppTheme.Colors.error)
                }
            }
        }
        .navigationTitle("Parent Dashboard")
    }

    // MARK: - iPhone sections
    private var summarySection: some View {
        Section("This Week") {
            HStack {
                Label("Stars Earned", systemImage: AppIcons.star)
                Spacer()
                Text("\(viewModel.weeklyStars) ⭐")
                    .font(AppTheme.Typography.body(15, weight: .bold))
                    .foregroundColor(AppTheme.Colors.star)
            }
            HStack {
                Label("Time Spent", systemImage: AppIcons.timer)
                Spacer()
                Text("\(viewModel.weeklyMinutes) min")
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
        }
    }

    private var modulesSection: some View {
        Section("Learning Progress") {
            if let progress = viewModel.weeklyProgress {
                LabeledContent("Read Lessons", value: "\(progress.moduleBreakdown.readLessons)")
                LabeledContent("Write Lessons", value: "\(progress.moduleBreakdown.writeLessons)")
                LabeledContent("Draw Lessons", value: "\(progress.moduleBreakdown.drawLessons)")
            }
            NavigationLink("View Weekly Heatmap") {
                SkillMasteryHeatmapView(viewModel: viewModel)
            }
        }
    }

    private var settingsSection: some View {
        Section("Settings") {
            NavigationLink {
                ScreenTimeLimitsView(viewModel: viewModel)
            } label: {
                Label("Screen Time Limit", systemImage: AppIcons.timer)
            }

            NavigationLink {
                LanguageSelectionView(viewModel: viewModel)
            } label: {
                Label("Language", systemImage: AppIcons.language)
            }
        }
    }

    private var privacySection: some View {
        Section("Privacy & Data") {
            NavigationLink {
                PrivacySettingsView(viewModel: viewModel)
            } label: {
                Label("Privacy Settings", systemImage: AppIcons.privacy)
            }
        }
    }

    private var dangerSection: some View {
        Section {
            Button(role: .destructive) {
                viewModel.showDeleteConfirmation = true
            } label: {
                Label("Delete All Data", systemImage: AppIcons.delete)
                    .foregroundColor(AppTheme.Colors.error)
            }
        }
    }
}
