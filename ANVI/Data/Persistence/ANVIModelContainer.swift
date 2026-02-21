import SwiftData
import OSLog

@MainActor
final class ANVIModelContainer {
    static let shared = ANVIModelContainer()

    let modelContainer: ModelContainer

    private init() {
        let schema = Schema([
            CDChildProfile.self,
            CDLessonProgress.self,
            CDDailyActivity.self,
            CDReward.self,
            CDParentalConsent.self,
            CDParentSettings.self
        ])

        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            modelContainer = try ModelContainer(for: schema, configurations: config)
            Logger.persistence.info("SwiftData ModelContainer initialized successfully")
        } catch {
            Logger.persistence.fault("Failed to create ModelContainer: \(error)")
            fatalError("Cannot initialize SwiftData: \(error)")
        }
    }

    // Preview/test container using in-memory store
    static func preview() throws -> ModelContainer {
        let schema = Schema([
            CDChildProfile.self,
            CDLessonProgress.self,
            CDDailyActivity.self,
            CDReward.self,
            CDParentalConsent.self,
            CDParentSettings.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: config)
    }
}
