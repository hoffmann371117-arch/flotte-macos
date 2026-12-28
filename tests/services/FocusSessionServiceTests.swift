import Foundation
import FlotteAdapters
import FlotteServices
import FlotteTypes
import TestHarnessModule

public enum FocusSessionServiceTests {
    public final class MockClock: ServicePorts.ClockPort, @unchecked Sendable {
        public var nowSeconds: TimeInterval = 100.0
        public var nowDate: Date = Date(timeIntervalSince1970: 1_798_340_000)
        public init() {}
        public func currentMonotonicSeconds() -> TimeInterval { nowSeconds }
        public func currentCalendarDate() -> Date { nowDate }
    }

    public final class InMemoryStorage: ServicePorts.StoragePort, @unchecked Sendable {
        public var stored: PersistedAppState?
        public var shouldFailRead: Bool = false
        public init() {}
        public func loadAppState() throws -> PersistedAppState? {
            if shouldFailRead { throw NSError(domain: "MockStorage", code: 1) }
            return stored
        }
        public func saveAppState(_ state: PersistedAppState) throws { stored = state }
    }

    public final class SpyNotifier: ServicePorts.NotificationPort, @unchecked Sendable {
        public var delivered: [ReminderEvent] = []
        public init() {}
        public func deliverNotification(_ event: ReminderEvent) { delivered.append(event) }
    }

    public final class SpySound: ServicePorts.SoundPort, @unchecked Sendable {
        public var playedCues: [ServicePorts.SoundCue] = []
        public init() {}
        public func playCue(_ cue: ServicePorts.SoundCue) { playedCues.append(cue) }
    }

    public final class SilentLogger: ServicePorts.LoggerPort, @unchecked Sendable {
        public var events: [ServicePorts.LogEvent] = []
        public init() {}
        public func logEntry(_ event: ServicePorts.LogEvent) { events.append(event) }
    }

    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("FocusSessionServiceTests") { suite in
            suite.runCase("testConvertStorageFailureToDomainErrorWhenBootstrapFails") {
                let storage = InMemoryStorage()
                storage.shouldFailRead = true
                let service = FocusSessionService(
                    system: .init(clock: MockClock(), storage: storage, logger: SilentLogger()),
                    alerts: .init(notifications: SpyNotifier(), sound: SpySound())
                )
                let result = service.bootstrapFromStorage()
                if case .failure(let err) = result {
                    suite.assertEqual(err.code, "STORAGE_READ_FAILED")
                } else {
                    suite.assertTrue(false, "Expected STORAGE_READ_FAILED")
                }
                suite.assertEqual(service.lastDomainError?.code, "STORAGE_READ_FAILED")
            }

            suite.runCase("testSuppressAudioCueWhenSoundIsMuted") {
                let clock = MockClock()
                let notifier = SpyNotifier()
                let sound = SpySound()
                let service = FocusSessionService(
                    system: .init(clock: clock, storage: InMemoryStorage(), logger: SilentLogger()),
                    alerts: .init(notifications: notifier, sound: sound),
                    initialConfiguration: SessionConfiguration(focusMinutes: 25, isSoundMuted: true)
                )
                service.startOrResumeFocus()
                clock.nowSeconds += 1505.0
                service.processClockTick()
                suite.assertEqual(service.snapshot.phase, .overtime)
                suite.assertEqual(notifier.delivered.count, 1)
                suite.assertEqual(sound.playedCues.count, 0)
            }

            suite.runCase("testPersistAndReloadJsonStateViaFileAdapter") {
                let tempDir = FileManager.default.temporaryDirectory
                    .appendingPathComponent("flotte_test_\(UUID().uuidString)")
                defer { try? FileManager.default.removeItem(at: tempDir) }

                let logger = SilentLogger()
                let fileAdapter = JsonFileStorageAdapter(storageDirectoryURL: tempDir, logger: logger)
                let clock = MockClock()
                let serviceA = FocusSessionService(
                    system: .init(clock: clock, storage: fileAdapter, logger: logger),
                    alerts: .init(notifications: SpyNotifier(), sound: SpySound())
                )
                serviceA.updateIntentText("  数学分析 第四章  ")
                serviceA.startOrResumeFocus()
                clock.nowSeconds += 1600.0
                serviceA.processClockTick()
                serviceA.finishFlowAndStartBreak()

                let serviceB = FocusSessionService(
                    system: .init(clock: clock, storage: fileAdapter, logger: logger),
                    alerts: .init(notifications: SpyNotifier(), sound: SpySound())
                )
                if case .failure(let err) = serviceB.bootstrapFromStorage() {
                    suite.assertTrue(false, "Unexpected bootstrap error: \(err.code)")
                }
                suite.assertEqual(serviceB.snapshot.intentText, "数学分析 第四章")
                suite.assertEqual(serviceB.dailyRecord.completedSessions, 1)
                suite.assertEqual(serviceB.dailyRecord.totalFocusedSeconds, 1600)
            }

            suite.runCase("testExposeExplicitIcnsFileAndFlotteBundleIdentifier") {
                suite.assertEqual(AppConstants.APP_DISPLAY_NAME, "Flotte")
                suite.assertEqual(AppConstants.APP_ICON_FILE_NAME, "AppIcon.icns")
                suite.assertEqual(AppConstants.APP_BUNDLE_IDENTIFIER, "io.github.hoffmann371117-arch.flotte")
                suite.assertEqual(AppConstants.DEFAULT_STORAGE_FOLDER_NAME, "flotte")
            }

            suite.runCase("testMigrateLegacyStorageStateAutomaticallyWhenNewFolderEmpty") {
                let root = FileManager.default.temporaryDirectory
                    .appendingPathComponent("flotte_mig_\(UUID().uuidString)")
                let legacyDir = root.appendingPathComponent("giverny_focus")
                let flotteDir = root.appendingPathComponent("flotte")
                defer { try? FileManager.default.removeItem(at: root) }

                let logger = SilentLogger()
                let legacyAdapter = JsonFileStorageAdapter(storageDirectoryURL: legacyDir, logger: logger)
                let savedState = PersistedAppState(
                    configuration: SessionConfiguration(focusMinutes: 45),
                    dailyRecord: DailyFocusRecord(dayKey: "2026-12-28", completedSessions: 2, totalFocusedSeconds: 5400),
                    lastIntentText: "解析几何"
                )
                try legacyAdapter.saveAppState(savedState)

                let newAdapter = JsonFileStorageAdapter(
                    storageDirectoryURL: flotteDir,
                    logger: logger,
                    legacyDirectoryURL: legacyDir
                )
                let migrated = try newAdapter.loadAppState()
                suite.assertEqual(migrated?.lastIntentText, "解析几何")
                suite.assertEqual(migrated?.configuration.focusMinutes, 45)
            }

            suite.runCase("testDeliverImmediateVerificationReminderWithoutMutatingTimerPhase") {
                let clock = MockClock()
                let notifier = SpyNotifier()
                let sound = SpySound()
                let service = FocusSessionService(
                    system: .init(clock: clock, storage: InMemoryStorage(), logger: SilentLogger()),
                    alerts: .init(notifications: notifier, sound: sound)
                )
                service.triggerTestReminder()
                suite.assertEqual(service.snapshot.phase, .idle)
                suite.assertEqual(notifier.delivered.count, 1)
                suite.assertEqual(sound.playedCues.last, .mindfulDroplet)
            }
        }
    }
}
