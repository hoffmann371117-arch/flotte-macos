import Foundation

public struct PersistedAppState: Codable, Equatable, Sendable {
    public var configuration: SessionConfiguration
    public var dailyRecord: DailyFocusRecord
    public var lastIntentText: String

    public init(
        configuration: SessionConfiguration,
        dailyRecord: DailyFocusRecord,
        lastIntentText: String = ""
    ) {
        self.configuration = configuration
        self.dailyRecord = dailyRecord
        self.lastIntentText = lastIntentText
    }
}
