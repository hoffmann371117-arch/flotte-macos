import FlotteTypes
import Foundation

public final class JsonFileStorageAdapter: ServicePorts.StoragePort, @unchecked Sendable {
    private static let MODULE_NAME = "JsonFileStorageAdapter"

    private let fileURL: URL
    private let legacyFileURL: URL?
    private let logger: ServicePorts.LoggerPort
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(
        storageDirectoryURL: URL,
        logger: ServicePorts.LoggerPort,
        legacyDirectoryURL: URL? = nil
    ) {
        self.fileURL = storageDirectoryURL.appendingPathComponent(AppConstants.STATE_STORAGE_FILE_NAME)
        self.legacyFileURL = legacyDirectoryURL?.appendingPathComponent(AppConstants.STATE_STORAGE_FILE_NAME)
        self.logger = logger
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = enc
        self.decoder = JSONDecoder()
    }

    public static func defaultStorageDirectory(folderName: String) -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent(folderName, isDirectory: true)
    }

    public func loadAppState() throws -> PersistedAppState? {
        migrateLegacyStateIfNeeded()
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        do {
            let rawData = try Data(contentsOf: fileURL)
            return try decoder.decode(PersistedAppState.self, from: rawData)
        } catch {
            logger.logEntry(ServicePorts.LogEvent(
                module: Self.MODULE_NAME,
                level: .error,
                message: "读取本地 JSON 状态文件失败",
                context: ["path": fileURL.lastPathComponent, "error": "\(error)"]
            ))
            throw error
        }
    }

    // PERF: 仅在配置更新或单轮专注收尾时执行一次原子写入，高频计时脉冲期间零磁盘 I/O
    public func saveAppState(_ state: PersistedAppState) throws {
        let dirURL = fileURL.deletingLastPathComponent()
        do {
            if !FileManager.default.fileExists(atPath: dirURL.path) {
                try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
            }
            let encoded = try encoder.encode(state)
            try encoded.write(to: fileURL, options: .atomic)
        } catch {
            logger.logEntry(ServicePorts.LogEvent(
                module: Self.MODULE_NAME,
                level: .error,
                message: "写入本地 JSON 状态文件失败",
                context: ["path": fileURL.lastPathComponent, "error": "\(error)"]
            ))
            throw error
        }
    }

    private func migrateLegacyStateIfNeeded() {
        guard !FileManager.default.fileExists(atPath: fileURL.path),
              let legacyURL = legacyFileURL,
              FileManager.default.fileExists(atPath: legacyURL.path) else {
            return
        }
        let targetDir = fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: targetDir, withIntermediateDirectories: true)
        try? FileManager.default.copyItem(at: legacyURL, to: fileURL)
    }
}
