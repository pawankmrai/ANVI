import SwiftUI
import Charts

struct SkillMasteryHeatmapView: View {
    let viewModel: DashboardViewModel

    private let weekDays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    private let modules = ["Read", "Write", "Draw"]

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.xl) {
                Text("Skill Mastery Heatmap")
                    .font(AppTheme.Typography.heading())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .padding(.top, AppTheme.Spacing.lg)

                Text("Darker = More activity")
                    .font(AppTheme.Typography.body(13))
                    .foregroundColor(AppTheme.Colors.textSecondary)

                if let progress = viewModel.weeklyProgress {
                    heatmapGrid(progress: progress)
                } else {
                    Text("No data for this week yet.")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .padding(.top, AppTheme.Spacing.xxxl)
                }
            }
            .padding(AppTheme.Spacing.lg)
        }
        .navigationTitle("Heatmap")
    }

    private func heatmapGrid(progress: WeeklyProgress) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            // Day headers
            HStack(spacing: 4) {
                Text("").frame(width: 48)
                ForEach(weekDays, id: \.self) { day in
                    Text(day)
                        .font(AppTheme.Typography.label(10))
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }

            // Module rows
            ForEach(modules, id: \.self) { module in
                HStack(spacing: 4) {
                    Text(module)
                        .font(AppTheme.Typography.label(11, weight: .semibold))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .frame(width: 48, alignment: .leading)

                    ForEach(0..<7, id: \.self) { dayIndex in
                        let intensity = activityIntensity(
                            module: module,
                            dayIndex: dayIndex,
                            progress: progress
                        )
                        RoundedRectangle(cornerRadius: 4)
                            .fill(moduleColor(module).opacity(max(0.1, intensity)))
                            .frame(maxWidth: .infinity)
                            .frame(height: 36)
                    }
                }
            }
        }
        .padding(AppTheme.Spacing.md)
        .cardStyle()
    }

    private func moduleColor(_ module: String) -> Color {
        switch module {
        case "Read": AppTheme.Colors.readModule
        case "Write": AppTheme.Colors.writeModule
        case "Draw": AppTheme.Colors.drawModule
        default: AppTheme.Colors.primary
        }
    }

    private func activityIntensity(module: String, dayIndex: Int, progress: WeeklyProgress) -> Double {
        guard dayIndex < progress.days.count else { return 0 }
        let day = progress.days[dayIndex]
        switch module {
        case "Read": return min(1.0, Double(day.readLessonsCompleted) / 3.0)
        case "Write": return min(1.0, Double(day.writeLessonsCompleted) / 3.0)
        case "Draw": return min(1.0, Double(day.drawLessonsCompleted) / 3.0)
        default: return 0
        }
    }
}
