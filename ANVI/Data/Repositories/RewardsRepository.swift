import SwiftData
import Foundation

final class RewardsRepository: RewardsRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchEarnedBadges(for profileID: UUID) async throws -> [RewardBadge] {
        let descriptor = FetchDescriptor<CDReward>(
            predicate: #Predicate { $0.profile?.id == profileID },
            sortBy: [SortDescriptor(\.earnedAt, order: .reverse)]
        )
        let results = try modelContext.fetch(descriptor)
        return results.compactMap { cd in
            guard var badge = RewardBadge.catalog.first(where: { $0.id == cd.badgeIdentifier }) else {
                return nil
            }
            badge.isEarned = true
            badge.earnedAt = cd.earnedAt
            return badge
        }
    }

    func saveBadge(_ badge: RewardBadge, for profileID: UUID) async throws {
        let profileDescriptor = FetchDescriptor<CDChildProfile>(
            predicate: #Predicate { $0.id == profileID }
        )
        guard let profile = try modelContext.fetch(profileDescriptor).first else { return }

        let cd = CDReward(
            badgeIdentifier: badge.id,
            badgeTitle: badge.title,
            earnedAt: badge.earnedAt ?? Date(),
            isNew: true
        )
        cd.profile = profile
        modelContext.insert(cd)
        try modelContext.save()
    }

    func markBadgeSeen(_ badgeID: String, for profileID: UUID) async throws {
        let descriptor = FetchDescriptor<CDReward>(
            predicate: #Predicate { $0.badgeIdentifier == badgeID && $0.profile?.id == profileID }
        )
        if let cd = try modelContext.fetch(descriptor).first {
            cd.isNew = false
            try modelContext.save()
        }
    }

    func fetchNewBadges(for profileID: UUID) async throws -> [RewardBadge] {
        let descriptor = FetchDescriptor<CDReward>(
            predicate: #Predicate { $0.isNew == true && $0.profile?.id == profileID }
        )
        let results = try modelContext.fetch(descriptor)
        return results.compactMap { cd in
            guard var badge = RewardBadge.catalog.first(where: { $0.id == cd.badgeIdentifier }) else {
                return nil
            }
            badge.isEarned = true
            badge.earnedAt = cd.earnedAt
            return badge
        }
    }
}
