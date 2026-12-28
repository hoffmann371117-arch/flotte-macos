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
            return .overtime
        }
        if prev == .focusing && curr.isBreakPhase {
            return .focusCompleted
        }
        if prev.isBreakPhase && curr == .breakEnded {
            return .breakFinished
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
        return .mindfulChime(intent: state.intentText)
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
            return .pausedTooLong
        }
        if state.phase == .breakEnded, let endedAt = state.breakEndedAt, (now - endedAt) >= threshold {
            state.hasSentIdleReminderInCurrentWait = true
            return .breakIdleTooLong
        }
        return nil
    }
}
