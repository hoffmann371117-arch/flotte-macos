import Foundation
import FlotteUtils
import TestHarnessModule

public enum TimeFormatterTests {
    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("TimeFormatterTests") { suite in
            suite.runCase("testFormatExactClockWhenStandardCountdown") {
                suite.assertEqual(TimeFormatter.formatExactClock(seconds: 1455), "24:15")
            }
            suite.runCase("testFormatExactClockWhenOvertimeExceedsZero") {
                suite.assertEqual(
                    TimeFormatter.formatExactClock(seconds: 252, isOvertime: true),
                    "+04:12"
                )
            }
            suite.runCase("testFormatExactClockWhenDurationExceedsOneHour") {
                suite.assertEqual(TimeFormatter.formatExactClock(seconds: 3661), "01:01:01")
            }
            suite.runCase("testFormatSilentMinutesWhenSubMinuteRoundsUpToOneMinute") {
                suite.assertEqual(TimeFormatter.formatSilentMinutes(remainingSeconds: 12), "1 min")
                suite.assertEqual(TimeFormatter.formatSilentMinutes(remainingSeconds: 1455), "25 min")
                suite.assertEqual(TimeFormatter.formatSilentMinutes(remainingSeconds: 0), "0 min")
            }
            suite.runCase("testFormatDailyDurationWhenHoursAndMinutesPresent") {
                suite.assertEqual(TimeFormatter.formatDailyDuration(totalSeconds: 5100), "1h 25m")
                suite.assertEqual(TimeFormatter.formatDailyDuration(totalSeconds: 1500), "25m")
            }
            suite.runCase("testTruncateIntentForMiniWhenExceedingCharacterLimit") {
                let longText = "数学分析第四章一致连续性证明与课后习题精读"
                let truncated = TimeFormatter.truncateIntentForMini(longText)
                suite.assertEqual(truncated, "数学分析第四章一致连续性证明…")
            }
        }
    }
}
