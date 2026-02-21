import Foundation
import Observation

@Observable
@MainActor
final class HomeViewModel {
    var childProfile: ChildProfile?
    var isLoading = false
    var errorMessage: String?

    private let profileRepository: ChildProfileRepositoryProtocol
    private let screenTimeService: ScreenTimeService
    private let avatarViewModel: AvatarViewModel

    init(
        profileRepository: ChildProfileRepositoryProtocol,
        screenTimeService: ScreenTimeService,
        avatarViewModel: AvatarViewModel
    ) {
        self.profileRepository = profileRepository
        self.screenTimeService = screenTimeService
        self.avatarViewModel = avatarViewModel
    }

    func onAppear() {
        Task {
            await loadProfile()
        }
    }

    func onDisappear() {
        _ = screenTimeService.endSession()
    }

    private func loadProfile() async {
        isLoading = true
        do {
            childProfile = try await profileRepository.fetch()
            if let profile = childProfile {
                screenTimeService.startSession(dailyLimitMinutes: profile.screenTimeLimitMinutes)
                avatarViewModel.greet(childName: profile.name)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Good Evening"
        }
    }

    var childFirstName: String {
        childProfile?.name.components(separatedBy: " ").first ?? "Friend"
    }

    var totalStars: Int { childProfile?.totalStars ?? 0 }

    var isScreenTimeLimitReached: Bool { screenTimeService.isLimitReached }
    var screenTimeProgress: Double { screenTimeService.progressFraction }
    var remainingMinutes: Int { screenTimeService.remainingMinutes }
}
