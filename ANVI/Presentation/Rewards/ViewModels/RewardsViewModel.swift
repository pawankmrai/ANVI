import Foundation
import Observation

@Observable
@MainActor
final class RewardsViewModel {
    var earnedBadges: [RewardBadge] = []
    var totalStars: Int = 0
    var isLoading = false

    private let rewardsRepository: RewardsRepositoryProtocol
    private let profileRepository: ChildProfileRepositoryProtocol
    private let profileID: UUID

    init(
        rewardsRepository: RewardsRepositoryProtocol,
        profileRepository: ChildProfileRepositoryProtocol,
        profileID: UUID
    ) {
        self.rewardsRepository = rewardsRepository
        self.profileRepository = profileRepository
        self.profileID = profileID
    }

    func onAppear() {
        Task { await loadRewards() }
    }

    private func loadRewards() async {
        isLoading = true
        async let badges = rewardsRepository.fetchEarnedBadges(for: profileID)
        async let profile = profileRepository.fetch()
        earnedBadges = (try? await badges) ?? []
        totalStars = (try? await profile)?.totalStars ?? 0
        isLoading = false
    }

    var catalogWithStatus: [RewardBadge] {
        let earnedIDs = Set(earnedBadges.map(\.id))
        return RewardBadge.catalog.map { badge in
            var b = badge
            b.isEarned = earnedIDs.contains(badge.id)
            return b
        }
    }

    var starsToNextBadge: Int {
        let nextBadge = catalogWithStatus.filter { !$0.isEarned }
            .sorted { $0.requiredStars < $1.requiredStars }
            .first
        guard let badge = nextBadge else { return 0 }
        return max(0, badge.requiredStars - totalStars)
    }
}
