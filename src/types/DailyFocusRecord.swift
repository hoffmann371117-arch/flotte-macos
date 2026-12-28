import Foundation

public struct DailyFocusRecord: Codable, Equatable, Sendable {
    public var dayKey: String
    public var completedSessions: Int
    public var totalFocusedSeconds: Int

    public init(dayKey: String, completedSessions: Int = 0, totalFocusedSeconds: Int = 0) {
        self.dayKey = dayKey
        self.completedSessions = completedSessions
        self.totalFocusedSeconds = totalFocusedSeconds
    }
}
