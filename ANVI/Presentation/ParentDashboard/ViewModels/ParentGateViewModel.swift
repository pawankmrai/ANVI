import Foundation
import Observation

@Observable
@MainActor
final class ParentGateViewModel {
    var enteredPIN = ""
    var isAuthenticated = false
    var isLoading = false
    var errorMessage: String?
    var attemptsRemaining = 3

    private let validatePINUseCase: ValidateParentPINUseCase
    private let profileID: UUID

    init(validatePINUseCase: ValidateParentPINUseCase, profileID: UUID) {
        self.validatePINUseCase = validatePINUseCase
        self.profileID = profileID
    }

    func authenticateWithBiometrics() async {
        isLoading = true
        errorMessage = nil
        do {
            isAuthenticated = try await validatePINUseCase.executeBiometric(
                reason: "Access Parent Dashboard"
            )
        } catch {
            errorMessage = "Biometric authentication failed. Please enter your PIN."
        }
        isLoading = false
    }

    func validatePIN() async {
        guard enteredPIN.count == 4 else { return }
        isLoading = true
        errorMessage = nil
        do {
            let valid = try await validatePINUseCase.execute(pin: enteredPIN, profileID: profileID)
            if valid {
                isAuthenticated = true
                HapticManager.shared.success()
            } else {
                attemptsRemaining -= 1
                HapticManager.shared.error()
                if attemptsRemaining > 0 {
                    errorMessage = "Wrong PIN. \(attemptsRemaining) attempt\(attemptsRemaining == 1 ? "" : "s") remaining."
                } else {
                    errorMessage = "Too many wrong attempts. Please try again later."
                }
                enteredPIN = ""
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func addDigit(_ digit: String) {
        guard enteredPIN.count < 4 else { return }
        enteredPIN += digit
        HapticManager.shared.selection()
        if enteredPIN.count == 4 {
            Task { await validatePIN() }
        }
    }

    func deleteDigit() {
        guard !enteredPIN.isEmpty else { return }
        enteredPIN.removeLast()
    }
}
