import Combine
import Foundation
import FlotteServices
import FlotteTypes
import FlotteUtils

@MainActor
public final class FocusViewModel: ObservableObject {
    public struct WindowCallbacks {
        public var onShowMainWindow: () -> Void
        public var onCollapseMainToMini: () -> Void
        public var onSetMiniVisible: (Bool) -> Void
        public var onQuitApplication: () -> Void

        public init(
            onShowMainWindow: @escaping () -> Void = {},
            onCollapseMainToMini: @escaping () -> Void = {},
            onSetMiniVisible: @escaping (Bool) -> Void = { _ in },
            onQuitApplication: @escaping () -> Void = {}
        ) {
            self.onShowMainWindow = onShowMainWindow
            self.onCollapseMainToMini = onCollapseMainToMini
            self.onSetMiniVisible = onSetMiniVisible
            self.onQuitApplication = onQuitApplication
        }
    }

    @Published private var pendingIntent: String?
    @Published public private(set) var snapshot: TimerStateSnapshot
    @Published public private(set) var capsuleStage: CapsulePaletteStage
    @Published public private(set) var configuration: SessionConfiguration
    @Published public private(set) var dailyRecord: DailyFocusRecord
    @Published public private(set) var activeBanner: ReminderEvent?
    @Published public private(set) var language: AppLanguage
    private let languages: ServicePorts.LanguagePort
    public var userFacingError: String? { service.lastDomainError.map(language.errorMessage) }
    @Published public var isMiniWindowVisible: Bool = true
    @Published public var isSettingsPresented: Bool = false

    private let service: FocusSessionService
    public var windowCallbacks = WindowCallbacks()

    /// One language source is shared across the three views and the notification adapter.
    public init(service: FocusSessionService, languages: ServicePorts.LanguagePort) {
        self.languages = languages
        self.language = languages.language
        self.service = service
        self.snapshot = service.snapshot
        self.capsuleStage = service.currentCapsuleStage
        self.configuration = service.configuration
        self.dailyRecord = service.dailyRecord
        self.activeBanner = service.latestReminderBanner

        service.onStateChanged = { [weak self] in
            Task { @MainActor [weak self] in
                self?.syncFromService()
            }
        }
    }

    public func syncFromService() {
        snapshot = service.snapshot
        capsuleStage = service.currentCapsuleStage
        configuration = service.configuration
        dailyRecord = service.dailyRecord
        activeBanner = service.latestReminderBanner
    }

    public var languagePreference: LanguagePreference {
        get { languages.preference }
        set {
            languages.preference = newValue
            language = languages.language
        }
    }

    public func refreshLanguage() {
        let current = languages.language
        if current != language { language = current }
    }

    public var primaryClockText: String {
        if snapshot.phase == .overtime {
            return TimeFormatter.formatExactClock(seconds: snapshot.overtimeSeconds, isOvertime: true)
        }
        return TimeFormatter.formatExactClock(seconds: snapshot.remainingSeconds)
    }

    public var miniRestingTimeText: String {
        if snapshot.phase == .overtime || !configuration.isMiniSilentMinuteMode {
            return primaryClockText
        }
        let silent = TimeFormatter.formatSilentMinutes(remainingSeconds: snapshot.remainingSeconds)
        return snapshot.phase.isBreakPhase ? language.breakTime(silent) : silent
    }

    public var menuBarTitleText: String {
        if snapshot.phase == .idle {
            return "\(configuration.focusMinutes)m"
        }
        return primaryClockText
    }

    public var miniIntentDisplay: String {
        guard configuration.isMiniIntentVisible else { return "" }
        return TimeFormatter.truncateIntentForMini(snapshot.intentText)
    }

    public var dailySummaryText: String {
        let formattedTime = TimeFormatter.formatDailyDuration(totalSeconds: dailyRecord.totalFocusedSeconds)
        return "\(dailyRecord.completedSessions) · \(formattedTime)"
    }

    public var phaseStatusLabel: String { language.status(for: snapshot.phase) }

    public func togglePrimaryTransport() {
        switch snapshot.phase {
        case .focusing:
            service.pauseActiveFocus()
        case .overtime:
            service.finishFlowAndStartBreak()
        case .idle, .paused, .breakEnded, .shortBreak, .longBreak:
            service.startOrResumeFocus()
        }
        syncFromService()
    }

    public func finishFlowToBreak() {
        service.finishFlowAndStartBreak()
        syncFromService()
    }

    public func resetSession() {
        service.resetCurrentSession()
        syncFromService()
    }

    public func selectPreset(focusMinutes: Int, shortBreakMinutes: Int) {
        _ = service.applyFocusPreset(focusMinutes: focusMinutes, shortBreakMinutes: shortBreakMinutes)
        syncFromService()
    }

    /// Preserve in-progress spaces in the editor while the service stores only the normalized task.
    public var intentDraft: String {
        get { pendingIntent ?? snapshot.intentText }
        set {
            let draft = String(newValue.prefix(AppConstants.MAX_INTENT_CHARACTER_COUNT))
            pendingIntent = draft
            service.updateIntentText(draft)
            syncFromService()
        }
    }

    public func endIntentEditing() { pendingIntent = nil }

    public func applyUpdatedConfiguration(_ updated: SessionConfiguration) {
        service.applyConfiguration(updated)
        syncFromService()
    }

    public func toggleMiniSilentMode() {
        var next = configuration
        next.isMiniSilentMinuteMode.toggle()
        applyUpdatedConfiguration(next)
    }

    public func toggleMiniIntentVisibility() {
        var next = configuration
        next.isMiniIntentVisible.toggle()
        applyUpdatedConfiguration(next)
    }

    public func dismissBanner() {
        service.dismissReminderBanner()
        syncFromService()
    }

    public func sendVerificationReminder() {
        service.triggerTestReminder()
        syncFromService()
    }

    public func collapseToMiniBookmark() {
        isMiniWindowVisible = true
        windowCallbacks.onCollapseMainToMini()
    }

    public func expandMainWindow() {
        windowCallbacks.onShowMainWindow()
    }

    public func setMiniBookmarkVisible(_ visible: Bool) {
        isMiniWindowVisible = visible
        windowCallbacks.onSetMiniVisible(visible)
    }

    public func quitApplication() {
        windowCallbacks.onQuitApplication()
    }
}
