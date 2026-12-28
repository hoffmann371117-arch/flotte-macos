import Foundation
import FlotteAdapters
import FlotteServices
import FlotteTypes
import FlotteUI
import ServicesTestsModule
import TestHarnessModule

@MainActor
public enum LanguageWorkflowTests {
    public static func runAll(_ harness: TestHarness) {
        harness.runSuite("LanguageWorkflowTests") { suite in
            suite.runCase("testChooseFirstSupportedLanguageWhenPreferencesUseRegionAndScriptTags") {
                let system = LanguagePreference.system
                suite.assertEqual(system.resolve(["ja-JP", "zh-Hant-TW", "en"]), .simplifiedChinese)
                suite.assertEqual(system.resolve(["en_GB", "zh-CN"]), .english)
                suite.assertEqual(system.resolve(["zh-Hans-CN"]), .simplifiedChinese)
                suite.assertEqual(system.resolve(["fr", "de"]), .english)
                suite.assertEqual(system.resolve([]), .english)
            }
            suite.runCase("testRestorePreferenceWhenRestartingAndIgnoreInvalidStoredValue") {
                try testPersistence(suite)
            }
            suite.runCase("testKeepSessionAndRelocalizeBannerWhenChangingLanguage") {
                try testSwitch(suite)
            }
            suite.runCase("testPreserveWordBoundariesWhenTypingEnglishOneCharacterAtATime") {
                let vm = makeViewModel()
                for character in "Finish my poem" {
                    vm.intentDraft.append(character)
                    vm.syncFromService()
                }
                suite.assertEqual(vm.miniIntentDisplay, "Finish my poem")
                vm.intentDraft += "  "
                suite.assertEqual(vm.intentDraft, "Finish my poem  ")
                suite.assertEqual(vm.snapshot.intentText, "Finish my poem")
                vm.endIntentEditing()
                suite.assertEqual(vm.intentDraft, "Finish my poem")
                vm.intentDraft = String(repeating: "文", count: 40)
                suite.assertEqual(vm.intentDraft.count, AppConstants.MAX_INTENT_CHARACTER_COUNT)
            }
            suite.runCase("testLocalizeEveryReminderWhenSwitchingWithUserText") {
                testMessages(suite)
            }
        }
    }

    private static func makeViewModel() -> FocusViewModel {
        let service = FocusSessionService(
            system: .init(clock: FocusSessionServiceTests.MockClock(), storage: FocusSessionServiceTests.InMemoryStorage(),
                          logger: FocusSessionServiceTests.SilentLogger()),
            alerts: .init(notifications: FocusSessionServiceTests.SpyNotifier(), sound: FocusSessionServiceTests.SpySound())
        )
        return FocusViewModel(service: service, languages: MockLanguages())
    }

    private static func testPersistence(_ suite: TestHarness) throws {
        let name = "flotte.languages.\(UUID().uuidString)"
        let defaults = try makeDefaults(name)
        defer { defaults.removePersistentDomain(forName: name) }
        let adapter = LanguagePreferenceStore(defaults: defaults)
        suite.assertEqual(adapter.preference, .system)
        adapter.preference = .simplifiedChinese
        let restarted = LanguagePreferenceStore(defaults: try makeDefaults(name))
        suite.assertEqual(restarted.preference.resolve(["en-US"]), .simplifiedChinese)
        restarted.preference = .english
        suite.assertEqual(adapter.preference.resolve(["zh"]), .english)
        defaults.set("unknown", forKey: LanguagePreferenceStore.KEY)
        suite.assertEqual(adapter.preference, .system)
        adapter.preference = .system
        suite.assertTrue(defaults.object(forKey: LanguagePreferenceStore.KEY) == nil)
    }

    private static func makeDefaults(_ name: String) throws -> UserDefaults {
        guard let defaults = UserDefaults(suiteName: name) else { throw CocoaError(.fileWriteUnknown) }
        return defaults
    }

    private final class MockLanguages: ServicePorts.LanguagePort {
        var preference = LanguagePreference.system
        var preferredLanguages = ["zh-Hans"]
    }

    private static func testSwitch(_ suite: TestHarness) throws {
        let clock = FocusSessionServiceTests.MockClock()
        let storage = FocusSessionServiceTests.InMemoryStorage()
        let notifier = FocusSessionServiceTests.SpyNotifier()
        let service = FocusSessionService(
            system: .init(clock: clock, storage: storage, logger: FocusSessionServiceTests.SilentLogger()),
            alerts: .init(notifications: notifier, sound: FocusSessionServiceTests.SpySound())
        )
        let languages = MockLanguages()
        let vm = FocusViewModel(service: service, languages: languages)
        vm.intentDraft = "Finish my poem"
        vm.endIntentEditing()
        vm.togglePrimaryTransport()
        clock.nowSeconds += 905
        service.processClockTick()
        vm.syncFromService()
        let state = vm.snapshot
        let stored = storage.stored
        suite.assertEqual(vm.language, .simplifiedChinese)
        suite.assertTrue(vm.activeBanner?.localized(in: vm.language).title == "专注觉察轻叩")
        vm.languagePreference = .english
        vm.refreshLanguage()
        suite.assertEqual(vm.language, .english)
        suite.assertEqual(vm.activeBanner?.localized(in: vm.language).title, "Focus check-in")
        suite.assertEqual(vm.snapshot, state)
        suite.assertEqual(storage.stored, stored)
        suite.assertEqual(notifier.delivered.count, 1)
        vm.languagePreference = .system
        suite.assertEqual(vm.language, .simplifiedChinese)
        languages.preferredLanguages = ["en-US"]
        vm.refreshLanguage()
        suite.assertEqual(vm.language, .english)
        vm.togglePrimaryTransport()
        suite.assertEqual(vm.phaseStatusLabel, "Paused")
        vm.languagePreference = .simplifiedChinese
        suite.assertEqual(vm.phaseStatusLabel, "已暂停")
        suite.assertEqual(vm.miniIntentDisplay, "Finish my poem")
    }

    private static func testMessages(_ suite: TestHarness) {
        let intent = "100% %@ 复习"
        let reminders: [ReminderEvent] = [
            .overtime, .focusCompleted, .breakFinished, .mindfulChime(intent: ""),
            .mindfulChime(intent: intent), .pausedTooLong, .breakIdleTooLong, .verification
        ]
        for event in reminders {
            let english = event.localized(in: .english)
            let chinese = event.localized(in: .simplifiedChinese)
            suite.assertTrue(!english.title.isEmpty && english.title != chinese.title)
            suite.assertTrue(!english.body.isEmpty && english.body != chinese.body)
        }
        for language in AppLanguage.allCases {
            let message = ReminderEvent.mindfulChime(intent: intent).localized(in: language)
            suite.assertTrue(message.body.contains(intent))
        }
    }
}
