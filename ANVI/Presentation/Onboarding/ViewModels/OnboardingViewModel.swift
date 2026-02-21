import Foundation
import Observation

@Observable
@MainActor
final class OnboardingViewModel {
    // Consent step
    var voiceDataOptIn = false
    var cloudAIOptIn = false
    var hasScrolledConsent = false
    var consentAgreed = false

    // Profile step
    var childName = ""
    var selectedAvatar = "avatar_robot"
    var selectedAgeGroup = AppConstants.AgeGroup.early
    var selectedLanguage = "en"

    // PIN step
    var pin = ""
    var confirmPin = ""
    var pinError: String?

    // State
    var isLoading = false
    var errorMessage: String?
    var createdProfile: ChildProfile?

    private let createProfileUseCase: CreateChildProfileUseCase
    private let recordConsentUseCase: RecordParentalConsentUseCase
    private let coordinator: NavigationCoordinator

    init(
        createProfileUseCase: CreateChildProfileUseCase,
        recordConsentUseCase: RecordParentalConsentUseCase,
        coordinator: NavigationCoordinator
    ) {
        self.createProfileUseCase = createProfileUseCase
        self.recordConsentUseCase = recordConsentUseCase
        self.coordinator = coordinator
    }

    var isNameValid: Bool { childName.trimmed.count >= 2 }
    var isPINValid: Bool { pin.count == 4 && pin.allSatisfy(\.isNumber) }
    var doPINsMatch: Bool { pin == confirmPin }

    var canSubmitConsent: Bool { consentAgreed }
    var canSubmitProfile: Bool { isNameValid }
    var canSubmitPIN: Bool { isPINValid && doPINsMatch }

    func validatePIN() {
        pinError = nil
        if pin.count == 4 && !pin.allSatisfy(\.isNumber) {
            pinError = "PIN must be 4 numbers"
        } else if confirmPin.count == 4 && pin != confirmPin {
            pinError = "PINs don't match"
        }
    }

    func submitProfileAndConsent() async {
        guard canSubmitProfile && canSubmitPIN else { return }
        isLoading = true
        errorMessage = nil
        do {
            let profile = try await createProfileUseCase.execute(
                name: childName,
                avatarIdentifier: selectedAvatar,
                ageGroup: selectedAgeGroup,
                languageCode: selectedLanguage
            )
            createdProfile = profile
            try await recordConsentUseCase.execute(
                profileID: profile.id,
                pin: pin,
                voiceDataOptIn: voiceDataOptIn,
                cloudAIOptIn: cloudAIOptIn
            )
            coordinator.completeOnboarding()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    let availableAvatars = [
        "avatar_robot", "avatar_cat", "avatar_dog",
        "avatar_bear", "avatar_bunny", "avatar_owl"
    ]

    let availableLanguages = [
        ("en", "English"), ("hi", "हिंदी")
    ]
}
