import Foundation
import FlotteCore
import FlotteTypes
import TestHarnessModule

public enum DailyProgressTrackerTests {
    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("DailyProgressTrackerTests") { suite in
            suite.runCase("testAccumulateCompletedSessionsWhenSameDay") {
                let initial = DailyFocusRecord(
                    dayKey: "2026-12-27",
                    completedSessions: 2,
                    totalFocusedSeconds: 3000
                )
                let updated = DailyProgressTracker.recordCompletedFocus(
                    record: initial,
                    todayKey: "2026-12-27",
                    focusedSeconds: 1750
                )
                suite.assertEqual(updated.completedSessions, 3)
                suite.assertEqual(updated.totalFocusedSeconds, 4750)
            }

            suite.runCase("testResetCountersWhenNaturalDayRollsOver") {
                let yesterday = DailyFocusRecord(
                    dayKey: "2026-12-26",
                    completedSessions: 5,
                    totalFocusedSeconds: 9000
                )
                let rolled = DailyProgressTracker.synchronizeDayRollover(
                    record: yesterday,
                    todayKey: "2026-12-27"
                )
                suite.assertEqual(rolled.dayKey, "2026-12-27")
                suite.assertEqual(rolled.completedSessions, 0)
                suite.assertEqual(rolled.totalFocusedSeconds, 0)
            }

            suite.runCase("testIgnoreZeroOrNegativeFocusDurationWhenRecording") {
                let record = DailyFocusRecord(dayKey: "2026-12-27", completedSessions: 1, totalFocusedSeconds: 1500)
                let unchanged = DailyProgressTracker.recordCompletedFocus(
                    record: record,
                    todayKey: "2026-12-27",
                    focusedSeconds: 0
                )
                suite.assertEqual(unchanged, record)
            }
        }
    }
}
