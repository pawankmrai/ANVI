import LocalAuthentication

protocol BiometricServiceProtocol: AnyObject {
    var biometryType: LABiometryType { get }
    var isBiometricAvailable: Bool { get }

    func authenticate(reason: String) async throws -> Bool
    func validatePIN(_ pin: String, storedHash: String) -> Bool
    func hashPIN(_ pin: String) -> String
}
