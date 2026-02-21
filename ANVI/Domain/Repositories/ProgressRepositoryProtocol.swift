import Foundation

protocol ProgressRepositoryProtocol {
    func saveProgress(_ progress: LessonProgress, for profileID: UUID) async throws
    func fetchProgress(for profileID: UUID, module: String?) async throws -> [LessonProgress]
    func fetchWeeklyProgress(for profileID: UUID) async throws -> WeeklyProgress
    func fetchDailyActivity(for profileID: UUID, date: Date) async throws -> DailyActivity?
    func recordTimeSpent(_ minutes: Int, for profileID: UUID, date: Date) async throws
}
