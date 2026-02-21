import SwiftData
import Foundation

@Model
final class CDDailyActivity {
    @Attribute(.unique) var id: UUID
    var date: Date
    var totalMinutes: Int
    var readLessonsCompleted: Int
    var writeLessonsCompleted: Int
    var drawLessonsCompleted: Int
    var starsEarned: Int
    var profile: CDChildProfile?

    init(
        id: UUID = UUID(),
        date: Date,
        totalMinutes: Int = 0,
        readLessonsCompleted: Int = 0,
        writeLessonsCompleted: Int = 0,
        drawLessonsCompleted: Int = 0,
        starsEarned: Int = 0
    ) {
        self.id = id
        self.date = Calendar.current.startOfDay(for: date)
        self.totalMinutes = totalMinutes
        self.readLessonsCompleted = readLessonsCompleted
        self.writeLessonsCompleted = writeLessonsCompleted
        self.drawLessonsCompleted = drawLessonsCompleted
        self.starsEarned = starsEarned
    }
}
