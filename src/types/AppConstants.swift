import Foundation

public enum AppConstants {
    public static let APP_DISPLAY_NAME: String = "Flotte"
    public static let APP_BUNDLE_IDENTIFIER: String = "io.github.hoffmann371117-arch.flotte"
    public static let APP_ICON_FILE_NAME: String = "AppIcon.icns"

    public static let SECONDS_PER_MINUTE: Int = 60
    public static let SECONDS_PER_HOUR: Int = 3600

    public static let DEFAULT_FOCUS_MINUTES: Int = 25
    public static let DEEP_FOCUS_PRESET_MINUTES: Int = 45
    public static let DEFAULT_SHORT_BREAK_MINUTES: Int = 5
    public static let DEEP_SHORT_BREAK_MINUTES: Int = 10
    public static let DEFAULT_LONG_BREAK_MINUTES: Int = 15
    public static let DEFAULT_SESSIONS_PER_CYCLE: Int = 4

    public static let MIN_FOCUS_MINUTES: Int = 1
    public static let MAX_FOCUS_MINUTES: Int = 180
    public static let MIN_BREAK_MINUTES: Int = 1
    public static let MAX_BREAK_MINUTES: Int = 90
    public static let MIN_SESSIONS_PER_CYCLE: Int = 2
    public static let MAX_SESSIONS_PER_CYCLE: Int = 8

    public static let DEFAULT_MINDFUL_CHIME_MINUTES: Int = 15
    public static let MIN_MINDFUL_CHIME_MINUTES: Int = 5
    public static let MAX_MINDFUL_CHIME_MINUTES: Int = 90

    public static let DEFAULT_IDLE_REMINDER_MINUTES: Int = 8
    public static let MIN_IDLE_REMINDER_MINUTES: Int = 1
    public static let MAX_IDLE_REMINDER_MINUTES: Int = 60

    public static let MAX_INTENT_CHARACTER_COUNT: Int = 36
    public static let MINI_INTENT_DISPLAY_LIMIT: Int = 14

    public static let TIMER_TICK_INTERVAL_SECONDS: Double = 0.25
    public static let DRIFT_TOLERANCE_SECONDS: Double = 0.05
    public static let CAPSULE_DEEP_POND_PROGRESS_THRESHOLD: Double = 0.35
    public static let CAPSULE_AFTERNOON_GLOW_PROGRESS_THRESHOLD: Double = 0.75

    public static let DEFAULT_STORAGE_FOLDER_NAME: String = "flotte"
    public static let LEGACY_STORAGE_FOLDER_NAME: String = "giverny_focus"
    public static let STATE_STORAGE_FILE_NAME: String = "focus_state_v1.json"
}
