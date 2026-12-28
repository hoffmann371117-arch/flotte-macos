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

    @Published public private(set) var snapshot: TimerStateSnapshot
    @Published public private(set) var capsuleStage: CapsulePaletteStage
    @Published public private(set) var configuration: SessionConfiguration
    @Published public private(set) var dailyRecord: DailyFocusRecord
    @Published public private(set) var activeBanner: ReminderEvent?
    @Published public private(set) var userFacingError: String?
    @Published public var isMiniWindowVisible: Bool = true
    @Published public var isSettingsPresented: Bool = false

    private let service: FocusSessionService
    public var windowCallbacks = WindowCallbacks()

    public init(service: FocusSessionService) {
        self.service = service
        self.snapshot = service.snapshot
        self.capsuleStage = service.currentCapsuleStage
        self.configuration = service.configuration
        self.dailyRecord = service.dailyRecord
        self.activeBanner = service.latestReminderBanner
        self.userFacingError = service.lastDomainError?.message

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
        userFacingError = service.lastDomainError?.message
    }

    public var primaryClockText: String {
        if snapshot.phase == .overtime {
            return TimeFormatter.formatExactClock(seconds: snapshot.overtimeSeconds, isOvertime: true)
        }
        return TimeFormatter.formatExactClock(seconds: snapshot.remainingSeconds)
    }

    public var miniRestingTimeText: String {
        if snapshot.phase == .overtime {
            return primaryClockText
        }
        if !configuration.isMiniSilentMinuteMode {
            return primaryClockText
        }
        let silent = TimeFormatter.formatSilentMinutes(remainingSeconds: snapshot.remainingSeconds)
        if snapshot.phase.isBreakPhase {
            return "休 \(silent)"
        }
        return silent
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

    public var phaseStatusLabel: String {
        switch snapshot.phase {
        case .idle: return ""
        case .focusing: return ""
        case .paused: return "已暂停"
        case .overtime: return "心流顺延中"
        case .shortBreak: return "短休舒展"
        case .longBreak: return "长休远眺"
        case .breakEnded: return "休息已满，随时启程"
        }
    }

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

    public func updateIntent(_ text: String) {
        service.updateIntentText(text)
        syncFromService()
    }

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
