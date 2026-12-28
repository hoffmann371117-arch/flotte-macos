import Foundation
import FlotteCore
import FlotteTypes
import FlotteUtils

// SRP 例外说明：本类仅承担单一专注会话生命周期与抽象端口协调职责，保留单类内聚以避免跨对象状态割裂。
public final class FocusSessionService {
    public struct SystemDependencies {
        public let clock: ServicePorts.ClockPort
        public let storage: ServicePorts.StoragePort
        public let logger: ServicePorts.LoggerPort

        public init(
            clock: ServicePorts.ClockPort,
            storage: ServicePorts.StoragePort,
            logger: ServicePorts.LoggerPort
        ) {
            self.clock = clock
            self.storage = storage
            self.logger = logger
        }
    }

    public struct AlertDependencies {
        public let notifications: ServicePorts.NotificationPort
        public let sound: ServicePorts.SoundPort

        public init(notifications: ServicePorts.NotificationPort, sound: ServicePorts.SoundPort) {
            self.notifications = notifications
            self.sound = sound
        }
    }

    private static let MODULE_NAME = "FocusSessionService"

    private let systemDeps: SystemDependencies
    private let alertDeps: AlertDependencies
    public private(set) var configuration: SessionConfiguration
    public private(set) var snapshot: TimerStateSnapshot
    public private(set) var dailyRecord: DailyFocusRecord
    public private(set) var latestReminderBanner: ReminderEvent?
    public private(set) var lastDomainError: FocusDomainError?
    public var onStateChanged: (() -> Void)?

    public var currentCapsuleStage: CapsulePaletteStage {
        CapsuleStageResolver.resolveStage(for: snapshot)
    }

    public init(
        system: SystemDependencies,
        alerts: AlertDependencies,
        initialConfiguration: SessionConfiguration = SessionConfiguration()
    ) {
        self.systemDeps = system
        self.alertDeps = alerts
        let cleanConfig = InputSanitizer.sanitizeConfiguration(initialConfiguration)
        self.configuration = cleanConfig
        self.dailyRecord = DailyFocusRecord(
            dayKey: DateKeyFormatter.formatLocalDayKey(date: system.clock.currentCalendarDate())
        )
        self.snapshot = TimerStateSnapshot(
            targetDurationSeconds: cleanConfig.focusDurationSeconds,
            remainingSeconds: cleanConfig.focusDurationSeconds
        )
    }

    @discardableResult
    public func bootstrapFromStorage() -> Result<Void, FocusDomainError> {
        do {
            if let loaded = try systemDeps.storage.loadAppState() {
                configuration = InputSanitizer.sanitizeConfiguration(loaded.configuration)
                dailyRecord = DailyProgressTracker.synchronizeDayRollover(
                    record: loaded.dailyRecord,
                    todayKey: currentDayKey()
                )
                snapshot = TimerStateSnapshot(
                    intentText: InputSanitizer.sanitizeIntentText(loaded.lastIntentText),
                    targetDurationSeconds: configuration.focusDurationSeconds,
                    remainingSeconds: configuration.focusDurationSeconds
                )
            }
            onStateChanged?()
            return .success(())
        } catch {
            let err = FocusDomainError(
                code: "STORAGE_READ_FAILED",
                message: "未能读取本地历史记录，已使用默认专注配置启动。",
                context: ["underlying": "\(error)"]
            )
            recordDomainError(err)
            return .failure(err)
        }
    }

    public func updateIntentText(_ rawIntent: String) {
        let cleaned = InputSanitizer.sanitizeIntentText(rawIntent)
        guard snapshot.intentText != cleaned else { return }
        snapshot.intentText = cleaned
        persistCurrentAppState()
        onStateChanged?()
    }

    @discardableResult
    public func applyFocusPreset(focusMinutes: Int, shortBreakMinutes: Int) -> Result<Void, FocusDomainError> {
        if case .failure(let err) = InputSanitizer.validateFocusMinutes(focusMinutes) {
            recordDomainError(err)
            return .failure(err)
        }
        if case .failure(let err) = InputSanitizer.validateBreakMinutes(shortBreakMinutes) {
            recordDomainError(err)
            return .failure(err)
        }
        var nextConfig = configuration
        nextConfig.focusMinutes = focusMinutes
        nextConfig.shortBreakMinutes = shortBreakMinutes
        applyConfiguration(nextConfig)
        return .success(())
    }

    public func applyConfiguration(_ newConfig: SessionConfiguration) {
        configuration = InputSanitizer.sanitizeConfiguration(newConfig)
        if snapshot.phase == .idle || snapshot.phase == .breakEnded {
            snapshot.targetDurationSeconds = configuration.focusDurationSeconds
            snapshot.remainingSeconds = configuration.focusDurationSeconds
        }
        lastDomainError = nil
        persistCurrentAppState()
        onStateChanged?()
    }

