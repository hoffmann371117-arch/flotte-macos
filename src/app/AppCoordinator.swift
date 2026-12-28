import AppKit
import FlotteAdapters
import FlotteServices
import FlotteTypes
import FlotteUI
import Foundation
import SwiftUI

@MainActor
public final class AppCoordinator: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var mainWindow: NSWindow?
    private var miniPanelController: FloatingMiniPanelController?
    private var statusBarController: StatusBarController?
    private var tickTimer: DispatchSourceTimer?
    private var sessionService: FocusSessionService?
    private var viewModel: FocusViewModel?

    public func applicationDidFinishLaunching(_ notification: Notification) {
        let runtimeConfig = EnvironmentConfigLoader.loadConfiguration()
        let logger = StructuredLoggerAdapter(minimumLevel: runtimeConfig.logLevel)
        let storageDir = JsonFileStorageAdapter.defaultStorageDirectory(
            folderName: runtimeConfig.storageFolderName
        )
        let legacyDir = JsonFileStorageAdapter.defaultStorageDirectory(
            folderName: AppConstants.LEGACY_STORAGE_FOLDER_NAME
        )
        let languages = LanguagePreferenceStore()
        let service = FocusSessionService(
            system: .init(
                clock: SystemClockAdapter(),
                storage: JsonFileStorageAdapter(
                    storageDirectoryURL: storageDir,
                    logger: logger,
                    legacyDirectoryURL: legacyDir
                ),
                logger: logger
            ),
            alerts: .init(
                notifications: SystemNotificationAdapter(logger: logger, languages: languages),
                sound: AcousticSoundAdapter(logger: logger)
            ),
            initialConfiguration: runtimeConfig.defaultConfiguration
        )
        _ = service.bootstrapFromStorage()

        let vm = FocusViewModel(service: service, languages: languages)
        self.sessionService = service
        self.viewModel = vm

        NotificationCenter.default.addObserver(
            self, selector: #selector(refreshLanguage(_:)),
            name: NSLocale.currentLocaleDidChangeNotification, object: nil
        )
        setupMainWindow(with: vm)
        setupAuxiliarySurfaces(with: vm)
        wireWindowCallbacks(for: vm)
        startHeartbeatTimer(for: service)

        if Bundle.main.bundleURL.pathExtension != "app",
           let iconImage = WatercolorAssetLoader.shared.loadImage(.appIcon) {
            NSApp.applicationIconImage = iconImage
        }
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func refreshLanguage(_ notification: Notification) {
        viewModel?.refreshLanguage()
    }

    public func applicationDidBecomeActive(_ notification: Notification) {
        refreshLanguage(notification)
    }

    public func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        miniPanelController?.showPanel()
        viewModel?.isMiniWindowVisible = true
        return false
    }

    public func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            showMainWindow()
        }
        return true
    }

    private func setupMainWindow(with vm: FocusViewModel) {
        let rect = NSRect(
            x: 0,
            y: 0,
            width: MonetThemePalette.MAIN_WINDOW_WIDTH,
            height: MonetThemePalette.MAIN_WINDOW_HEIGHT
        )
        let window = NSWindow(
            contentRect: rect,
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = AppConstants.APP_DISPLAY_NAME
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.backgroundColor = NSColor(srgbRed: 0.963, green: 0.949, blue: 0.915, alpha: 1.0)
        window.delegate = self
        window.contentView = NSHostingView(rootView: MainFocusView(viewModel: vm))
        window.center()
        window.makeKeyAndOrderFront(nil)
        self.mainWindow = window
    }

    private func setupAuxiliarySurfaces(with vm: FocusViewModel) {
        let mini = FloatingMiniPanelController(viewModel: vm)
        mini.showPanel()
        self.miniPanelController = mini
        self.statusBarController = StatusBarController(viewModel: vm)
    }

    private func wireWindowCallbacks(for vm: FocusViewModel) {
        vm.windowCallbacks = FocusViewModel.WindowCallbacks(
            onShowMainWindow: { [weak self] in self?.showMainWindow() },
            onCollapseMainToMini: { [weak self] in
                self?.mainWindow?.orderOut(nil)
                self?.miniPanelController?.showPanel()
            },
            onSetMiniVisible: { [weak self] visible in
                if visible {
                    self?.miniPanelController?.showPanel()
                } else {
                    self?.miniPanelController?.hidePanel()
                }
            },
            onQuitApplication: { NSApp.terminate(nil) }
        )
    }

    private func showMainWindow() {
        mainWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func startHeartbeatTimer(for service: FocusSessionService) {
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(
            deadline: .now() + AppConstants.TIMER_TICK_INTERVAL_SECONDS,
            repeating: AppConstants.TIMER_TICK_INTERVAL_SECONDS
        )
        timer.setEventHandler {
            service.processClockTick()
        }
        timer.resume()
        self.tickTimer = timer
    }
}
