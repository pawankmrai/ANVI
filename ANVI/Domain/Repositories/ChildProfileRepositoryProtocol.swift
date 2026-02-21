import Foundation

protocol ChildProfileRepositoryProtocol {
    func save(_ profile: ChildProfile) async throws
    func fetch() async throws -> ChildProfile?
    func update(_ profile: ChildProfile) async throws
    func delete(_ profileID: UUID) async throws
    func addStars(_ count: Int, to profileID: UUID) async throws
}
