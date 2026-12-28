import Foundation
import FlotteTypes
import UserNotifications

public final class SystemNotificationAdapter: NSObject, ServicePorts.NotificationPort,
    UNUserNotificationCenterDelegate, @unchecked Sendable
{
    private static let MODULE_NAME = "SystemNotificationAdapter"
    private let logger: ServicePorts.LoggerPort
    private let isBundledApplication: Bool

    public init(logger: ServicePorts.LoggerPort) {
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
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            guard let self = self else { return }
            if settings.authorizationStatus == .notDetermined {
                UNUserNotificationCenter.current().requestAuthorization(
                    options: [.alert, .badge, .sound]
                ) { [weak self] granted, _ in
                    if granted {
                        self?.enqueueNotificationRequest(for: event)
                    }
                }
            } else {
                self.enqueueNotificationRequest(for: event)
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

    private func enqueueNotificationRequest(for event: ReminderEvent) {
        let content = UNMutableNotificationContent()
        content.title = event.title
        content.body = event.body
        let request = UNNotificationRequest(
            identifier: "flotte.\(event.kind.rawValue).\(UUID().uuidString)",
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
