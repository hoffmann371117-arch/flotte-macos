import Foundation
import FlotteTypes

public enum InputSanitizer {
    public static func sanitizeIntentText(_ rawInput: String) -> String {
        let filteredScalars = rawInput.unicodeScalars.filter { scalar in
            !CharacterSet.controlCharacters.contains(scalar)
        }
        let collapsedWhitespace = String(String.UnicodeScalarView(filteredScalars))
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        if collapsedWhitespace.count <= AppConstants.MAX_INTENT_CHARACTER_COUNT {
            return collapsedWhitespace
        }
        let limitIndex = collapsedWhitespace.index(
            collapsedWhitespace.startIndex,
            offsetBy: AppConstants.MAX_INTENT_CHARACTER_COUNT
        )
        return String(collapsedWhitespace[..<limitIndex])
    }

    public static func validateFocusMinutes(_ minutes: Int) -> Result<Int, FocusDomainError> {
        guard minutes >= AppConstants.MIN_FOCUS_MINUTES && minutes <= AppConstants.MAX_FOCUS_MINUTES else {
            return .failure(FocusDomainError(
                code: "INVALID_FOCUS_DURATION",
                message: "专注时长需在 \(AppConstants.MIN_FOCUS_MINUTES) 至 \(AppConstants.MAX_FOCUS_MINUTES) 分钟之间。",
                context: ["inputMinutes": "\(minutes)"]
            ))
        }
        return .success(minutes)
    }

    public static func validateBreakMinutes(_ minutes: Int) -> Result<Int, FocusDomainError> {
        guard minutes >= AppConstants.MIN_BREAK_MINUTES && minutes <= AppConstants.MAX_BREAK_MINUTES else {
            return .failure(FocusDomainError(
                code: "INVALID_BREAK_DURATION",
                message: "休息时长需在 \(AppConstants.MIN_BREAK_MINUTES) 至 \(AppConstants.MAX_BREAK_MINUTES) 分钟之间。",
                context: ["inputMinutes": "\(minutes)"]
            ))
        }
        return .success(minutes)
    }

    public static func sanitizeConfiguration(_ config: SessionConfiguration) -> SessionConfiguration {
        var sanitized = config
        sanitized.focusMinutes = clampValue(
            config.focusMinutes,
            min: AppConstants.MIN_FOCUS_MINUTES,
            max: AppConstants.MAX_FOCUS_MINUTES
        )
        sanitized.shortBreakMinutes = clampValue(
            config.shortBreakMinutes,
            min: AppConstants.MIN_BREAK_MINUTES,
            max: AppConstants.MAX_BREAK_MINUTES
        )
        sanitized.longBreakMinutes = clampValue(
            config.longBreakMinutes,
            min: AppConstants.MIN_BREAK_MINUTES,
            max: AppConstants.MAX_BREAK_MINUTES
        )
        sanitized.sessionsPerCycle = clampValue(
            config.sessionsPerCycle,
            min: AppConstants.MIN_SESSIONS_PER_CYCLE,
            max: AppConstants.MAX_SESSIONS_PER_CYCLE
        )
        sanitized.mindfulChimeIntervalMinutes = clampValue(
            config.mindfulChimeIntervalMinutes,
            min: AppConstants.MIN_MINDFUL_CHIME_MINUTES,
            max: AppConstants.MAX_MINDFUL_CHIME_MINUTES
        )
        sanitized.idleReminderThresholdMinutes = clampValue(
            config.idleReminderThresholdMinutes,
            min: AppConstants.MIN_IDLE_REMINDER_MINUTES,
            max: AppConstants.MAX_IDLE_REMINDER_MINUTES
        )
        return sanitized
    }

    private static func clampValue(_ value: Int, min lower: Int, max upper: Int) -> Int {
        Swift.min(upper, Swift.max(lower, value))
    }
}
