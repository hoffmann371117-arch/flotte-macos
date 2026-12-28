import Foundation

public enum LanguagePreference: String, CaseIterable, Sendable {
    case system
    case simplifiedChinese = "zh-Hans"
    case english = "en"

    /// Respect ordered language preferences, independently of the user's region.
    public func resolve(_ preferredLanguages: [String]) -> AppLanguage {
        switch self {
        case .simplifiedChinese: return .simplifiedChinese
        case .english: return .english
        case .system:
            for identifier in preferredLanguages {
                switch Locale.Language(identifier: identifier).languageCode?.identifier {
                case "zh": return .simplifiedChinese
                case "en": return .english
                default: continue
                }
            }
            return .english
        }
    }
}
