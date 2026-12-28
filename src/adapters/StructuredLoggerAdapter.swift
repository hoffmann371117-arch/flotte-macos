import Foundation
import FlotteTypes

public final class StructuredLoggerAdapter: ServicePorts.LoggerPort, @unchecked Sendable {
    private let minimumRank: Int
    private let lock = NSLock()

    public init(minimumLevel: ServicePorts.LogLevel = .info) {
        self.minimumRank = Self.rank(for: minimumLevel)
    }

    public func logEntry(_ event: ServicePorts.LogEvent) {
        guard Self.rank(for: event.level) >= minimumRank else { return }
        let sortedPairs = event.context
            .sorted { $0.key < $1.key }
            .map { "\"\($0.key)\": \"\($0.value)\"" }
            .joined(separator: ", ")
        let formatted = "[\(event.module)][\(event.level.rawValue)] \(event.message) | context: {\(sortedPairs)}\n"
        lock.lock()
        defer { lock.unlock() }
        if let data = formatted.data(using: .utf8) {
            FileHandle.standardError.write(data)
        }
    }

    private static func rank(for level: ServicePorts.LogLevel) -> Int {
        switch level {
        case .debug: return 0
        case .info: return 1
        case .warn: return 2
        case .error: return 3
        }
    }
}
