import SwiftData
import Foundation

@Model
final class CDReward {
    @Attribute(.unique) var id: UUID
    var badgeIdentifier: String
    var badgeTitle: String
    var earnedAt: Date
    var isNew: Bool
    var profile: CDChildProfile?

    init(
        id: UUID = UUID(),
        badgeIdentifier: String,
        badgeTitle: String,
        earnedAt: Date = Date(),
        isNew: Bool = true
    ) {
        self.id = id
        self.badgeIdentifier = badgeIdentifier
        self.badgeTitle = badgeTitle
        self.earnedAt = earnedAt
        self.isNew = isNew
    }
}
