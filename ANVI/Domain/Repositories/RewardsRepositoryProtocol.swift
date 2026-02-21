import Foundation

protocol RewardsRepositoryProtocol {
    func fetchEarnedBadges(for profileID: UUID) async throws -> [RewardBadge]
    func saveBadge(_ badge: RewardBadge, for profileID: UUID) async throws
    func markBadgeSeen(_ badgeID: String, for profileID: UUID) async throws
    func fetchNewBadges(for profileID: UUID) async throws -> [RewardBadge]
}
