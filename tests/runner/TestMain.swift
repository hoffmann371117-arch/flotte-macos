import CoreTestsModule
import E2ETestsModule
import Foundation
import ServicesTestsModule
import TestHarnessModule
import UtilsTestsModule

@main
struct TestMain {
    @MainActor static func main() {
        let harness = TestHarness()
        print("====================================================")
        print(" Flotte Test Suite (Unit + Integration + E2E)       ")
        print("====================================================")

        TimeFormatterTests.runAll(harness)
        InputSanitizerTests.runAll(harness)
        FocusStateMachineTests.runAll(harness)
        CapsuleStageResolverTests.runAll(harness)
        ReminderEvaluatorTests.runAll(harness)
        DailyProgressTrackerTests.runAll(harness)
        FocusSessionServiceTests.runAll(harness)
        FocusWorkflowE2ETests.runAll(harness)
        LanguageWorkflowTests.runAll(harness)

        print("----------------------------------------------------")
        if harness.failedMessages.isEmpty {
            print("ALL PASSED: \(harness.passedCount) test cases succeeded.")
            exit(0)
        } else {
            print("FAILED: \(harness.failedMessages.count) failure(s):")
            for msg in harness.failedMessages {
                print("  - \(msg)")
            }
            exit(1)
        }
    }
}
