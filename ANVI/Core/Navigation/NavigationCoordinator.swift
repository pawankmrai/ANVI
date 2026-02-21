import SwiftUI

/// Determines which root screen to show based on app state
@Observable
@MainActor
final class NavigationCoordinator {
    var hasCompletedOnboarding: Bool = false
    var isFirstLaunch: Bool = true

    init() {
        checkOnboardingState()
    }

    private func checkOnboardingState() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "anvi.onboarding.completed")
        isFirstLaunch = !UserDefaults.standard.bool(forKey: "anvi.launched.before")
        if isFirstLaunch {
            UserDefaults.standard.set(true, forKey: "anvi.launched.before")
        }
    }

    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "anvi.onboarding.completed")
        hasCompletedOnboarding = true
    }

    func resetOnboarding() {
        UserDefaults.standard.set(false, forKey: "anvi.onboarding.completed")
        hasCompletedOnboarding = false
    }
}
