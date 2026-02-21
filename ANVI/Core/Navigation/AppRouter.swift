import SwiftUI
import Observation

@Observable
@MainActor
final class AppRouter {
    var path = NavigationPath()
    var isShowingParentGate = false
    var isShowingRewardsCelebration = false
    var pendingRewardStars = 0
    var pendingRewardMessage = ""

    // MARK: - Navigation
    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path = NavigationPath()
    }

    func popLast(_ count: Int) {
        let removeCount = min(count, path.count)
        path.removeLast(removeCount)
    }

    // MARK: - Parent Gate
    func presentParentGate() {
        isShowingParentGate = true
    }

    func dismissParentGate() {
        isShowingParentGate = false
    }

    // MARK: - Reward Celebration
    func showRewardCelebration(stars: Int, message: String) {
        pendingRewardStars = stars
        pendingRewardMessage = message
        isShowingRewardsCelebration = true
    }

    func dismissRewardCelebration() {
        isShowingRewardsCelebration = false
        pendingRewardStars = 0
        pendingRewardMessage = ""
    }

    // MARK: - Convenience
    func navigateToHome() {
        path = NavigationPath()
    }

    func navigateToModule(_ module: String) {
        switch module {
        case AppConstants.Module.read:
            push(.readModuleHome)
        case AppConstants.Module.write:
            push(.writeModuleHome)
        case AppConstants.Module.draw:
            push(.drawModuleHome)
        default:
            break
        }
    }
}
