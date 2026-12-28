import Foundation

public struct ReminderEvent: Equatable, Sendable {
    public enum Kind: String, Equatable, Sendable {
        case focusTargetReached
        case breakFinished
        case mindfulChime
        case pausedTooLong
        case breakIdleTooLong
    }

    public let kind: Kind
    public let title: String
    public let body: String

    public init(kind: Kind, title: String, body: String) {
        self.kind = kind
        self.title = title
        self.body = body
    }
}
