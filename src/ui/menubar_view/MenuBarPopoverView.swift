import FlotteTypes
import SwiftUI

public struct MenuBarPopoverView: View {
    @ObservedObject private var viewModel: FocusViewModel

    public init(viewModel: FocusViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            watercolorProgressBar

            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.primaryClockText)
                        .font(MonetThemePalette.timerDisplayFont(size: 26))
                        .foregroundColor(MonetThemePalette.INK_PRIMARY)

                    if !viewModel.snapshot.intentText.isEmpty {
                        Text(viewModel.snapshot.intentText)
                            .font(.system(size: 11.5, weight: .regular, design: .serif))
                            .foregroundColor(MonetThemePalette.INK_SECONDARY)
                            .lineLimit(1)
                    }
                }

                Spacer()

                HStack(spacing: 12) {
                    Button(action: { viewModel.togglePrimaryTransport() }) {
                        EditorialHairlineIcon(
                            symbol: viewModel.snapshot.phase == .focusing ? .pause : .play,
                            size: 14
                        )
                        .padding(5)
                    }
                    .buttonStyle(.plain)

                    if viewModel.snapshot.phase == .focusing || viewModel.snapshot.phase == .overtime {
                        Button(action: { viewModel.finishFlowToBreak() }) {
                            EditorialHairlineIcon(symbol: .checkFinish, size: 14)
                                .padding(5)
                        }
                        .buttonStyle(.plain)
                    }

                    Button(action: { viewModel.resetSession() }) {
                        EditorialHairlineIcon(symbol: .stopSquare, size: 13.5)
                            .padding(5)
                    }
                    .buttonStyle(.plain)
                }
            }

            Divider().overlay(MonetThemePalette.HAIRLINE_RULE.opacity(0.7))

            HStack {
                Button(viewModel.isMiniWindowVisible ? "浮窗: 开" : "浮窗: 关") {
                    viewModel.setMiniBookmarkVisible(!viewModel.isMiniWindowVisible)
                }
                .buttonStyle(.plain)

                Text("·").foregroundColor(MonetThemePalette.INK_MUTED)

                Button("主窗口") {
                    viewModel.expandMainWindow()
                }
                .buttonStyle(.plain)

                Spacer()

                Text(viewModel.dailySummaryText)
                    .monospacedDigit()
                    .foregroundColor(MonetThemePalette.INK_MUTED)

                Text("·").foregroundColor(MonetThemePalette.INK_MUTED)

                Button("退出") {
                    viewModel.quitApplication()
                }
                .buttonStyle(.plain)
            }
            .font(.system(size: 11, weight: .regular))
            .foregroundColor(MonetThemePalette.INK_SECONDARY)
        }
        .padding(16)
        .frame(width: MonetThemePalette.POPOVER_WIDTH)
        .background(MonetThemePalette.PAPER_BACKGROUND)
    }

    private var watercolorProgressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(MonetThemePalette.PAPER_TRACK)

                let fillRatio = max(0.16, viewModel.snapshot.progressRatio)
                let fillWidth = geo.size.width * CGFloat(
                    viewModel.snapshot.phase == .idle ? 0.22 : fillRatio
                )
                let assetKey: WatercolorAssetLoader.AssetKey =
                    viewModel.snapshot.phase == .overtime ? .overtimePillWash : .progressWash

                if let wash = WatercolorAssetLoader.shared.loadImage(assetKey) {
                    Image(nsImage: wash)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: fillWidth, height: 15)
                        .mask(
                            LinearGradient(
                                stops: [
                                    .init(color: .black, location: 0.0),
                                    .init(color: .black, location: 0.78),
                                    .init(color: .clear, location: 1.0)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        }
        .frame(height: 15)
    }
}
