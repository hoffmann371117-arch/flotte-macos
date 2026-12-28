import Foundation
import FlotteTypes
import UserNotifications

public final class SystemNotificationAdapter: NSObject, ServicePorts.NotificationPort,
    UNUserNotificationCenterDelegate, @unchecked Sendable
{
    private static let MODULE_NAME = "SystemNotificationAdapter"
    private let logger: ServicePorts.LoggerPort
    private let isBundledApplication: Bool

    private let languages: ServicePorts.LanguagePort

    /// Resolve the language when the reminder fires, before notification authorization callbacks.
    public init(logger: ServicePorts.LoggerPort, languages: ServicePorts.LanguagePort) {
        self.languages = languages
        self.logger = logger
        let mainURL = Bundle.main.bundleURL
        self.isBundledApplication = Bundle.main.bundleIdentifier != nil && mainURL.pathExtension == "app"
        super.init()
        if isBundledApplication {
            let center = UNUserNotificationCenter.current()
            center.delegate = self
            requestAuthorizationIfNeeded()
        }
    }

    public func deliverNotification(_ event: ReminderEvent) {
        guard isBundledApplication else {
            logger.logEntry(ServicePorts.LogEvent(
                module: Self.MODULE_NAME,
                level: .debug,
                message: "当前以非 .app 命令行进程运行，跳过系统通知中心调用",
                context: ["kind": event.kind.rawValue]
            ))
            return
        }
        let message = event.localized(in: languages.language)
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            guard let self = self else { return }
            if settings.authorizationStatus == .notDetermined {
                UNUserNotificationCenter.current().requestAuthorization(
                    options: [.alert, .badge, .sound]
                ) { [weak self] granted, _ in
                    if granted {
                        self?.enqueueNotificationRequest(kind: event.kind, message: message)
                    }
                }
            } else {
                self.enqueueNotificationRequest(kind: event.kind, message: message)
            }
        }
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list])
    }

    private func enqueueNotificationRequest(kind: ReminderEvent.Kind, message: (title: String, body: String)) {
        let content = UNMutableNotificationContent()
        content.title = message.title
        content.body = message.body
        let request = UNNotificationRequest(
            identifier: "flotte.\(kind.rawValue).\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request) { [logger] error in
            if let error = error {
                logger.logEntry(ServicePorts.LogEvent(
                    module: Self.MODULE_NAME,
                    level: .warn,
                    message: "发送 macOS 系统通知未成功",
                    context: ["error": "\(error)"]
                ))
            }
        }
    }

    private func requestAuthorizationIfNeeded() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { [logger] _, error in
            if let error = error {
                logger.logEntry(ServicePorts.LogEvent(
                    module: Self.MODULE_NAME,
                    level: .warn,
                    message: "请求系统通知权限返回提示",
                    context: ["error": "\(error)"]
                ))
            }
        }
    }
}
