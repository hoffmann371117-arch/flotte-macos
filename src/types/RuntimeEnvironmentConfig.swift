import Foundation

public struct RuntimeEnvironmentConfig: Equatable, Sendable {
    public let defaultConfiguration: SessionConfiguration
    public let storageFolderName: String
    public let logLevel: ServicePorts.LogLevel

    public init(
        defaultConfiguration: SessionConfiguration,
        storageFolderName: String,
        logLevel: ServicePorts.LogLevel
    ) {
        self.defaultConfiguration = defaultConfiguration
        self.storageFolderName = storageFolderName
        self.logLevel = logLevel
    }
}
