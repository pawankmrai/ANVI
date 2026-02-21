import Foundation
import CryptoKit
import OSLog

final class EncryptionService: EncryptionServiceProtocol {
    private let keychain = KeychainHelper.shared
    private var key: SymmetricKey?

    init() {
        loadOrCreateKey()
    }

    // MARK: - Key Management

    func generateAndStoreKey() {
        let newKey = SymmetricKey(size: .bits256)
        let keyData = newKey.withUnsafeBytes { Data($0) }
        do {
            try keychain.save(keyData, forKey: AppConstants.Keychain.encryptionMasterKey)
            self.key = newKey
            Logger.encryption.info("Encryption key generated and stored")
        } catch {
            Logger.encryption.error("Failed to store encryption key: \(error)")
        }
    }

    func isKeyAvailable() -> Bool {
        keychain.exists(forKey: AppConstants.Keychain.encryptionMasterKey)
    }

    private func loadOrCreateKey() {
        if let keyData = try? keychain.load(forKey: AppConstants.Keychain.encryptionMasterKey) {
            key = SymmetricKey(data: keyData)
        } else {
            generateAndStoreKey()
        }
    }

    // MARK: - Encryption

    func encrypt(_ data: Data) throws -> Data {
        guard let key else { throw EncryptionError.keyNotAvailable }
        let sealedBox = try AES.GCM.seal(data, using: key)
        guard let combined = sealedBox.combined else {
            throw EncryptionError.encryptionFailed
        }
        return combined
    }

    func decrypt(_ data: Data) throws -> Data {
        guard let key else { throw EncryptionError.keyNotAvailable }
        let sealedBox = try AES.GCM.SealedBox(combined: data)
        return try AES.GCM.open(sealedBox, using: key)
    }

    func encryptString(_ string: String) throws -> String {
        guard let data = string.data(using: .utf8) else {
            throw EncryptionError.encodingFailed
        }
        let encrypted = try encrypt(data)
        return encrypted.base64EncodedString()
    }

    func decryptString(_ string: String) throws -> String {
        guard let data = Data(base64Encoded: string) else {
            throw EncryptionError.decodingFailed
        }
        let decrypted = try decrypt(data)
        guard let result = String(data: decrypted, encoding: .utf8) else {
            throw EncryptionError.decodingFailed
        }
        return result
    }
}

enum EncryptionError: LocalizedError {
    case keyNotAvailable
    case encryptionFailed
    case decryptionFailed
    case encodingFailed
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .keyNotAvailable: "Encryption key is not available"
        case .encryptionFailed: "Encryption failed"
        case .decryptionFailed: "Decryption failed"
        case .encodingFailed: "Failed to encode data for encryption"
        case .decodingFailed: "Failed to decode decrypted data"
        }
    }
}
