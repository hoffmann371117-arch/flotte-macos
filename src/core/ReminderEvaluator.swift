import Foundation
import FlotteTypes

public enum ReminderEvaluator {
    public struct StateTransitionPair: Equatable, Sendable {
        public let previous: TimerStateSnapshot
        public let current: TimerStateSnapshot

        public init(previous: TimerStateSnapshot, current: TimerStateSnapshot) {
            self.previous = previous
            self.current = current
        }
    }

    public struct EvaluationInput: Equatable, Sendable {
        public let states: StateTransitionPair
        public let configuration: SessionConfiguration
        public let now: TimeInterval

        public init(
            states: StateTransitionPair,
            configuration: SessionConfiguration,
            now: TimeInterval
        ) {
            self.states = states
            self.configuration = configuration
            self.now = now
        }
    }

    public struct EvaluationResult: Equatable, Sendable {
        public let updatedState: TimerStateSnapshot
        public let events: [ReminderEvent]

        public init(updatedState: TimerStateSnapshot, events: [ReminderEvent]) {
            self.updatedState = updatedState
            self.events = events
        }
    }

    public static func evaluateReminders(_ input: EvaluationInput) -> EvaluationResult {
        var workingState = input.states.current
        var emittedEvents: [ReminderEvent] = []

        if let transitionEvent = detectPhaseTransitionEvent(input) {
            emittedEvents.append(transitionEvent)
        }
        if let chimeEvent = detectMindfulChimeEvent(state: &workingState, config: input.configuration) {
            emittedEvents.append(chimeEvent)
        }
        if let idleEvent = detectIdleReminderEvent(
            state: &workingState,
            config: input.configuration,
            now: input.now
        ) {
            emittedEvents.append(idleEvent)
        }
        return EvaluationResult(updatedState: workingState, events: emittedEvents)
    }

    private static func detectPhaseTransitionEvent(_ input: EvaluationInput) -> ReminderEvent? {
        guard input.configuration.isPhaseTransitionReminderEnabled else { return nil }
        let prev = input.states.previous.phase
        let curr = input.states.current.phase

        if prev == .focusing && curr == .overtime {
            return ReminderEvent(
                kind: .focusTargetReached,
                title: "本轮专注已满额",
                body: "已顺滑转入心流顺延计时；手头推演告一段落时，点「收尾休息」即可。"
            )
        }
        if prev == .focusing && curr.isBreakPhase {
            return ReminderEvent(
                kind: .focusTargetReached,
                title: "这一程专注走完了",
                body: "起身喝口水、看看远处，让思绪舒展一会儿吧。"
            )
        }
        if prev.isBreakPhase && curr == .breakEnded {
            return ReminderEvent(
                kind: .breakFinished,
                title: "休息时间结束",
                body: "气息已平复，准备好时随时接上刚才的思绪。"
            )
        }
        return nil
    }

    private static func detectMindfulChimeEvent(
        state: inout TimerStateSnapshot,
        config: SessionConfiguration
    ) -> ReminderEvent? {
        guard config.isMindfulChimeEnabled,
              state.phase == .focusing,
              state.remainingSeconds > 30 else {
            return nil
        }
        let interval = config.mindfulChimeIntervalSeconds
        guard interval > 0 else { return nil }
        let elapsed = max(0, state.targetDurationSeconds - state.remainingSeconds)
        let currentStep = Int(floor(elapsed / interval))
        guard currentStep > state.lastMindfulChimeStep else { return nil }

        state.lastMindfulChimeStep = currentStep
        let bodyText = state.intentText.isEmpty
            ? "仍在专注节律中，保持平稳呼吸。"
            : "仍在「\(state.intentText)」的专注场中。"
        return ReminderEvent(kind: .mindfulChime, title: "专注觉察轻叩", body: bodyText)
    }

    private static func detectIdleReminderEvent(
        state: inout TimerStateSnapshot,
        config: SessionConfiguration,
        now: TimeInterval
    ) -> ReminderEvent? {
        guard config.isIdleReminderEnabled, !state.hasSentIdleReminderInCurrentWait else {
            return nil
        }
        let threshold = config.idleReminderThresholdSeconds
        if state.phase == .paused, let pausedAt = state.pauseStartedAt, (now - pausedAt) >= threshold {
            state.hasSentIdleReminderInCurrentWait = true
            return ReminderEvent(
                kind: .pausedTooLong,
                title: "专注仍在暂停中",
                body: "已暂停一阵子了，要继续刚才的节奏，还是先重置歇息？"
            )
        }
        if state.phase == .breakEnded, let endedAt = state.breakEndedAt, (now - endedAt) >= threshold {
            state.hasSentIdleReminderInCurrentWait = true
            return ReminderEvent(
                kind: .breakIdleTooLong,
                title: "休息已结束一阵子",
                body: "要开启下一轮专注，还是今天先收工休息？"
            )
        }
        return nil
    }
}
