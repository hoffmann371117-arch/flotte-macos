import Foundation

public enum ServicePorts {
    public enum LogLevel: String, Equatable, Sendable {
        case debug = "DEBUG"
        case info = "INFO"
        case warn = "WARN"
        case error = "ERROR"
    }

    public struct LogEvent: Equatable, Sendable {
        public let module: String
        public let level: LogLevel
        public let message: String
        public let context: [String: String]

        public init(
            module: String,
            level: LogLevel,
            message: String,
            context: [String: String] = [:]
        ) {
            self.module = module
            self.level = level
            self.message = message
            self.context = context
        }
    }

    public enum SoundCue: String, Equatable, Sendable {
        case phaseCompleted
        case mindfulDroplet
        case gentleIdleNudge
    }

    public protocol LanguagePort: AnyObject {
        var preference: LanguagePreference { get set }
        var preferredLanguages: [String] { get }
    }

    public protocol LoggerPort: Sendable {
        func logEntry(_ event: LogEvent)
    }

    public protocol ClockPort: Sendable {
        func currentMonotonicSeconds() -> TimeInterval
        func currentCalendarDate() -> Date
    }

    public protocol StoragePort: Sendable {
        func loadAppState() throws -> PersistedAppState?
        func saveAppState(_ state: PersistedAppState) throws
    }

    public protocol NotificationPort: Sendable {
        func deliverNotification(_ event: ReminderEvent)
    }

    public protocol SoundPort: Sendable {
        func playCue(_ cue: SoundCue)
    }
}

public extension ServicePorts.LanguagePort {
    var language: AppLanguage { preference.resolve(preferredLanguages) }
}