    public func startOrResumeFocus() {
        let now = systemDeps.clock.currentMonotonicSeconds()
        if snapshot.phase == .paused {
            snapshot = FocusStateMachine.resumeFocus(current: snapshot, now: now)
        } else if snapshot.phase == .idle || snapshot.phase == .breakEnded || snapshot.phase.isBreakPhase {
            snapshot = FocusStateMachine.startFocus(from: snapshot, configuration: configuration, now: now)
        }
        latestReminderBanner = nil
        logInfo("专注会话启动或恢复", context: ["phase": snapshot.phase.rawValue])
        onStateChanged?()
    }

    public func pauseActiveFocus() {
        guard snapshot.phase == .focusing else { return }
        snapshot = FocusStateMachine.pauseFocus(current: snapshot, now: systemDeps.clock.currentMonotonicSeconds())
        logInfo("专注会话已暂停", context: ["remaining": "\(Int(snapshot.remainingSeconds))"])
        onStateChanged?()
    }

    public func finishFlowAndStartBreak() {
        let outcome = FocusStateMachine.completeFocusAndStartBreak(
            current: snapshot,
            configuration: configuration,
            now: systemDeps.clock.currentMonotonicSeconds()
        )
        snapshot = outcome.snapshot
        creditCompletedFocusIfNeeded(outcome.completedFocusSecondsToRecord)
        latestReminderBanner = nil
        logInfo("收尾当前专注并转入休息", context: ["phase": snapshot.phase.rawValue])
        onStateChanged?()
    }

    public func resetCurrentSession() {
        snapshot = FocusStateMachine.resetToIdle(current: snapshot, configuration: configuration)
        latestReminderBanner = nil
        logInfo("重置当前会话回待命态", context: [:])
        onStateChanged?()
    }

    public func dismissReminderBanner() {
        latestReminderBanner = nil
        onStateChanged?()
    }

    public func triggerTestReminder() {
        let testEvent = ReminderEvent(
            kind: .mindfulChime,
            title: "Flotte · 提醒已就绪",
            body: "通知中心与温和器物音已连接，愿你此刻专注平和。"
        )
        latestReminderBanner = ReminderDispatchHelper.deliverEvents(
            [testEvent],
            isSoundMuted: configuration.isSoundMuted,
            alerts: alertDeps
        )
        logInfo("触发手动测试提醒", context: [:])
        onStateChanged?()
    }

    public func processClockTick() {
        let now = systemDeps.clock.currentMonotonicSeconds()
        dailyRecord = DailyProgressTracker.synchronizeDayRollover(record: dailyRecord, todayKey: currentDayKey())
        let prev = snapshot
        let tick = FocusStateMachine.evaluateTick(current: prev, configuration: configuration, now: now)
        let eval = ReminderEvaluator.evaluateReminders(.init(
            states: .init(previous: prev, current: tick.snapshot),
            configuration: configuration,
            now: now
        ))
        snapshot = eval.updatedState
        creditCompletedFocusIfNeeded(tick.completedFocusSecondsToRecord)
        if let banner = ReminderDispatchHelper.deliverEvents(
            eval.events,
            isSoundMuted: configuration.isSoundMuted,
            alerts: alertDeps
        ) {
            latestReminderBanner = banner
            logInfo("触发专注提醒", context: ["kind": banner.kind.rawValue])
        }
        onStateChanged?()
    }

    private func creditCompletedFocusIfNeeded(_ seconds: Int) {
        guard seconds > 0 else { return }
        dailyRecord = DailyProgressTracker.recordCompletedFocus(
            record: dailyRecord,
            todayKey: currentDayKey(),
            focusedSeconds: seconds
        )
        persistCurrentAppState()
    }

    private func persistCurrentAppState() {
        do {
            try systemDeps.storage.saveAppState(PersistedAppState(
                configuration: configuration,
                dailyRecord: dailyRecord,
                lastIntentText: snapshot.intentText
            ))
        } catch {
            recordDomainError(FocusDomainError(
                code: "STORAGE_WRITE_FAILED",
                message: "保存专注进度时遇到问题，当前计时不受影响。",
                context: ["underlying": "\(error)"]
            ))
        }
    }

    private func recordDomainError(_ error: FocusDomainError) {
        lastDomainError = error
        let ctx = error.context.merging(["code": error.code]) { cur, _ in cur }
        systemDeps.logger.logEntry(.init(module: Self.MODULE_NAME, level: .error, message: error.message, context: ctx))
        onStateChanged?()
    }

    private func logInfo(_ message: String, context: [String: String]) {
        systemDeps.logger.logEntry(.init(module: Self.MODULE_NAME, level: .info, message: message, context: context))
    }

    private func currentDayKey() -> String {
        DateKeyFormatter.formatLocalDayKey(date: systemDeps.clock.currentCalendarDate())
    }
}
