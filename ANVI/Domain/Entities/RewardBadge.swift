import Foundation

struct RewardBadge: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let imageName: String       // asset name
    let requiredStars: Int      // stars needed to unlock
    let module: String?         // nil = global, "read"/"write"/"draw" = module specific
    var isEarned: Bool = false
    var earnedAt: Date?
}

// Badge catalog (hardcoded for MVP — future: server-driven)
extension RewardBadge {
    static let catalog: [RewardBadge] = [
        RewardBadge(id: "badge_first_star", title: "First Star!", description: "You earned your very first star!", imageName: "badge_first_star", requiredStars: 1, module: nil),
        RewardBadge(id: "badge_reader_1", title: "Bookworm Beginner", description: "Completed 5 reading lessons!", imageName: "badge_reader_1", requiredStars: 5, module: "read"),
        RewardBadge(id: "badge_writer_1", title: "Pencil Champ", description: "Traced 5 letters perfectly!", imageName: "badge_writer_1", requiredStars: 5, module: "write"),
        RewardBadge(id: "badge_artist_1", title: "Little Artist", description: "Completed 5 drawing tasks!", imageName: "badge_artist_1", requiredStars: 5, module: "draw"),
        RewardBadge(id: "badge_10_stars", title: "Star Collector", description: "Earned 10 stars total!", imageName: "badge_10_stars", requiredStars: 10, module: nil),
        RewardBadge(id: "badge_reader_2", title: "Story Hero", description: "Read 3 full stories!", imageName: "badge_reader_2", requiredStars: 15, module: "read"),
        RewardBadge(id: "badge_writer_2", title: "Word Wizard", description: "Wrote 10 words correctly!", imageName: "badge_writer_2", requiredStars: 15, module: "write"),
        RewardBadge(id: "badge_artist_2", title: "Shape Master", description: "Drew 5 perfect shapes!", imageName: "badge_artist_2", requiredStars: 15, module: "draw"),
        RewardBadge(id: "badge_25_stars", title: "Super Learner", description: "Earned 25 stars! Amazing!", imageName: "badge_25_stars", requiredStars: 25, module: nil),
        RewardBadge(id: "badge_all_modules", title: "All-Rounder", description: "Completed a lesson in every module!", imageName: "badge_all_modules", requiredStars: 10, module: nil),
    ]
}
