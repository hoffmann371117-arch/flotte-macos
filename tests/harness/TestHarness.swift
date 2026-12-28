import Foundation

public final class TestHarness {
    public private(set) var passedCount: Int = 0
    public private(set) var failedMessages: [String] = []
    private var currentSuiteName: String = ""

    public init() {}

    public func runSuite(_ suiteName: String, _ block: (TestHarness) -> Void) {
        currentSuiteName = suiteName
        print("▸ Suite: \(suiteName)")
        block(self)
    }

    public func runCase(_ testName: String, _ block: () throws -> Void) {
        let beforeFailures = failedMessages.count
        do {
            try block()
        } catch {
            failedMessages.append("[\(currentSuiteName)] \(testName) threw unexpected error: \(error)")
        }
        if failedMessages.count == beforeFailures {
            passedCount += 1
            print("  ✓ \(testName)")
        } else {
            print("  ✗ \(testName)")
        }
    }

    public func assertEqual<T: Equatable>(_ actual: T, _ expected: T, _ label: String = "") {
        if actual != expected {
            failedMessages.append("[\(currentSuiteName)] \(label) expected \(expected), got \(actual)")
        }
    }

    public func assertTrue(_ condition: Bool, _ label: String = "") {
        if !condition {
            failedMessages.append("[\(currentSuiteName)] \(label) expected true, got false")
        }
    }

    public func assertApproxEqual(_ actual: Double, _ expected: Double, tolerance: Double) {
        if abs(actual - expected) > tolerance {
            failedMessages.append(
                "[\(currentSuiteName)] expected \(expected) ± \(tolerance), got \(actual)"
            )
        }
    }
}
