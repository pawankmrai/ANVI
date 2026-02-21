import Foundation

final class CreateChildProfileUseCase {
    private let repository: ChildProfileRepositoryProtocol

    init(repository: ChildProfileRepositoryProtocol) {
        self.repository = repository
    }

    func execute(
        name: String,
        avatarIdentifier: String,
        ageGroup: String,
        languageCode: String
    ) async throws -> ChildProfile {
        guard !name.trimmed.isEmpty else {
            throw ValidationError.emptyName
        }
        guard name.trimmed.count >= 2 else {
            throw ValidationError.nameTooShort
        }

        let group = AgeGroup(rawValue: ageGroup) ?? .early
        let profile = ChildProfile(
            name: name.trimmed,
            avatarIdentifier: avatarIdentifier,
            ageGroup: ageGroup,
            languageCode: languageCode,
            difficultyLevel: group.defaultDifficulty
        )

        try await repository.save(profile)
        return profile
    }
}

enum ValidationError: LocalizedError {
    case emptyName
    case nameTooShort
    case invalidAgeGroup
    case invalidPIN

    var errorDescription: String? {
        switch self {
        case .emptyName: "Please enter a name."
        case .nameTooShort: "Name must be at least 2 characters."
        case .invalidAgeGroup: "Please select an age group."
        case .invalidPIN: "PIN must be 4 digits."
        }
    }
}
