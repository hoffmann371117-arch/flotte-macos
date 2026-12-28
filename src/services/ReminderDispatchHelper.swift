import FlotteTypes

public enum ReminderDispatchHelper {
    public static func deliverEvents(
        _ events: [ReminderEvent],
        isSoundMuted: Bool,
        alerts: FocusSessionService.AlertDependencies
    ) -> ReminderEvent? {
        var latest: ReminderEvent?
        for event in events {
            latest = event
            alerts.notifications.deliverNotification(event)
            if !isSoundMuted {
                alerts.sound.playCue(soundCue(for: event.kind))
            }
        }
        return latest
    }

    public static func soundCue(for kind: ReminderEvent.Kind) -> ServicePorts.SoundCue {
        switch kind {
        case .focusTargetReached, .breakFinished:
            return .phaseCompleted
        case .mindfulChime:
            return .mindfulDroplet
        case .pausedTooLong, .breakIdleTooLong:
            return .gentleIdleNudge
        }
    }
}
