import SwiftData
import Foundation

final class ProgressRepository: ProgressRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func saveProgress(_ progress: LessonProgress, for profileID: UUID) async throws {
        let profileDescriptor = FetchDescriptor<CDChildProfile>(
            predicate: #Predicate { $0.id == profileID }
        )
        guard let profile = try modelContext.fetch(profileDescriptor).first else { return }

        let cd = CDLessonProgress(
            id: progress.id,
            moduleType: progress.moduleType,
            lessonIdentifier: progress.lessonIdentifier,
            completedAt: progress.completedAt,
            accuracyScore: progress.accuracyScore,
            starsEarned: progress.starsEarned,
            attemptCount: progress.attemptCount
        )
        cd.profile = profile
        modelContext.insert(cd)

        // Update daily activity
        try updateDailyActivity(for: profile, module: progress.moduleType, stars: progress.starsEarned)
        try modelContext.save()
    }

    func fetchProgress(for profileID: UUID, module: String?) async throws -> [LessonProgress] {
        let descriptor = FetchDescriptor<CDLessonProgress>(
            predicate: #Predicate { $0.profile?.id == profileID }
        )
        let results = try modelContext.fetch(descriptor)
        let filtered = module != nil ? results.filter { $0.moduleType == module } : results
        return filtered.map { toDomain($0) }
    }

    func fetchWeeklyProgress(for profileID: UUID) async throws -> WeeklyProgress {
        let calendar = Calendar.current
        let weekStart = calendar.date(
            from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())
        ) ?? Date()

        let descriptor = FetchDescriptor<CDDailyActivity>(
            predicate: #Predicate { $0.profile?.id == profileID },
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        let allActivity = try modelContext.fetch(descriptor)
        let weekActivity = allActivity.filter { $0.date >= weekStart }

        let days = weekActivity.map { cd in
            DailyActivity(
                id: cd.id,
                date: cd.date,
                totalMinutes: cd.totalMinutes,
                readLessonsCompleted: cd.readLessonsCompleted,
                writeLessonsCompleted: cd.writeLessonsCompleted,
                drawLessonsCompleted: cd.drawLessonsCompleted,
                starsEarned: cd.starsEarned
            )
        }

        let totalStars = days.reduce(0) { $0 + $1.starsEarned }
        let totalMinutes = days.reduce(0) { $0 + $1.totalMinutes }

        let readTotal = days.reduce(0) { $0 + $1.readLessonsCompleted }
        let writeTotal = days.reduce(0) { $0 + $1.writeLessonsCompleted }
        let drawTotal = days.reduce(0) { $0 + $1.drawLessonsCompleted }

        let breakdown = ModuleBreakdown(
            readLessons: readTotal,
            writeLessons: writeTotal,
            drawLessons: drawTotal,
            readAccuracy: 0, writeAccuracy: 0, drawAccuracy: 0   // TODO: compute from progress
        )

        return WeeklyProgress(
            week: weekStart,
            days: days,
            totalStars: totalStars,
            totalMinutes: totalMinutes,
            moduleBreakdown: breakdown,
            strongestModule: [("read", readTotal), ("write", writeTotal), ("draw", drawTotal)]
                .max { $0.1 < $1.1 }?.0,
            improvementAreas: []
        )
    }

    func fetchDailyActivity(for profileID: UUID, date: Date) async throws -> DailyActivity? {
        let dayStart = Calendar.current.startOfDay(for: date)
        let descriptor = FetchDescriptor<CDDailyActivity>(
            predicate: #Predicate { $0.profile?.id == profileID && $0.date == dayStart }
        )
        return try modelContext.fetch(descriptor).first.map {
            DailyActivity(
                id: $0.id, date: $0.date, totalMinutes: $0.totalMinutes,
                readLessonsCompleted: $0.readLessonsCompleted,
                writeLessonsCompleted: $0.writeLessonsCompleted,
                drawLessonsCompleted: $0.drawLessonsCompleted,
                starsEarned: $0.starsEarned
            )
        }
    }

    func recordTimeSpent(_ minutes: Int, for profileID: UUID, date: Date) async throws {
        let profileDescriptor = FetchDescriptor<CDChildProfile>(
            predicate: #Predicate { $0.id == profileID }
        )
        guard let profile = try modelContext.fetch(profileDescriptor).first else { return }
        let dayStart = Calendar.current.startOfDay(for: date)
        let activityDescriptor = FetchDescriptor<CDDailyActivity>(
            predicate: #Predicate { $0.date == dayStart && $0.profile?.id == profileID }
        )
        if let existing = try modelContext.fetch(activityDescriptor).first {
            existing.totalMinutes += minutes
        } else {
            let cd = CDDailyActivity(date: dayStart, totalMinutes: minutes)
            cd.profile = profile
            modelContext.insert(cd)
        }
        try modelContext.save()
    }

    private func updateDailyActivity(for profile: CDChildProfile, module: String, stars: Int) throws {
        let dayStart = Calendar.current.startOfDay(for: Date())
        let activityDescriptor = FetchDescriptor<CDDailyActivity>(
            predicate: #Predicate { $0.date == dayStart && $0.profile?.id == profile.id }
        )
        if let existing = try modelContext.fetch(activityDescriptor).first {
            switch module {
            case "read": existing.readLessonsCompleted += 1
            case "write": existing.writeLessonsCompleted += 1
            case "draw": existing.drawLessonsCompleted += 1
            default: break
            }
            existing.starsEarned += stars
        } else {
            let cd = CDDailyActivity(date: dayStart)
            cd.profile = profile
            switch module {
            case "read": cd.readLessonsCompleted = 1
            case "write": cd.writeLessonsCompleted = 1
            case "draw": cd.drawLessonsCompleted = 1
            default: break
            }
            cd.starsEarned = stars
            modelContext.insert(cd)
        }
    }

    private func toDomain(_ cd: CDLessonProgress) -> LessonProgress {
        LessonProgress(
            id: cd.id,
            moduleType: cd.moduleType,
            lessonIdentifier: cd.lessonIdentifier,
            completedAt: cd.completedAt,
            accuracyScore: cd.accuracyScore,
            starsEarned: cd.starsEarned,
            attemptCount: cd.attemptCount
        )
    }
}
