import Foundation

public enum FocusPhase: String, Codable, Equatable, Sendable {
    case idle
    case focusing
    case paused
    case overtime
    case shortBreak
    case longBreak
    case breakEnded

    public var isBreakPhase: Bool {
        self == .shortBreak || self == .longBreak
    }

    public var isRunningTimer: Bool {
        self == .focusing || self == .overtime || self == .shortBreak || self == .longBreak
    }
}
