import FlotteTypes
import FlotteUtils
import Foundation

public enum EnvironmentConfigLoader {
    public static func loadConfiguration(
        envFileURL: URL? = URL(fileURLWithPath: ".env.local"),
        processEnv: [String: String] = ProcessInfo.processInfo.environment
    ) -> RuntimeEnvironmentConfig {
        let fileValues = parseDotEnvFile(at: envFileURL)
        let merged = fileValues.merging(processEnv) { _, processVal in processVal }

        var sessionConfig = SessionConfiguration()
        if let focus = parseInt(merged["FLOTTE_DEFAULT_FOCUS_MINUTES"]) {
            sessionConfig.focusMinutes = focus
        }
        if let shortBreak = parseInt(merged["FLOTTE_DEFAULT_SHORT_BREAK_MINUTES"]) {
            sessionConfig.shortBreakMinutes = shortBreak
        }
        if let longBreak = parseInt(merged["FLOTTE_DEFAULT_LONG_BREAK_MINUTES"]) {
            sessionConfig.longBreakMinutes = longBreak
        }
        if let cycle = parseInt(merged["FLOTTE_SESSIONS_PER_CYCLE"]) {
            sessionConfig.sessionsPerCycle = cycle
        }
        if let chime = parseInt(merged["FLOTTE_MINDFUL_CHIME_MINUTES"]) {
            sessionConfig.mindfulChimeIntervalMinutes = chime
        }
        if let idle = parseInt(merged["FLOTTE_IDLE_REMINDER_MINUTES"]) {
            sessionConfig.idleReminderThresholdMinutes = idle
        }
        return RuntimeEnvironmentConfig(
            defaultConfiguration: InputSanitizer.sanitizeConfiguration(sessionConfig),
            storageFolderName: sanitizeFolderName(merged["FLOTTE_STORAGE_FOLDER_NAME"]),
            logLevel: parseLogLevel(merged["FLOTTE_LOG_LEVEL"])
        )
    }

    private static func parseDotEnvFile(at url: URL?) -> [String: String] {
        guard let url = url,
              FileManager.default.fileExists(atPath: url.path),
              let content = try? String(contentsOf: url, encoding: .utf8) else {
            return [:]
        }
        var result: [String: String] = [:]
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, !trimmed.hasPrefix("#"),
                  let eqIndex = trimmed.firstIndex(of: "=") else {
                continue
            }
            let key = String(trimmed[..<eqIndex]).trimmingCharacters(in: .whitespaces)
            let val = String(trimmed[trimmed.index(after: eqIndex)...]).trimmingCharacters(in: .whitespaces)
            if !key.isEmpty { result[key] = val }
        }
        return result
    }

    private static func parseInt(_ raw: String?) -> Int? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
        return Int(trimmed)
    }

    private static func sanitizeFolderName(_ raw: String?) -> String {
        guard let raw = raw else { return AppConstants.DEFAULT_STORAGE_FOLDER_NAME }
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_"))
        let cleaned = String(String.UnicodeScalarView(raw.unicodeScalars.filter { allowed.contains($0) }))
        return cleaned.isEmpty ? AppConstants.DEFAULT_STORAGE_FOLDER_NAME : cleaned
    }

    private static func parseLogLevel(_ raw: String?) -> ServicePorts.LogLevel {
        guard let upper = raw?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
              let level = ServicePorts.LogLevel(rawValue: upper) else {
            return .info
        }
        return level
    }
}
