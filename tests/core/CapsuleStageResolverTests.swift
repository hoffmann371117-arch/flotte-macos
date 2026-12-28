import Foundation
import FlotteCore
import FlotteTypes
import TestHarnessModule

public enum CapsuleStageResolverTests {
    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("CapsuleStageResolverTests") { suite in
            suite.runCase("testReturnDawnEntryWhenIdleOrEarlyFocus") {
                let idle = TimerStateSnapshot(phase: .idle)
                suite.assertEqual(CapsuleStageResolver.resolveStage(for: idle), .dawnEntry)

                let early = TimerStateSnapshot(
                    phase: .focusing,
                    targetDurationSeconds: 1000,
                    remainingSeconds: 700
                )
                suite.assertEqual(CapsuleStageResolver.resolveStage(for: early), .dawnEntry)
            }

            suite.runCase("testTransitionAcrossDeepPondAndAfternoonGlowAtThresholds") {
                let midBoundary = TimerStateSnapshot(
                    phase: .focusing,
                    targetDurationSeconds: 1000,
                    remainingSeconds: 650
                )
                suite.assertEqual(CapsuleStageResolver.resolveStage(for: midBoundary), .deepPond)

                let lateBoundary = TimerStateSnapshot(
                    phase: .focusing,
                    targetDurationSeconds: 1000,
                    remainingSeconds: 250
                )
                suite.assertEqual(CapsuleStageResolver.resolveStage(for: lateBoundary), .afternoonGlow)
            }

            suite.runCase("testResolveDistinctPalettesWhenOvertimeBreakOrPaused") {
                let overtime = TimerStateSnapshot(phase: .overtime, remainingSeconds: 0, overtimeSeconds: 60)
                suite.assertEqual(CapsuleStageResolver.resolveStage(for: overtime), .flowOvertime)

                let paused = TimerStateSnapshot(phase: .paused, remainingSeconds: 900)
                suite.assertEqual(CapsuleStageResolver.resolveStage(for: paused), .pausedMist)

                let shortBreak = TimerStateSnapshot(phase: .shortBreak, remainingSeconds: 200)
                suite.assertEqual(CapsuleStageResolver.resolveStage(for: shortBreak), .gentleBreak)
            }
        }
    }
}
