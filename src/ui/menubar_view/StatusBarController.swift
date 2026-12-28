import AppKit
import Combine
import SwiftUI

@MainActor
public final class StatusBarController: NSObject {
    private let statusItem: NSStatusItem
    private let popover: NSPopover
    private let viewModel: FocusViewModel
    private var cancellable: AnyCancellable?
    private let dropletImage: NSImage

    public init(viewModel: FocusViewModel) {
        self.viewModel = viewModel
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.popover = NSPopover()
        self.dropletImage = Self.buildWatercolorDropletImage()
        super.init()

        configurePopover()
        configureStatusButton()
        bindUpdates()
    }

    private func configurePopover() {
        popover.behavior = .transient
        popover.animates = true
        popover.contentSize = NSSize(
            width: MonetThemePalette.POPOVER_WIDTH,
            height: MonetThemePalette.POPOVER_HEIGHT
        )
        popover.contentViewController = NSHostingController(
            rootView: MenuBarPopoverView(viewModel: viewModel)
        )
    }

    private func configureStatusButton() {
        guard let button = statusItem.button else { return }
        button.image = dropletImage
        button.imagePosition = .imageLeading
        button.font = NSFont.monospacedDigitSystemFont(ofSize: 12.5, weight: .regular)
        button.target = self
        button.action = #selector(handleStatusBarClick(_:))
        refreshStatusTitle()
    }

    private func bindUpdates() {
        cancellable = viewModel.$snapshot
            .combineLatest(viewModel.$configuration)
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _ in
                self?.refreshStatusTitle()
            }
    }

    private func refreshStatusTitle() {
        statusItem.button?.title = " " + viewModel.menuBarTitleText
    }

    @objc private func handleStatusBarClick(_ sender: AnyObject?) {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }

    public static func buildWatercolorDropletImage() -> NSImage {
        let size = NSSize(width: 13, height: 15)
        let sourceWash = WatercolorAssetLoader.shared.loadImage(.mainWash)
        let img = NSImage(size: size, flipped: false) { _ in
            let path = NSBezierPath()
            path.move(to: NSPoint(x: 6.5, y: 14.0))
            path.curve(
                to: NSPoint(x: 1.4, y: 5.6),
                controlPoint1: NSPoint(x: 3.4, y: 10.6),
                controlPoint2: NSPoint(x: 1.4, y: 8.0)
            )
            path.curve(
                to: NSPoint(x: 6.5, y: 1.0),
                controlPoint1: NSPoint(x: 1.4, y: 2.7),
                controlPoint2: NSPoint(x: 3.7, y: 1.0)
            )
            path.curve(
                to: NSPoint(x: 11.6, y: 5.6),
                controlPoint1: NSPoint(x: 9.3, y: 1.0),
                controlPoint2: NSPoint(x: 11.6, y: 2.7)
            )
            path.curve(
                to: NSPoint(x: 6.5, y: 14.0),
                controlPoint1: NSPoint(x: 11.6, y: 8.0),
                controlPoint2: NSPoint(x: 9.6, y: 10.6)
            )
            path.close()

            NSGraphicsContext.saveGraphicsState()
            path.addClip()
            if let wash = sourceWash {
                let srcRect = NSRect(
                    x: wash.size.width * 0.16,
                    y: wash.size.height * 0.10,
                    width: wash.size.width * 0.68,
                    height: wash.size.height * 0.80
                )
                wash.draw(
                    in: NSRect(x: 0, y: 0, width: size.width, height: size.height),
                    from: srcRect,
                    operation: .copy,
                    fraction: 1.0
                )
            } else {
                MonetThemePalette.SAGE_DROPLET_NS.setFill()
                path.fill()
            }
            NSGraphicsContext.restoreGraphicsState()

            NSColor(srgbRed: 0.28, green: 0.34, blue: 0.36, alpha: 0.32).setStroke()
            path.lineWidth = 0.55
            path.stroke()
            return true
        }
        img.isTemplate = false
        return img
    }
}
