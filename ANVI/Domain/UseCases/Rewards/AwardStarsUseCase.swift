import Foundation

final class AwardStarsUseCase {
    private let profileRepository: ChildProfileRepositoryProtocol
    private let rewardsRepository: RewardsRepositoryProtocol

    init(
        profileRepository: ChildProfileRepositoryProtocol,
        rewardsRepository: RewardsRepositoryProtocol
    ) {
        self.profileRepository = profileRepository
        self.rewardsRepository = rewardsRepository
    }

    func execute(stars: Int, to profileID: UUID) async throws {
        try await profileRepository.addStars(stars, to: profileID)
        try await checkAndUnlockBadges(for: profileID)
    }

    private func checkAndUnlockBadges(for profileID: UUID) async throws {
        let profile = try await profileRepository.fetch()
        guard let profile else { return }
        let earnedBadges = try await rewardsRepository.fetchEarnedBadges(for: profileID)
        let earnedIDs = Set(earnedBadges.map(\.id))

        for badge in RewardBadge.catalog where !earnedIDs.contains(badge.id) {
            if profile.totalStars >= badge.requiredStars {
                var newBadge = badge
                newBadge.isEarned = true
                newBadge.earnedAt = Date()
                try await rewardsRepository.saveBadge(newBadge, for: profileID)
            }
        }
    }
}

final class UnlockBadgeUseCase {
    private let rewardsRepository: RewardsRepositoryProtocol

    init(rewardsRepository: RewardsRepositoryProtocol) {
        self.rewardsRepository = rewardsRepository
    }

    func execute(badgeID: String, for profileID: UUID) async throws -> RewardBadge? {
        let earned = try await rewardsRepository.fetchEarnedBadges(for: profileID)
        return earned.first { $0.id == badgeID }
    }

    func fetchNewBadges(for profileID: UUID) async throws -> [RewardBadge] {
        try await rewardsRepository.fetchNewBadges(for: profileID)
    }
}
