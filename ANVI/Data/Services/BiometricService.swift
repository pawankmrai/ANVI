import Foundation
import LocalAuthentication
import CryptoKit
import OSLog

final class BiometricService: BiometricServiceProtocol {
    private let context = LAContext()
    private let appSalt = "anvi.pin.salt.v1"

    var biometryType: LABiometryType {
        var error: NSError?
        context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        return context.biometryType
    }

    var isBiometricAvailable: Bool {
        var error: NSError?
        return context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        )
    }

    func authenticate(reason: String) async throws -> Bool {
        let freshContext = LAContext()
        do {
            return try await freshContext.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
        } catch {
            Logger.parent.error("Biometric auth failed: \(error)")
            throw error
        }
    }

    func validatePIN(_ pin: String, storedHash: String) -> Bool {
        hashPIN(pin) == storedHash
    }

    func hashPIN(_ pin: String) -> String {
        let salted = pin + appSalt
        guard let data = salted.data(using: .utf8) else { return "" }
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
