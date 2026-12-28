import AppKit
import SwiftUI

@MainActor
public final class FloatingMiniPanelController {
    private var panel: NSPanel?
    private let viewModel: FocusViewModel

    public init(viewModel: FocusViewModel) {
        self.viewModel = viewModel
    }

    public func showPanel() {
        if panel == nil {
            createPanel()
        }
        panel?.orderFrontRegardless()
    }

    public func hidePanel() {
        panel?.orderOut(nil)
    }

    private func createPanel() {
        let totalWidth = MonetThemePalette.MINI_PILL_WIDTH + 20
        let totalHeight = MonetThemePalette.MINI_PILL_HEIGHT + 20
        let origin = defaultBottomRightOrigin(width: totalWidth, height: totalHeight)

        let floatingPanel = NSPanel(
            contentRect: NSRect(x: origin.x, y: origin.y, width: totalWidth, height: totalHeight),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        floatingPanel.isOpaque = false
        floatingPanel.backgroundColor = .clear
        floatingPanel.hasShadow = false
        floatingPanel.level = .floating
        floatingPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        floatingPanel.isMovableByWindowBackground = true
        floatingPanel.hidesOnDeactivate = false

        let hostingView = NSHostingView(rootView: MiniBookmarkView(viewModel: viewModel))
        hostingView.frame = NSRect(x: 0, y: 0, width: totalWidth, height: totalHeight)
        floatingPanel.contentView = hostingView
        self.panel = floatingPanel
    }

    private func defaultBottomRightOrigin(width: CGFloat, height: CGFloat) -> CGPoint {
        guard let visibleFrame = NSScreen.main?.visibleFrame else {
            return CGPoint(x: 960, y: 80)
        }
        let marginX: CGFloat = 24
        let marginY: CGFloat = 28
        return CGPoint(
            x: visibleFrame.maxX - width - marginX,
            y: visibleFrame.minY + marginY
        )
    }
}
