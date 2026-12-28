import Foundation
import FlotteTypes

public final class SystemClockAdapter: ServicePorts.ClockPort, Sendable {
    public init() {}

    public func currentMonotonicSeconds() -> TimeInterval {
        ProcessInfo.processInfo.systemUptime
    }

    public func currentCalendarDate() -> Date {
        Date()
    }
}
