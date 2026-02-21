import SwiftData
import Foundation

@Model
final class CDParentalConsent {
    @Attribute(.unique) var id: UUID
    var consentVersion: String
    var consentGrantedAt: Date
    var voiceDataOptIn: Bool
    var cloudAIOptIn: Bool
    var dataRegion: String          // "IN", "US"
    var encryptedPINHash: String    // SHA-256 hash, encrypted at rest
    var profile: CDChildProfile?

    init(
        id: UUID = UUID(),
        consentVersion: String,
        consentGrantedAt: Date = Date(),
        voiceDataOptIn: Bool = false,
        cloudAIOptIn: Bool = false,
        dataRegion: String = "IN",
        encryptedPINHash: String
    ) {
        self.id = id
        self.consentVersion = consentVersion
        self.consentGrantedAt = consentGrantedAt
        self.voiceDataOptIn = voiceDataOptIn
        self.cloudAIOptIn = cloudAIOptIn
        self.dataRegion = dataRegion
        self.encryptedPINHash = encryptedPINHash
    }
}
