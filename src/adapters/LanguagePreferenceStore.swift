import Foundation
import FlotteTypes

/// The override belongs to this app, independently of the session's saved state.
public final class LanguagePreferenceStore: ServicePorts.LanguagePort {
    public static let KEY = "FlotteLanguagePreference"
    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var preferredLanguages: [String] { Locale.preferredLanguages }

    public var preference: LanguagePreference {
        get {
            defaults.string(forKey: Self.KEY).flatMap(LanguagePreference.init(rawValue:)) ?? .system
        }
        set {
            if newValue == .system {
                defaults.removeObject(forKey: Self.KEY)
            } else {
                defaults.set(newValue.rawValue, forKey: Self.KEY)
            }
        }
    }
}
