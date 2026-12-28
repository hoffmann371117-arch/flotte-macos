import Foundation
import FlotteCore
import FlotteTypes
import TestHarnessModule

public enum ReminderEvaluatorTests {
    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("ReminderEvaluatorTests") { suite in
            suite.runCase("testEmitPhaseTransitionReminderWhenEnteringOvertime") {
                let config = SessionConfiguration()
                let prev = TimerStateSnapshot(phase: .focusing, remainingSeconds: 1)
                let curr = TimerStateSnapshot(phase: .overtime, remainingSeconds: 0, overtimeSeconds: 1)
                let result = ReminderEvaluator.evaluateReminders(.init(
                    states: .init(previous: prev, current: curr),
                    configuration: config,
                    now: 1501.0
                ))
                suite.assertEqual(result.events.count, 1)
                suite.assertEqual(result.events.first?.kind, .focusTargetReached)
            }

            suite.runCase("testEmitMindfulChimeOncePerIntervalWhenFocusing") {
                let config = SessionConfiguration(focusMinutes: 45, mindfulChimeIntervalMinutes: 15)
                let prev = TimerStateSnapshot(
                    phase: .focusing,
                    intentText: "悲惨世界",
                    targetDurationSeconds: 2700,
                    remainingSeconds: 1801
                )
                let curr = TimerStateSnapshot(
                    phase: .focusing,
                    intentText: "悲惨世界",
                    targetDurationSeconds: 2700,
                    remainingSeconds: 1795
                )
                let firstPass = ReminderEvaluator.evaluateReminders(.init(
                    states: .init(previous: prev, current: curr),
                    configuration: config,
                    now: 905.0
                ))
                suite.assertEqual(firstPass.events.count, 1)
                suite.assertEqual(firstPass.events.first?.kind, .mindfulChime)
                suite.assertEqual(firstPass.updatedState.lastMindfulChimeStep, 1)

                let duplicatePass = ReminderEvaluator.evaluateReminders(.init(
                    states: .init(previous: firstPass.updatedState, current: firstPass.updatedState),
                    configuration: config,
                    now: 910.0
                ))
                suite.assertEqual(duplicatePass.events.count, 0)
            }

            suite.runCase("testEmitIdleReminderOnlyOnceWhenPausedExceedsThreshold") {
                let config = SessionConfiguration(idleReminderThresholdMinutes: 8)
                let paused = TimerStateSnapshot(phase: .paused, pauseStartedAt: 100.0)
                let firstEval = ReminderEvaluator.evaluateReminders(.init(
                    states: .init(previous: paused, current: paused),
                    configuration: config,
                    now: 580.0
                ))
                suite.assertEqual(firstEval.events.count, 1)
                suite.assertEqual(firstEval.events.first?.kind, .pausedTooLong)

                let secondEval = ReminderEvaluator.evaluateReminders(.init(
                    states: .init(previous: firstEval.updatedState, current: firstEval.updatedState),
                    configuration: config,
                    now: 1000.0
                ))
                suite.assertEqual(secondEval.events.count, 0)
            }
        }
    }
}
