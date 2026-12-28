import FlotteTypes
import SwiftUI

public struct MiniBookmarkView: View {
    @ObservedObject private var viewModel: FocusViewModel
    private var language: AppLanguage { viewModel.language }
    @State private var isHovering: Bool = false
    public let forceExpandedPreview: Bool

    public init(viewModel: FocusViewModel, forceExpandedPreview: Bool = false) {
        self.viewModel = viewModel
        self.forceExpandedPreview = forceExpandedPreview
    }

    public var body: some View {
        let showControls = isHovering || forceExpandedPreview || viewModel.snapshot.phase == .overtime

        ZStack {
            MonetThemePalette.PAPER_BACKGROUND

            dualCounterpointWatercolorLayer

            if showControls {
                expandedInteractiveContent
            } else {
                restingSilentContent
            }
        }
        .frame(
            width: MonetThemePalette.MINI_PILL_WIDTH,
            height: MonetThemePalette.MINI_PILL_HEIGHT
        )
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(MonetThemePalette.PAPER_BORDER.opacity(0.60), lineWidth: 0.6)
        )
        .shadow(color: Color.black.opacity(0.11), radius: 8, x: 0, y: 4)
        .padding(10)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.16)) {
                isHovering = hovering
            }
        }
        .contextMenu {
            Button(toggleTitle(language.minuteMode, enabled: viewModel.configuration.isMiniSilentMinuteMode)) {
                viewModel.toggleMiniSilentMode()
            }
            Button(toggleTitle(language.showIntent, enabled: viewModel.configuration.isMiniIntentVisible)) {
                viewModel.toggleMiniIntentVisibility()
            }
            Divider()
            Button(language.expand) { viewModel.expandMainWindow() }
            Button(language.hideCapsule) {
                viewModel.setMiniBookmarkVisible(false)
            }
        }
    }

    private func toggleTitle(_ title: String, enabled: Bool) -> String {
        enabled ? "✓ " + title : title
    }

    private var dualCounterpointWatercolorLayer: some View {
        let pair = WatercolorAssetLoader.dualWashAssets(for: viewModel.capsuleStage)
        return HStack(spacing: 0) {
            if let leftImg = WatercolorAssetLoader.shared.loadImage(pair.left) {
                Image(nsImage: leftImg)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: leftWashWidth, height: MonetThemePalette.MINI_PILL_HEIGHT)
                    .mask(
                        LinearGradient(
                            stops: [
                                .init(color: .black, location: 0.0),
                                .init(color: .black, location: 0.58),
                                .init(color: .clear, location: 1.0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            Spacer(minLength: 0)
            if let rightImg = WatercolorAssetLoader.shared.loadImage(pair.right) {
                Image(nsImage: rightImg)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: rightWashWidth, height: MonetThemePalette.MINI_PILL_HEIGHT)
                    .mask(
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0.0),
                                .init(color: .black.opacity(0.85), location: 0.52),
                                .init(color: .black, location: 1.0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
        }
        .animation(.easeInOut(duration: 0.55), value: viewModel.capsuleStage)
    }

    private var restingSilentContent: some View {
        HStack(spacing: 6) {
            Spacer(minLength: 12)
            Text(viewModel.miniRestingTimeText)
                .font(MonetThemePalette.timerDisplayFont(size: 17.5))
                .foregroundColor(MonetThemePalette.INK_PRIMARY)

            if !viewModel.miniIntentDisplay.isEmpty {
                Text("·")
                    .font(.system(size: 12))
                    .foregroundColor(MonetThemePalette.INK_MUTED)
                Text(viewModel.miniIntentDisplay)
                    .font(.system(size: 12, weight: .regular, design: .serif))
                    .foregroundColor(MonetThemePalette.INK_SECONDARY)
                    .lineLimit(1)
            }
            Spacer(minLength: 12)
        }
        .padding(.horizontal, 10)
    }

    private var expandedInteractiveContent: some View {
        HStack(spacing: 12) {
            Text(viewModel.primaryClockText)
                .font(MonetThemePalette.timerDisplayFont(size: 17.5))
                .foregroundColor(MonetThemePalette.INK_PRIMARY)
                .padding(.leading, 20)

            Spacer()

            HStack(spacing: 12) {
                if viewModel.snapshot.phase == .overtime {
                    Button(action: { viewModel.resetSession() }) {
                        EditorialHairlineIcon(symbol: .stopSquare, size: 12.5).padding(4)
                    }
                    .buttonStyle(.plain)
                    .help(language.reset)
                    .accessibilityLabel(language.reset)
                } else {
                    Button(action: { viewModel.togglePrimaryTransport() }) {
                        EditorialHairlineIcon(
                            symbol: viewModel.snapshot.phase == .focusing ? .pause : .play,
                            size: 12.5
                        )
                        .padding(4)
                    }
                    .buttonStyle(.plain)
                    .help(language.primaryAction(for: viewModel.snapshot.phase))
                    .accessibilityLabel(language.primaryAction(for: viewModel.snapshot.phase))
                }

                Button(action: { viewModel.finishFlowToBreak() }) {
                    EditorialHairlineIcon(symbol: .checkFinish, size: 13).padding(4)
                }
                .buttonStyle(.plain)
                .help(language.finishHelp)
                .accessibilityLabel(language.finishHelp)

                Button(action: { viewModel.expandMainWindow() }) {
                    EditorialHairlineIcon(symbol: .expandWindow, size: 12.5).padding(4)
                }
                .buttonStyle(.plain)
                .help(language.expand)
                .accessibilityLabel(language.expand)
            }
            .padding(.trailing, 16)
        }
    }

    private var leftWashWidth: CGFloat {
        if viewModel.snapshot.phase == .overtime {
            return 126
        }
        let base: CGFloat = 96
        let progressBoost = CGFloat(viewModel.snapshot.progressRatio) * 26
        return min(126, base + progressBoost)
    }

    private var rightWashWidth: CGFloat {
        viewModel.snapshot.phase == .overtime ? 96 : 82
    }
}
