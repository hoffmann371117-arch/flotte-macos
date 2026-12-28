import Foundation

public struct TimerStateSnapshot: Codable, Equatable, Sendable {
    public var phase: FocusPhase
    public var intentText: String
    public var completedInCycle: Int
    public var phaseStartedAt: TimeInterval?
    public var targetDurationSeconds: TimeInterval
    public var accumulatedPausedSeconds: TimeInterval
    public var pauseStartedAt: TimeInterval?
    public var breakEndedAt: TimeInterval?
    public var remainingSeconds: TimeInterval
    public var overtimeSeconds: TimeInterval
    public var lastMindfulChimeStep: Int
    public var hasSentIdleReminderInCurrentWait: Bool

    public init(
        phase: FocusPhase = .idle,
        intentText: String = "",
        completedInCycle: Int = 0,
        phaseStartedAt: TimeInterval? = nil,
        targetDurationSeconds: TimeInterval = TimeInterval(
            AppConstants.DEFAULT_FOCUS_MINUTES * AppConstants.SECONDS_PER_MINUTE
        ),
        accumulatedPausedSeconds: TimeInterval = 0,
        pauseStartedAt: TimeInterval? = nil,
        breakEndedAt: TimeInterval? = nil,
        remainingSeconds: TimeInterval = TimeInterval(
            AppConstants.DEFAULT_FOCUS_MINUTES * AppConstants.SECONDS_PER_MINUTE
        ),
        overtimeSeconds: TimeInterval = 0,
        lastMindfulChimeStep: Int = 0,
        hasSentIdleReminderInCurrentWait: Bool = false
    ) {
        self.phase = phase
        self.intentText = intentText
        self.completedInCycle = completedInCycle
        self.phaseStartedAt = phaseStartedAt
        self.targetDurationSeconds = targetDurationSeconds
        self.accumulatedPausedSeconds = accumulatedPausedSeconds
        self.pauseStartedAt = pauseStartedAt
        self.breakEndedAt = breakEndedAt
        self.remainingSeconds = remainingSeconds
        self.overtimeSeconds = overtimeSeconds
        self.lastMindfulChimeStep = lastMindfulChimeStep
        self.hasSentIdleReminderInCurrentWait = hasSentIdleReminderInCurrentWait
    }

    public var progressRatio: Double {
        guard targetDurationSeconds > 0 else { return 0.0 }
        if phase == .overtime { return 1.0 }
        if phase == .idle { return 0.0 }
        if phase == .breakEnded { return 1.0 }
        let ratio = 1.0 - (remainingSeconds / targetDurationSeconds)
        return min(1.0, max(0.0, ratio))
    }
}
