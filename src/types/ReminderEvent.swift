/// Keep the intent captured at trigger time so a visible banner can change language without resending.
public enum ReminderEvent: Equatable, Sendable {
    case overtime, focusCompleted, breakFinished
    case mindfulChime(intent: String)
    case pausedTooLong, breakIdleTooLong, verification

    public enum Kind: String, Equatable, Sendable {
        case focusTargetReached, breakFinished, mindfulChime, pausedTooLong, breakIdleTooLong
    }

    public var kind: Kind {
        switch self {
        case .overtime, .focusCompleted: return .focusTargetReached
        case .breakFinished: return .breakFinished
        case .mindfulChime, .verification: return .mindfulChime
        case .pausedTooLong: return .pausedTooLong
        case .breakIdleTooLong: return .breakIdleTooLong
        }
    }

    /// Shared by the in-app banner and the macOS notification adapter.
    public func localized(in language: AppLanguage) -> (title: String, body: String) {
        let text = language.text
        switch self {
        case .overtime:
            return (text("本轮专注已满额", "Focus time reached"),
                    text("已开始顺延计时，准备好时点「收尾休息」。",
                         "The clock is counting up. Choose Finish & rest when you’re ready."))
        case .focusCompleted:
            return (text("这一程专注走完了", "Focus session complete"),
                    text("起身喝口水、看看远处，让思绪舒展一会儿吧。", "Take a sip of water and rest your eyes."))
        case .breakFinished:
            return (text("休息时间结束", "Break complete"),
                    text("准备好时，随时接上刚才的思绪。", "Pick up where you left off when you’re ready."))
        case .mindfulChime(let intent):
            let body = intent.isEmpty
                ? text("轻轻呼吸，回到手上的事。", "Take a breath and return to the task at hand.")
                : text("此刻，回到「\(intent)」。", "Come back to “\(intent)”.")
            return (text("专注觉察轻叩", "Focus check-in"), body)
        case .pausedTooLong:
            return (text("专注仍在暂停中", "Focus is still paused"),
                    text("继续刚才的节奏，还是先重置歇息？", "Ready to resume, or would you like to reset?"))
        case .breakIdleTooLong:
            return (text("休息已结束一阵子", "Your break ended a while ago"),
                    text("要开启下一轮专注，还是今天先收工休息？", "Start another session or call it a day?"))
        case .verification:
            return (text("Flotte · 提醒已就绪", "Flotte · Test reminder"),
                    text("这是一条测试提醒，当前计时不受影响。", "This is a test. Your timer hasn’t changed."))
        }
    }
}
