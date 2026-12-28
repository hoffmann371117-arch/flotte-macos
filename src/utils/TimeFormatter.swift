import Foundation
import FlotteTypes

public enum TimeFormatter {
    public static func formatExactClock(seconds: TimeInterval, isOvertime: Bool = false) -> String {
        let clampedSeconds = max(0, Int(ceil(seconds - 0.0001)))
        let overtimeRounded = max(0, Int(floor(seconds + 0.0001)))
        let displayTotal = isOvertime ? overtimeRounded : clampedSeconds
        let hours = displayTotal / AppConstants.SECONDS_PER_HOUR
        let minutes = (displayTotal % AppConstants.SECONDS_PER_HOUR) / AppConstants.SECONDS_PER_MINUTE
        let secs = displayTotal % AppConstants.SECONDS_PER_MINUTE
        let prefix = isOvertime ? "+" : ""
        if hours > 0 {
            return String(format: "%@%02d:%02d:%02d", prefix, hours, minutes, secs)
        }
        return String(format: "%@%02d:%02d", prefix, minutes, secs)
    }

    public static func formatSilentMinutes(remainingSeconds: TimeInterval) -> String {
        let totalSeconds = max(0, remainingSeconds)
        let roundedUpMinutes = max(1, Int(ceil(totalSeconds / Double(AppConstants.SECONDS_PER_MINUTE))))
        if totalSeconds <= 0 {
            return "0 min"
        }
        return "\(roundedUpMinutes) min"
    }

    public static func formatDailyDuration(totalSeconds: Int) -> String {
        let safeSeconds = max(0, totalSeconds)
        let totalMinutes = safeSeconds / AppConstants.SECONDS_PER_MINUTE
        let hours = totalMinutes / AppConstants.SECONDS_PER_MINUTE
        let minutes = totalMinutes % AppConstants.SECONDS_PER_MINUTE
        if hours > 0 {
            return "\(hours)h \(String(format: "%02d", minutes))m"
        }
        return "\(minutes)m"
    }

    public static func truncateIntentForMini(_ intentText: String) -> String {
        let trimmed = intentText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > AppConstants.MINI_INTENT_DISPLAY_LIMIT else {
            return trimmed
        }
        let endIndex = trimmed.index(trimmed.startIndex, offsetBy: AppConstants.MINI_INTENT_DISPLAY_LIMIT)
        return String(trimmed[..<endIndex]) + "…"
    }
}
