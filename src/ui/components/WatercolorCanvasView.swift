import FlotteTypes
import SwiftUI

public struct WatercolorCanvasView: View {
    public let phase: FocusPhase
    public let progressRatio: Double
    public let hasActiveReminder: Bool

    public init(phase: FocusPhase, progressRatio: Double, hasActiveReminder: Bool) {
        self.phase = phase
        self.progressRatio = progressRatio
        self.hasActiveReminder = hasActiveReminder
    }

    public var body: some View {
        ZStack {
            if let nsImg = WatercolorAssetLoader.shared.loadImage(.mainWash) {
                Image(nsImage: nsImg)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 146, height: 180)
                    .saturation(saturationLevel)
                    .opacity(opacityLevel)
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(MonetThemePalette.SAGE_ACCENT.opacity(0.25))
                    .frame(width: 120, height: 158)
            }
        }
        .scaleEffect(hasActiveReminder ? 1.025 : 1.0)
        .animation(.easeInOut(duration: 0.9), value: hasActiveReminder)
        .animation(.easeInOut(duration: 0.6), value: phase)
    }

    private var saturationLevel: Double {
        switch phase {
        case .idle:
            return 0.88
        case .paused:
            return 0.72
        case .overtime:
            return 1.08
        case .focusing, .shortBreak, .longBreak, .breakEnded:
            return 0.95 + (0.08 * progressRatio)
        }
    }

    private var opacityLevel: Double {
        phase == .paused ? 0.82 : 0.98
    }
}
