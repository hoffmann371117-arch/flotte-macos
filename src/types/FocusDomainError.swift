import Foundation

public struct FocusDomainError: Error, Equatable, Sendable {
    public let code: String
    public let message: String
    public let context: [String: String]

    public init(code: String, message: String, context: [String: String] = [:]) {
        self.code = code
        self.message = message
        self.context = context
    }
}
