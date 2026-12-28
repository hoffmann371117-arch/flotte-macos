import Foundation
import FlotteTypes

public enum DailyProgressTracker {
    public static func synchronizeDayRollover(
        record: DailyFocusRecord,
        todayKey: String
    ) -> DailyFocusRecord {
        if record.dayKey == todayKey {
            return record
        }
        return DailyFocusRecord(dayKey: todayKey, completedSessions: 0, totalFocusedSeconds: 0)
    }

    public static func recordCompletedFocus(
        record: DailyFocusRecord,
        todayKey: String,
        focusedSeconds: Int
    ) -> DailyFocusRecord {
        var current = synchronizeDayRollover(record: record, todayKey: todayKey)
        guard focusedSeconds > 0 else { return current }
        current.completedSessions += 1
        current.totalFocusedSeconds += focusedSeconds
        return current
    }
}
