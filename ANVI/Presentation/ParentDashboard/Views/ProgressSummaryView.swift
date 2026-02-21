import SwiftUI
import Charts

struct ProgressSummaryView: View {
    let viewModel: DashboardViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.xl) {
                // Summary cards
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppTheme.Spacing.md) {
                    StatCard(title: "Total Stars", value: "\(viewModel.totalStars) ⭐", color: AppTheme.Colors.star)
                    StatCard(title: "This Week", value: "\(viewModel.weeklyStars) ⭐", color: AppTheme.Colors.primary)
                    StatCard(title: "Time Spent", value: "\(viewModel.weeklyMinutes) min", color: AppTheme.Colors.secondary)
                    StatCard(title: "Lessons Done",
                             value: "\(viewModel.weeklyProgress.map { $0.moduleBreakdown.readLessons + $0.moduleBreakdown.writeLessons + $0.moduleBreakdown.drawLessons } ?? 0)",
                             color: AppTheme.Colors.writeModule)
                }

                // Module breakdown
                if let progress = viewModel.weeklyProgress {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        Text("Module Activity")
                            .font(AppTheme.Typography.subheading())
                            .foregroundColor(AppTheme.Colors.textPrimary)

                        Chart {
                            BarMark(x: .value("Module", "Read"), y: .value("Lessons", progress.moduleBreakdown.readLessons))
                                .foregroundStyle(AppTheme.Colors.readModule)
                            BarMark(x: .value("Module", "Write"), y: .value("Lessons", progress.moduleBreakdown.writeLessons))
                                .foregroundStyle(AppTheme.Colors.writeModule)
                            BarMark(x: .value("Module", "Draw"), y: .value("Lessons", progress.moduleBreakdown.drawLessons))
                                .foregroundStyle(AppTheme.Colors.drawModule)
                        }
                        .frame(height: 180)
                        .chartXAxis {
                            AxisMarks(values: .automatic) { _ in
                                AxisValueLabel()
                            }
                        }
                    }
                    .padding(AppTheme.Spacing.lg)
                    .cardStyle()
                }
            }
            .padding(AppTheme.Spacing.lg)
        }
        .navigationTitle("Progress Summary")
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            Text(value)
                .font(AppTheme.Typography.heading(24))
                .foregroundColor(color)
            Text(title)
                .font(AppTheme.Typography.label())
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppTheme.Spacing.md)
        .cardStyle(shadow: AppTheme.Shadow.small)
    }
}
