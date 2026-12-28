import Foundation
import FlotteTypes
import FlotteUtils

public enum FocusStateMachine {
    public struct TransitionOutcome: Equatable, Sendable {
        public let snapshot: TimerStateSnapshot
        public let completedFocusSecondsToRecord: Int

        public init(snapshot: TimerStateSnapshot, completedFocusSecondsToRecord: Int = 0) {
            self.snapshot = snapshot
            self.completedFocusSecondsToRecord = completedFocusSecondsToRecord
        }
    }

    public static func startFocus(
        from current: TimerStateSnapshot,
        configuration: SessionConfiguration,
        now: TimeInterval
    ) -> TimerStateSnapshot {
        let normalizedCycleCount = current.completedInCycle >= configuration.sessionsPerCycle
            ? 0
            : current.completedInCycle
        let targetSeconds = configuration.focusDurationSeconds
        return TimerStateSnapshot(
            phase: .focusing,
            intentText: InputSanitizer.sanitizeIntentText(current.intentText),
            completedInCycle: normalizedCycleCount,
            phaseStartedAt: now,
            targetDurationSeconds: targetSeconds,
            accumulatedPausedSeconds: 0,
            pauseStartedAt: nil,
            breakEndedAt: nil,
            remainingSeconds: targetSeconds,
            overtimeSeconds: 0,
            lastMindfulChimeStep: 0,
            hasSentIdleReminderInCurrentWait: false
        )
    }

    public static func pauseFocus(current: TimerStateSnapshot, now: TimeInterval) -> TimerStateSnapshot {
        guard current.phase == .focusing else { return current }
        let refreshed = evaluateFocusProgress(current: current, isOvertimeAllowed: true, now: now)
        var paused = refreshed
        paused.phase = .paused
        paused.pauseStartedAt = now
        paused.hasSentIdleReminderInCurrentWait = false
        return paused
    }

    public static func resumeFocus(current: TimerStateSnapshot, now: TimeInterval) -> TimerStateSnapshot {
        guard current.phase == .paused, let pausedAt = current.pauseStartedAt else { return current }
        var resumed = current
        resumed.phase = .focusing
        resumed.accumulatedPausedSeconds += max(0, now - pausedAt)
        resumed.pauseStartedAt = nil
        resumed.hasSentIdleReminderInCurrentWait = false
        return resumed
    }

    // PERF: 高频脉冲（4Hz）调用的纯函数路径，仅做标量时间戳差值运算，零堆内存分配与零 I/O
    public static func evaluateTick(
        current: TimerStateSnapshot,
        configuration: SessionConfiguration,
        now: TimeInterval
    ) -> TransitionOutcome {
        switch current.phase {
        case .focusing, .overtime:
            return evaluateActiveFocusTick(current: current, configuration: configuration, now: now)
        case .shortBreak, .longBreak:
            return TransitionOutcome(snapshot: evaluateBreakTick(current: current, now: now))
        case .idle, .paused, .breakEnded:
            return TransitionOutcome(snapshot: current)
        }
    }

    public static func completeFocusAndStartBreak(
        current: TimerStateSnapshot,
        configuration: SessionConfiguration,
        now: TimeInterval
    ) -> TransitionOutcome {
        guard current.phase == .overtime || current.phase == .focusing else {
            return TransitionOutcome(snapshot: current)
        }
        let synced = evaluateFocusProgress(
            current: current,
            isOvertimeAllowed: configuration.isFlowOvertimeEnabled,
            now: now
        )
        let elapsedSeconds = Int(round(
            (synced.targetDurationSeconds - synced.remainingSeconds) + synced.overtimeSeconds
        ))
        let nextCycleCount = synced.completedInCycle + 1
        let isLongBreak = nextCycleCount >= configuration.sessionsPerCycle
        let breakDuration = isLongBreak
            ? configuration.longBreakDurationSeconds
            : configuration.shortBreakDurationSeconds
        let breakSnapshot = TimerStateSnapshot(
            phase: isLongBreak ? .longBreak : .shortBreak,
            intentText: synced.intentText,
            completedInCycle: nextCycleCount,
            phaseStartedAt: now,
            targetDurationSeconds: breakDuration,
            accumulatedPausedSeconds: 0,
            pauseStartedAt: nil,
            breakEndedAt: nil,
            remainingSeconds: breakDuration,
            overtimeSeconds: 0,
            lastMindfulChimeStep: 0,
            hasSentIdleReminderInCurrentWait: false
        )
        return TransitionOutcome(snapshot: breakSnapshot, completedFocusSecondsToRecord: max(0, elapsedSeconds))
    }

    public static func resetToIdle(
        current: TimerStateSnapshot,
        configuration: SessionConfiguration
    ) -> TimerStateSnapshot {
        let cycleCount = current.completedInCycle >= configuration.sessionsPerCycle
            ? 0
            : current.completedInCycle
        return TimerStateSnapshot(
            phase: .idle,
            intentText: current.intentText,
            completedInCycle: cycleCount,
            targetDurationSeconds: configuration.focusDurationSeconds,
            remainingSeconds: configuration.focusDurationSeconds
        )
    }

    private static func evaluateActiveFocusTick(
        current: TimerStateSnapshot,
        configuration: SessionConfiguration,
        now: TimeInterval
    ) -> TransitionOutcome {
        let updated = evaluateFocusProgress(
            current: current,
            isOvertimeAllowed: configuration.isFlowOvertimeEnabled,
            now: now
        )
        if !configuration.isFlowOvertimeEnabled && updated.remainingSeconds <= 0 {
            return completeFocusAndStartBreak(current: current, configuration: configuration, now: now)
        }
        return TransitionOutcome(snapshot: updated)
    }

    private static func evaluateFocusProgress(
        current: TimerStateSnapshot,
        isOvertimeAllowed: Bool,
        now: TimeInterval
    ) -> TimerStateSnapshot {
        guard let startedAt = current.phaseStartedAt else { return current }
        let elapsed = max(0, now - startedAt - current.accumulatedPausedSeconds)
        var updated = current
        if elapsed < current.targetDurationSeconds {
            updated.phase = .focusing
            updated.remainingSeconds = current.targetDurationSeconds - elapsed
            updated.overtimeSeconds = 0
        } else {
            updated.remainingSeconds = 0
            updated.overtimeSeconds = isOvertimeAllowed ? (elapsed - current.targetDurationSeconds) : 0
            if isOvertimeAllowed {
                updated.phase = .overtime
            }
        }
        return updated
    }

    private static func evaluateBreakTick(current: TimerStateSnapshot, now: TimeInterval) -> TimerStateSnapshot {
        guard let startedAt = current.phaseStartedAt else { return current }
        let elapsed = max(0, now - startedAt - current.accumulatedPausedSeconds)
        var updated = current
        if elapsed < current.targetDurationSeconds {
            updated.remainingSeconds = current.targetDurationSeconds - elapsed
        } else {
            updated.phase = .breakEnded
            updated.remainingSeconds = 0
            updated.breakEndedAt = startedAt + current.targetDurationSeconds + current.accumulatedPausedSeconds
            updated.hasSentIdleReminderInCurrentWait = false
        }
        return updated
    }
}
