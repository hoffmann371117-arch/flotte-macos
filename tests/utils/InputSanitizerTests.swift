import Foundation
import FlotteTypes
import FlotteUtils
import TestHarnessModule

public enum InputSanitizerTests {
    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("InputSanitizerTests") { suite in
            suite.runCase("testSanitizeIntentTextWhenControlCharsAndWhitespaceExist") {
                let dirty = "  数学分析\n\t 第四章   例题\u{0007}  "
                suite.assertEqual(InputSanitizer.sanitizeIntentText(dirty), "数学分析 第四章 例题")
            }
            suite.runCase("testSanitizeIntentTextWhenLengthExceedsMaximum") {
                let longInput = String(repeating: "数", count: 60)
                let cleaned = InputSanitizer.sanitizeIntentText(longInput)
                suite.assertEqual(cleaned.count, AppConstants.MAX_INTENT_CHARACTER_COUNT)
            }
            suite.runCase("testValidateFocusMinutesWhenOutOfBoundsReturnsDomainError") {
                let zeroResult = InputSanitizer.validateFocusMinutes(0)
                if case .failure(let err) = zeroResult {
                    suite.assertEqual(err.code, "INVALID_FOCUS_DURATION")
                } else {
                    suite.assertTrue(false, "Expected failure for 0 minutes")
                }
                let validResult = InputSanitizer.validateFocusMinutes(45)
                suite.assertEqual(validResult, .success(45))
            }
            suite.runCase("testSanitizeConfigurationWhenValuesExceedBoundaries") {
                let invalidConfig = SessionConfiguration(
                    focusMinutes: 999,
                    shortBreakMinutes: -5,
                    longBreakMinutes: 0,
                    sessionsPerCycle: 20,
                    mindfulChimeIntervalMinutes: 1,
                    idleReminderThresholdMinutes: 200
                )
                let sanitized = InputSanitizer.sanitizeConfiguration(invalidConfig)
                suite.assertEqual(sanitized.focusMinutes, AppConstants.MAX_FOCUS_MINUTES)
                suite.assertEqual(sanitized.shortBreakMinutes, AppConstants.MIN_BREAK_MINUTES)
                suite.assertEqual(sanitized.sessionsPerCycle, AppConstants.MAX_SESSIONS_PER_CYCLE)
                suite.assertEqual(sanitized.mindfulChimeIntervalMinutes, AppConstants.MIN_MINDFUL_CHIME_MINUTES)
                suite.assertEqual(sanitized.idleReminderThresholdMinutes, AppConstants.MAX_IDLE_REMINDER_MINUTES)
            }
        }
    }
}
