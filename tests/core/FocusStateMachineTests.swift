import Foundation
import FlotteCore
import FlotteTypes
import TestHarnessModule

public enum FocusStateMachineTests {
    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("FocusStateMachineTests") { suite in
            suite.runCase("testRemainDriftFreeWhenArbitraryTimestampJumpOccurs") {
                let config = SessionConfiguration(focusMinutes: 25)
                let initial = TimerStateSnapshot(intentText: "高等代数")
                let started = FocusStateMachine.startFocus(from: initial, configuration: config, now: 1000.0)
                let outcome = FocusStateMachine.evaluateTick(
                    current: started,
                    configuration: config,
                    now: 1734.62
                )
                suite.assertEqual(outcome.snapshot.phase, .focusing)
                suite.assertApproxEqual(
                    outcome.snapshot.remainingSeconds,
                    765.38,
                    tolerance: AppConstants.DRIFT_TOLERANCE_SECONDS
                )
            }

            suite.runCase("testTransitionToOvertimeWhenFocusElapsesAndFlowEnabled") {
                let config = SessionConfiguration(focusMinutes: 25, isFlowOvertimeEnabled: true)
                let started = FocusStateMachine.startFocus(
                    from: TimerStateSnapshot(),
                    configuration: config,
                    now: 100.0
                )
                let outcome = FocusStateMachine.evaluateTick(
                    current: started,
                    configuration: config,
                    now: 100.0 + 1500.0 + 252.0
                )
                suite.assertEqual(outcome.snapshot.phase, .overtime)
                suite.assertEqual(outcome.snapshot.remainingSeconds, 0)
                suite.assertApproxEqual(outcome.snapshot.overtimeSeconds, 252.0, tolerance: 0.01)
            }

            suite.runCase("testSubtractPausedDurationWhenSessionPausedAndResumed") {
                let config = SessionConfiguration(focusMinutes: 25)
                let started = FocusStateMachine.startFocus(
                    from: TimerStateSnapshot(),
                    configuration: config,
                    now: 0.0
                )
                let paused = FocusStateMachine.pauseFocus(current: started, now: 300.0)
                suite.assertEqual(paused.phase, .paused)
                let resumed = FocusStateMachine.resumeFocus(current: paused, now: 500.0)
                let tick = FocusStateMachine.evaluateTick(
                    current: resumed,
                    configuration: config,
                    now: 600.0
                )
                suite.assertApproxEqual(tick.snapshot.remainingSeconds, 1100.0, tolerance: 0.01)
            }

            suite.runCase("testEnterLongBreakAndCreditOvertimeWhenFourthSessionCompletes") {
                let config = SessionConfiguration(
                    focusMinutes: 25,
                    shortBreakMinutes: 5,
                    longBreakMinutes: 15,
                    sessionsPerCycle: 4,
                    isFlowOvertimeEnabled: true
                )
                let base = TimerStateSnapshot(completedInCycle: 3)
                let started = FocusStateMachine.startFocus(from: base, configuration: config, now: 0.0)
                let overtime = FocusStateMachine.evaluateTick(
                    current: started,
                    configuration: config,
                    now: 1800.0
                ).snapshot
                let completed = FocusStateMachine.completeFocusAndStartBreak(
                    current: overtime,
                    configuration: config,
                    now: 1800.0
                )
                suite.assertEqual(completed.snapshot.phase, .longBreak)
                suite.assertEqual(completed.completedFocusSecondsToRecord, 1800)
                suite.assertEqual(completed.snapshot.completedInCycle, 4)
            }
        }
    }
}
