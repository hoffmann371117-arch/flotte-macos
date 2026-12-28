import AppKit
import Foundation
import FlotteTypes

public final class WatercolorAssetLoader: @unchecked Sendable {
    public enum AssetKey: String, CaseIterable, Sendable {
        case appIcon = "app_icon_1024.png"
        case mainWash = "monet_main_wash.png"
        case focusPillWash = "monet_focus_pill_wash.png"
        case overtimePillWash = "monet_overtime_pill_wash.png"
        case breakPillWash = "monet_break_pill_wash.png"
        case progressWash = "monet_progress_wash.png"
        case abDawnLeft = "ab_dawn_left.png"
        case abDawnRight = "ab_dawn_right.png"
        case abPondLeft = "ab_pond_left.png"
        case abPondRight = "ab_pond_right.png"
        case abGlowLeft = "ab_glow_left.png"
        case abGlowRight = "ab_glow_right.png"
        case abOvertimeLeft = "ab_overtime_left.png"
        case abOvertimeRight = "ab_overtime_right.png"
        case abBreakLeft = "ab_break_left.png"
        case abBreakRight = "ab_break_right.png"
        case abPausedLeft = "ab_paused_left.png"
        case abPausedRight = "ab_paused_right.png"
    }

    public static func dualWashAssets(
        for stage: FlotteTypes.CapsulePaletteStage
    ) -> (left: AssetKey, right: AssetKey) {
        switch stage {
        case .dawnEntry: return (.abDawnLeft, .abDawnRight)
        case .deepPond: return (.abPondLeft, .abPondRight)
        case .afternoonGlow: return (.abGlowLeft, .abGlowRight)
        case .flowOvertime: return (.abOvertimeLeft, .abOvertimeRight)
        case .gentleBreak: return (.abBreakLeft, .abBreakRight)
        case .pausedMist: return (.abPausedLeft, .abPausedRight)
        }
    }

    public static let shared = WatercolorAssetLoader()

    private var imageCache: [AssetKey: NSImage] = [:]
    private let lock = NSLock()

    private init() {}

    // PERF: 首次访问后驻留内存缓存，避免 4Hz UI 刷新时重复解码 PNG 贴图
    public func loadImage(_ key: AssetKey) -> NSImage? {
        lock.lock()
        if let cached = imageCache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let resolvedURL = resolveResourceURL(fileName: key.rawValue),
              let image = NSImage(contentsOf: resolvedURL) else {
            return nil
        }
        lock.lock()
        imageCache[key] = image
        lock.unlock()
        return image
    }

    private func resolveResourceURL(fileName: String) -> URL? {
        if let bundled = Bundle.main.resourceURL?.appendingPathComponent(fileName),
           FileManager.default.fileExists(atPath: bundled.path) {
            return bundled
        }
        let execDir = URL(fileURLWithPath: CommandLine.arguments.first ?? "")
            .deletingLastPathComponent()
        let siblingResources = execDir
            .appendingPathComponent("../Resources/\(fileName)")
            .standardizedFileURL
        if FileManager.default.fileExists(atPath: siblingResources.path) {
            return siblingResources
        }
        let workspaceFallback = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("src/resources/\(fileName)")
        if FileManager.default.fileExists(atPath: workspaceFallback.path) {
            return workspaceFallback
        }
        return nil
    }
}
