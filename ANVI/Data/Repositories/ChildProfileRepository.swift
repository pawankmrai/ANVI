import SwiftData
import Foundation

final class ChildProfileRepository: ChildProfileRepositoryProtocol {
    private let modelContext: ModelContext
    private let encryptionService: EncryptionServiceProtocol

    init(modelContext: ModelContext, encryptionService: EncryptionServiceProtocol) {
        self.modelContext = modelContext
        self.encryptionService = encryptionService
    }

    func save(_ profile: ChildProfile) async throws {
        let encryptedName = try encryptionService.encryptString(profile.name)
        let cd = CDChildProfile(
            id: profile.id,
            encryptedName: encryptedName,
            avatarIdentifier: profile.avatarIdentifier,
            ageGroup: profile.ageGroup,
            languageCode: profile.languageCode,
            totalStars: profile.totalStars,
            screenTimeLimitMinutes: profile.screenTimeLimitMinutes,
            difficultyLevel: profile.difficultyLevel,
            createdAt: profile.createdAt
        )
        modelContext.insert(cd)
        try modelContext.save()
    }

    func fetch() async throws -> ChildProfile? {
        let descriptor = FetchDescriptor<CDChildProfile>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        let results = try modelContext.fetch(descriptor)
        return try results.first.map { try toDomain($0) }
    }

    func update(_ profile: ChildProfile) async throws {
        let descriptor = FetchDescriptor<CDChildProfile>(
            predicate: #Predicate { $0.id == profile.id }
        )
        guard let cd = try modelContext.fetch(descriptor).first else { return }
        cd.encryptedName = try encryptionService.encryptString(profile.name)
        cd.avatarIdentifier = profile.avatarIdentifier
        cd.ageGroup = profile.ageGroup
        cd.languageCode = profile.languageCode
        cd.screenTimeLimitMinutes = profile.screenTimeLimitMinutes
        cd.difficultyLevel = profile.difficultyLevel
        try modelContext.save()
    }

    func delete(_ profileID: UUID) async throws {
        let descriptor = FetchDescriptor<CDChildProfile>(
            predicate: #Predicate { $0.id == profileID }
        )
        guard let cd = try modelContext.fetch(descriptor).first else { return }
        modelContext.delete(cd)
        try modelContext.save()
    }

    func addStars(_ count: Int, to profileID: UUID) async throws {
        let descriptor = FetchDescriptor<CDChildProfile>(
            predicate: #Predicate { $0.id == profileID }
        )
        guard let cd = try modelContext.fetch(descriptor).first else { return }
        cd.totalStars += count
        try modelContext.save()
    }

    private func toDomain(_ cd: CDChildProfile) throws -> ChildProfile {
        let name = try encryptionService.decryptString(cd.encryptedName)
        return ChildProfile(
            id: cd.id,
            name: name,
            avatarIdentifier: cd.avatarIdentifier,
            ageGroup: cd.ageGroup,
            languageCode: cd.languageCode,
            totalStars: cd.totalStars,
            screenTimeLimitMinutes: cd.screenTimeLimitMinutes,
            difficultyLevel: cd.difficultyLevel,
            createdAt: cd.createdAt
        )
    }
}
