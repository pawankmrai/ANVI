import Foundation

protocol EncryptionServiceProtocol: AnyObject {
    func encrypt(_ data: Data) throws -> Data
    func decrypt(_ data: Data) throws -> Data
    func encryptString(_ string: String) throws -> String
    func decryptString(_ string: String) throws -> String
    func generateAndStoreKey()
    func isKeyAvailable() -> Bool
}
