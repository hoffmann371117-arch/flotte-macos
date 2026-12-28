import FlotteTypes

extension AppLanguage {
    var settings: String { text("节律", "Settings") }
    var settingsTitle: String { text("节律与提醒", "Focus & reminders") }
    var systemOption: String { text("跟随系统", "System") }
    var testReminder: String { text("测试提醒", "Test") }
    var done: String { text("完成", "Done") }
    var minutes: String { text("分钟", "min") }
    var focusDuration: String { text("专注时长", "Focus") }
    var shortBreak: String { text("短休时长", "Short break") }
    var longBreak: String { text("长休时长", "Long break") }
    var allowOvertime: String { text("到点后开启心流顺延", "Keep counting after the timer ends") }
    var phaseReminders: String { text("专注或休息结束时提醒", "Notify when a session or break ends") }
    var checkIns: String { text("途中定时轻叩", "Chime during focus sessions") }
    var chimeInterval: String { text("轻叩间隔", "Chime every") }
    var idleReminders: String { text("暂停或休息超时唤回", "Remind me after a pause or break") }
    var idleThreshold: String { text("唤回阈值", "Remind after") }
    var mute: String { text("静音（保留通知和横幅）", "Mute sounds and keep notifications") }
    var collapse: String { text("收起至桌面浮动胶囊", "Collapse to the floating capsule") }
    var placeholder: String { text("写下此刻的一件事（可选）", "What’s your focus? (optional)") }
    var reset: String { text("重置", "Reset") }
    var finish: String { text("收尾休息", "Finish & rest") }
    var finishHelp: String { text("收尾并进入休息", "Finish and take a break") }
    var dismiss: String { text("知悉", "Dismiss") }
    var minuteMode: String { text("仅显示分钟", "Show minutes only") }
    var showIntent: String { text("显示专注意图", "Show task") }
    var expand: String { text("展开主界面", "Show main window") }
    var hideCapsule: String { text("隐藏浮窗，仅保留菜单栏", "Hide capsule and keep menu bar") }
    var mainWindow: String { text("主窗口", "Window") }
    var quit: String { text("退出", "Quit") }

    func capsuleToggle(_ visible: Bool) -> String {
        visible ? text("浮窗：开", "Capsule: On") : text("浮窗：关", "Capsule: Off")
    }

    func breakTime(_ duration: String) -> String {
        text("休 \(duration)", "Break \(duration)")
    }

    func status(for phase: FocusPhase) -> String {
        switch phase {
        case .idle, .focusing: return ""
        case .paused: return text("已暂停", "Paused")
        case .overtime: return text("心流顺延中", "Overtime")
        case .shortBreak: return text("短休舒展", "Short break")
        case .longBreak: return text("长休远眺", "Long break")
        case .breakEnded: return text("休息已满，随时启程", "Break complete")
        }
    }

    func primaryAction(for phase: FocusPhase) -> String {
        switch phase {
        case .focusing: return text("暂停专注", "Pause focus")
        case .overtime: return finishHelp
        case .paused: return text("继续专注", "Resume focus")
        case .idle, .breakEnded, .shortBreak, .longBreak: return text("开启专注", "Start focus")
        }
    }

    func errorMessage(_ error: FocusDomainError) -> String {
        guard self == .english else { return error.message }
        switch error.code {
        case "STORAGE_READ_FAILED": return "Couldn’t load saved progress. Using default settings."
        case "STORAGE_WRITE_FAILED": return "Couldn’t save progress. The timer is still running."
        case "INVALID_FOCUS_DURATION":
            return "Focus time must be \(AppConstants.MIN_FOCUS_MINUTES)–\(AppConstants.MAX_FOCUS_MINUTES) minutes."
        case "INVALID_BREAK_DURATION":
            return "Break time must be \(AppConstants.MIN_BREAK_MINUTES)–\(AppConstants.MAX_BREAK_MINUTES) minutes."
        default: return "Couldn’t complete the action."
        }
    }
}
