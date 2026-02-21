import Foundation

enum AppConstants {
    enum App {
        static let bundleID = "com.anvi.app"
        static let version = "1.0.0"
        static let minimumAge = 3
        static let maximumAge = 11
    }

    enum Keychain {
        static let encryptionMasterKey = "anvi.encryption.masterKey"
        static let parentPINHash = "anvi.parent.pinHash"
        static let consentVersion = "anvi.consent.version"
    }

    enum Consent {
        static let currentVersion = "1.0"
    }

    enum ScreenTime {
        static let defaultDailyLimitMinutes = 30
        static let minimumLimitMinutes = 10
        static let maximumLimitMinutes = 120
    }

    enum Rewards {
        static let starsPerBadge = 10
        static let maxStarsPerLesson = 3
    }

    enum ML {
        static let inputImageSize = 224
        static let minimumConfidence: Double = 0.65
    }

    enum Speech {
        static let defaultRate: Float = 0.5
        static let childRate: Float = 0.4
        static let defaultPitch: Float = 1.1
    }

    enum AgeGroup {
        static let early = "3-5"
        static let middle = "6-8"
        static let upper = "9-11"
    }

    enum Module {
        static let read = "read"
        static let write = "write"
        static let draw = "draw"
    }
}
