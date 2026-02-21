import Foundation
import Observation
import OSLog

@Observable
@MainActor
final class ScreenTimeService {
    private(set) var sessionMinutesUsed: Int = 0
    private(set) var isLimitReached: Bool = false
    private(set) var isSessionActive: Bool = false

    private var sessionStartDate: Date?
    private var dailyLimitMinutes: Int = AppConstants.ScreenTime.defaultDailyLimitMinutes
    private var timer: Timer?

    func startSession(dailyLimitMinutes: Int) {
        self.dailyLimitMinutes = dailyLimitMinutes
        sessionStartDate = Date()
        isSessionActive = true
        isLimitReached = false

        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        Logger.screenTime.info("Screen time session started. Limit: \(dailyLimitMinutes) min")
    }

    func pauseSession() {
        timer?.invalidate()
        timer = nil
        isSessionActive = false
    }

    func resumeSession() {
        guard !isLimitReached else { return }
        isSessionActive = true
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func endSession() -> Int {
        timer?.invalidate()
        timer = nil
        isSessionActive = false
        let minutes = sessionMinutesUsed
        Logger.screenTime.info("Session ended. Total: \(minutes) min")
        return minutes
    }

    var remainingMinutes: Int {
        max(0, dailyLimitMinutes - sessionMinutesUsed)
    }

    var progressFraction: Double {
        guard dailyLimitMinutes > 0 else { return 0 }
        return min(1.0, Double(sessionMinutesUsed) / Double(dailyLimitMinutes))
    }

    private func tick() {
        sessionMinutesUsed += 1
        if sessionMinutesUsed >= dailyLimitMinutes {
            isLimitReached = true
            pauseSession()
            Logger.screenTime.info("Screen time limit reached!")
        }
    }
}
