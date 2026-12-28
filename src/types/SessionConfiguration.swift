import Foundation

public struct SessionConfiguration: Codable, Equatable, Sendable {
    public var focusMinutes: Int
    public var shortBreakMinutes: Int
    public var longBreakMinutes: Int
    public var sessionsPerCycle: Int
    public var isFlowOvertimeEnabled: Bool
    public var isPhaseTransitionReminderEnabled: Bool
    public var isMindfulChimeEnabled: Bool
    public var mindfulChimeIntervalMinutes: Int
    public var isIdleReminderEnabled: Bool
    public var idleReminderThresholdMinutes: Int
    public var isSoundMuted: Bool
    public var isMiniSilentMinuteMode: Bool
    public var isMiniIntentVisible: Bool

    public init(
        focusMinutes: Int = AppConstants.DEFAULT_FOCUS_MINUTES,
        shortBreakMinutes: Int = AppConstants.DEFAULT_SHORT_BREAK_MINUTES,
        longBreakMinutes: Int = AppConstants.DEFAULT_LONG_BREAK_MINUTES,
        sessionsPerCycle: Int = AppConstants.DEFAULT_SESSIONS_PER_CYCLE,
        isFlowOvertimeEnabled: Bool = true,
        isPhaseTransitionReminderEnabled: Bool = true,
        isMindfulChimeEnabled: Bool = true,
        mindfulChimeIntervalMinutes: Int = AppConstants.DEFAULT_MINDFUL_CHIME_MINUTES,
        isIdleReminderEnabled: Bool = true,
        idleReminderThresholdMinutes: Int = AppConstants.DEFAULT_IDLE_REMINDER_MINUTES,
        isSoundMuted: Bool = false,
        isMiniSilentMinuteMode: Bool = true,
        isMiniIntentVisible: Bool = true
    ) {
        self.focusMinutes = focusMinutes
        self.shortBreakMinutes = shortBreakMinutes
        self.longBreakMinutes = longBreakMinutes
        self.sessionsPerCycle = sessionsPerCycle
        self.isFlowOvertimeEnabled = isFlowOvertimeEnabled
        self.isPhaseTransitionReminderEnabled = isPhaseTransitionReminderEnabled
        self.isMindfulChimeEnabled = isMindfulChimeEnabled
        self.mindfulChimeIntervalMinutes = mindfulChimeIntervalMinutes
        self.isIdleReminderEnabled = isIdleReminderEnabled
        self.idleReminderThresholdMinutes = idleReminderThresholdMinutes
        self.isSoundMuted = isSoundMuted
        self.isMiniSilentMinuteMode = isMiniSilentMinuteMode
        self.isMiniIntentVisible = isMiniIntentVisible
    }

    public var focusDurationSeconds: TimeInterval {
        TimeInterval(focusMinutes * AppConstants.SECONDS_PER_MINUTE)
    }

    public var shortBreakDurationSeconds: TimeInterval {
        TimeInterval(shortBreakMinutes * AppConstants.SECONDS_PER_MINUTE)
    }

    public var longBreakDurationSeconds: TimeInterval {
        TimeInterval(longBreakMinutes * AppConstants.SECONDS_PER_MINUTE)
    }

    public var mindfulChimeIntervalSeconds: TimeInterval {
        TimeInterval(mindfulChimeIntervalMinutes * AppConstants.SECONDS_PER_MINUTE)
    }

    public var idleReminderThresholdSeconds: TimeInterval {
        TimeInterval(idleReminderThresholdMinutes * AppConstants.SECONDS_PER_MINUTE)
    }
}
