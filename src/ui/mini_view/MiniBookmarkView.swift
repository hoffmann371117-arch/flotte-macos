import FlotteTypes
import SwiftUI

public struct MiniBookmarkView: View {
    @ObservedObject private var viewModel: FocusViewModel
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
            Button(viewModel.configuration.isMiniSilentMinuteMode
                   ? "✓ 静默分钟模式（防焦虑 T1）"
                   : "切换为静默分钟模式（T1）") {
                viewModel.toggleMiniSilentMode()
            }
            Button(viewModel.configuration.isMiniIntentVisible
                   ? "✓ 显示专注意图（I2）"
                   : "显示专注意图（I2）") {
                viewModel.toggleMiniIntentVisibility()
            }
            Divider()
            Button("展开主界面") { viewModel.expandMainWindow() }
            Button("隐藏桌面浮窗（仅留菜单栏 M3）") {
                viewModel.setMiniBookmarkVisible(false)
            }
        }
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
                    .help("结束并回待命态")
                } else {
                    Button(action: { viewModel.togglePrimaryTransport() }) {
                        EditorialHairlineIcon(
                            symbol: viewModel.snapshot.phase == .focusing ? .pause : .play,
                            size: 12.5
                        )
                        .padding(4)
                    }
                    .buttonStyle(.plain)
                    .help(viewModel.snapshot.phase == .focusing ? "暂停" : "开始/继续")
                }

                Button(action: { viewModel.finishFlowToBreak() }) {
                    EditorialHairlineIcon(symbol: .checkFinish, size: 13).padding(4)
                }
                .buttonStyle(.plain)
                .help("收尾并转入休息")

                Button(action: { viewModel.expandMainWindow() }) {
                    EditorialHairlineIcon(symbol: .expandWindow, size: 12.5).padding(4)
                }
                .buttonStyle(.plain)
                .help("展开回主界面")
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
