import Foundation

/// The two available translations. A system preference is resolved before rendering.
public enum AppLanguage: String, CaseIterable, Sendable {
    case simplifiedChinese = "zh-Hans"
    case english = "en"

    /// Keep both translations together and interpolate user text as plain Swift strings.
    public func text(_ chinese: String, _ english: String) -> String {
        self == .simplifiedChinese ? chinese : english
    }
}
