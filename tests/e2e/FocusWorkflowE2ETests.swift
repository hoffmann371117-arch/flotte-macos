import Foundation
import FlotteAdapters
import FlotteServices
import FlotteTypes
import FlotteUtils
import ServicesTestsModule
import TestHarnessModule

public enum FocusWorkflowE2ETests {
    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("FocusWorkflowE2ETests") { suite in
            suite.runCase("testCompleteFullDayLifecycleWithR1R2R3AndOvertimeRollover") {
                let tempDir = FileManager.default.temporaryDirectory
                    .appendingPathComponent("flotte_e2e_\(UUID().uuidString)")
                defer { try? FileManager.default.removeItem(at: tempDir) }

                let envConfig = EnvironmentConfigLoader.loadConfiguration(
                    envFileURL: nil,
                    processEnv: [
                        "FLOTTE_DEFAULT_FOCUS_MINUTES": "45",
                        "FLOTTE_MINDFUL_CHIME_MINUTES": "15",
                        "FLOTTE_IDLE_REMINDER_MINUTES": "8"
                    ]
                )
                let logger = FocusSessionServiceTests.SilentLogger()
                let clock = FocusSessionServiceTests.MockClock()
                let notifier = FocusSessionServiceTests.SpyNotifier()
                let sound = FocusSessionServiceTests.SpySound()
                let storage = JsonFileStorageAdapter(storageDirectoryURL: tempDir, logger: logger)

                let service = FocusSessionService(
                    system: .init(clock: clock, storage: storage, logger: logger),
                    alerts: .init(notifications: notifier, sound: sound),
                    initialConfiguration: envConfig.defaultConfiguration
                )

                service.updateIntentText("高等代数 · 特征值与特征向量")
                service.startOrResumeFocus()
                suite.assertEqual(service.snapshot.phase, .focusing)
                suite.assertEqual(
                    TimeFormatter.formatSilentMinutes(remainingSeconds: service.snapshot.remainingSeconds),
                    "45 min"
                )

                clock.nowSeconds += 905.0
                service.processClockTick()
                suite.assertEqual(notifier.delivered.last?.kind, .mindfulChime)
                suite.assertEqual(sound.playedCues.last, .mindfulDroplet)

                service.pauseActiveFocus()
                clock.nowSeconds += 500.0
                service.processClockTick()
                suite.assertEqual(notifier.delivered.last?.kind, .pausedTooLong)
                suite.assertEqual(sound.playedCues.last, .gentleIdleNudge)

                service.startOrResumeFocus()
                clock.nowSeconds += (2700.0 - 905.0) + 252.0
                service.processClockTick()
                suite.assertEqual(service.snapshot.phase, .overtime)
                suite.assertEqual(notifier.delivered.last?.kind, .focusTargetReached)
                suite.assertEqual(
                    TimeFormatter.formatExactClock(seconds: service.snapshot.overtimeSeconds, isOvertime: true),
                    "+04:12"
                )

                service.finishFlowAndStartBreak()
                suite.assertEqual(service.snapshot.phase, .shortBreak)
                suite.assertEqual(service.dailyRecord.completedSessions, 1)
                suite.assertEqual(service.dailyRecord.totalFocusedSeconds, 2952)

                clock.nowDate = clock.nowDate.addingTimeInterval(86_400)
                clock.nowSeconds += 305.0
                service.processClockTick()
                suite.assertEqual(service.snapshot.phase, .breakEnded)
                suite.assertEqual(service.dailyRecord.completedSessions, 0)
                suite.assertEqual(service.dailyRecord.totalFocusedSeconds, 0)
            }
        }
    }
}
