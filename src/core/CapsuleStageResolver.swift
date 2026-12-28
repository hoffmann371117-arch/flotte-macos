import Foundation
import FlotteTypes

public enum CapsuleStageResolver {
    public static func resolveStage(for snapshot: TimerStateSnapshot) -> CapsulePaletteStage {
        switch snapshot.phase {
        case .paused:
            return .pausedMist
        case .overtime:
            return .flowOvertime
        case .shortBreak, .longBreak, .breakEnded:
            return .gentleBreak
        case .idle:
            return .dawnEntry
        case .focusing:
            return resolveFocusingStage(progressRatio: snapshot.progressRatio)
        }
    }

    private static func resolveFocusingStage(progressRatio: Double) -> CapsulePaletteStage {
        if progressRatio >= AppConstants.CAPSULE_AFTERNOON_GLOW_PROGRESS_THRESHOLD {
            return .afternoonGlow
        }
        if progressRatio >= AppConstants.CAPSULE_DEEP_POND_PROGRESS_THRESHOLD {
            return .deepPond
        }
        return .dawnEntry
    }
}
