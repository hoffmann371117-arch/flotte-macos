import AppKit
import Foundation
import FlotteAdapters
import FlotteServices
import FlotteTypes
import FlotteUI
import SwiftUI

@MainActor
public enum SnapshotPreviewExporter {
    private final class PreviewClock: ServicePorts.ClockPort, @unchecked Sendable {
        var nowSeconds: TimeInterval = 1000.0
        func currentMonotonicSeconds() -> TimeInterval { nowSeconds }
        func currentCalendarDate() -> Date { Date() }
    }

    private final class NoopStorage: ServicePorts.StoragePort, Sendable {
        let presetState: PersistedAppState?
        init(presetState: PersistedAppState? = nil) { self.presetState = presetState }
        func loadAppState() throws -> PersistedAppState? { presetState }
        func saveAppState(_ state: PersistedAppState) throws {}
    }

    private final class NoopNotifier: ServicePorts.NotificationPort, Sendable {
        func deliverNotification(_ event: ReminderEvent) {}
    }

    private final class NoopSound: ServicePorts.SoundPort, Sendable {
        func playCue(_ cue: ServicePorts.SoundCue) {}
    }

    public static func exportSnapshots(to outputDirPath: String) throws {
        let outDir = URL(fileURLWithPath: outputDirPath, isDirectory: true)
        try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

        let pillSize = CGSize(
            width: MonetThemePalette.MINI_PILL_WIDTH + 20,
            height: MonetThemePalette.MINI_PILL_HEIGHT + 20
        )

        let dawnVM = buildFocusStageViewModel(elapsedSeconds: 60.0)
        try renderView(
            MiniBookmarkView(viewModel: dawnVM),
            size: pillSize,
            to: outDir.appendingPathComponent("live_ab_stage1_dawn.png")
        )

        let pondVM = buildFocusStageViewModel(elapsedSeconds: 780.0)
        try renderView(
            MiniBookmarkView(viewModel: pondVM),
            size: pillSize,
            to: outDir.appendingPathComponent("live_ab_stage2_pond.png")
        )

        let glowVM = buildFocusStageViewModel(elapsedSeconds: 1320.0)
        try renderView(
            MiniBookmarkView(viewModel: glowVM),
            size: pillSize,
            to: outDir.appendingPathComponent("live_ab_stage3_glow.png")
        )

        let overtimeVM = buildFocusStageViewModel(elapsedSeconds: 1500.0 + 252.0)
        try renderView(
            MiniBookmarkView(viewModel: overtimeVM, forceExpandedPreview: true),
            size: pillSize,
            to: outDir.appendingPathComponent("live_ab_stage4_overtime.png")
        )

        try exportMenuBarDropletPreview(to: outDir.appendingPathComponent("live_menubar_droplet.png"))
    }

    private static func buildFocusStageViewModel(elapsedSeconds: TimeInterval) -> FocusViewModel {
        let clock = PreviewClock()
        let logger = StructuredLoggerAdapter(minimumLevel: .error)
        let service = FocusSessionService(
            system: .init(clock: clock, storage: NoopStorage(), logger: logger),
            alerts: .init(notifications: NoopNotifier(), sound: NoopSound())
        )
        let languages = LanguagePreferenceStore()
        service.updateIntentText(languages.language.text("数学分析 · 第四章", "Finish my poem"))
        service.startOrResumeFocus()
        clock.nowSeconds += elapsedSeconds
        service.processClockTick()
        let vm = FocusViewModel(service: service, languages: languages)
        vm.syncFromService()
        return vm
    }

    private static func exportMenuBarDropletPreview(to url: URL) throws {
        let droplet = StatusBarController.buildWatercolorDropletImage()
        let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: 78,
            pixelsHigh: 90,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        )!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        droplet.draw(in: NSRect(x: 13, y: 15, width: 52, height: 60))
        NSGraphicsContext.restoreGraphicsState()
        if let png = rep.representation(using: .png, properties: [:]) {
            try png.write(to: url)
        }
    }

    private static func renderView<V: View>(_ view: V, size: CGSize, to fileURL: URL) throws {
        let hosting = NSHostingView(rootView: view)
        hosting.frame = NSRect(origin: .zero, size: size)
        hosting.layoutSubtreeIfNeeded()
        guard let bitmap = hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds) else {
            throw FocusDomainError(code: "RENDER_FAILED", message: "无法创建位图缓冲")
        }
        hosting.cacheDisplay(in: hosting.bounds, to: bitmap)
        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            throw FocusDomainError(code: "PNG_ENCODE_FAILED", message: "无法编码预览 PNG")
        }
        try png.write(to: fileURL)
    }
}
