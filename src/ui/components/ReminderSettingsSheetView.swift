import FlotteTypes
import SwiftUI

public struct ReminderSettingsSheetView: View {
    public struct SheetCallbacks {
        public let onApply: (SessionConfiguration) -> Void
        public let onTestReminder: () -> Void
        public let onClose: () -> Void

        public init(
            onApply: @escaping (SessionConfiguration) -> Void,
            onTestReminder: @escaping () -> Void,
            onClose: @escaping () -> Void
        ) {
            self.onApply = onApply
            self.onTestReminder = onTestReminder
            self.onClose = onClose
        }
    }

    @Binding public var configuration: SessionConfiguration
    public let callbacks: SheetCallbacks

    public init(configuration: Binding<SessionConfiguration>, callbacks: SheetCallbacks) {
        self._configuration = configuration
        self.callbacks = callbacks
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("节律与专注提醒")
                    .font(MonetThemePalette.editorialSerifFont(size: 15))
                    .foregroundColor(MonetThemePalette.INK_PRIMARY)
                Spacer()
                Button("发送测试提醒") {
                    callbacks.onApply(configuration)
                    callbacks.onTestReminder()
                }
                .buttonStyle(.plain)
                .font(.system(size: 11.5, weight: .regular))
                .foregroundColor(MonetThemePalette.INK_SECONDARY)
                .padding(.trailing, 8)

                Button("完成") {
                    callbacks.onApply(configuration)
                    callbacks.onClose()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(MonetThemePalette.INK_PRIMARY)
            }

            Divider().overlay(MonetThemePalette.HAIRLINE_RULE)
            durationRows
            Divider().overlay(MonetThemePalette.HAIRLINE_RULE)
            reminderRows
        }
        .padding(20)
        .frame(width: 318)
        .background(MonetThemePalette.PAPER_BACKGROUND)
    }

    private var durationRows: some View {
        VStack(alignment: .leading, spacing: 8) {
            stepperRow(label: "专注时长", value: $configuration.focusMinutes, range: 1...180, unit: "分钟")
            stepperRow(label: "短休时长", value: $configuration.shortBreakMinutes, range: 1...60, unit: "分钟")
            stepperRow(label: "长休时长", value: $configuration.longBreakMinutes, range: 1...90, unit: "分钟")
            Toggle("到点后开启心流顺延 (F1)", isOn: $configuration.isFlowOvertimeEnabled)
                .toggleStyle(.checkbox)
                .font(.system(size: 12))
        }
        .foregroundColor(MonetThemePalette.INK_SECONDARY)
    }

    private var reminderRows: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle("阶段到点温和提醒 (R1)", isOn: $configuration.isPhaseTransitionReminderEnabled)
                .toggleStyle(.checkbox)
            Toggle("途中定距觉察轻叩 (R2)", isOn: $configuration.isMindfulChimeEnabled)
                .toggleStyle(.checkbox)
            if configuration.isMindfulChimeEnabled {
                stepperRow(
                    label: "  轻叩间隔",
                    value: $configuration.mindfulChimeIntervalMinutes,
                    range: 5...90,
                    unit: "分钟"
                )
            }
            Toggle("暂停或休息超时唤回 (R3)", isOn: $configuration.isIdleReminderEnabled)
                .toggleStyle(.checkbox)
            if configuration.isIdleReminderEnabled {
                stepperRow(
                    label: "  唤回阈值",
                    value: $configuration.idleReminderThresholdMinutes,
                    range: 1...60,
                    unit: "分钟"
                )
            }
            Toggle("静音模式（仅保留视觉与通知）", isOn: $configuration.isSoundMuted)
                .toggleStyle(.checkbox)
        }
        .font(.system(size: 12))
        .foregroundColor(MonetThemePalette.INK_SECONDARY)
    }

    private func stepperRow(
        label: String,
        value: Binding<Int>,
        range: ClosedRange<Int>,
        unit: String
    ) -> some View {
        HStack {
            Text(label).font(.system(size: 12))
            Spacer()
            Stepper("\(value.wrappedValue) \(unit)", value: value, in: range)
                .font(.system(size: 12).monospacedDigit())
        }
    }
}
