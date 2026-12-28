import FlotteTypes
import SwiftUI

public struct ReminderSettingsSheetView: View {
    private static let SHORT_BREAK_PICKER_LIMIT = 60
    @ObservedObject private var viewModel: FocusViewModel
    @State private var configuration: SessionConfiguration
    private var language: AppLanguage { viewModel.language }

    /// Session edits are staged until Test or Done. Language changes apply immediately.
    public init(viewModel: FocusViewModel) {
        self.viewModel = viewModel
        _configuration = State(initialValue: viewModel.configuration)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            Divider().overlay(MonetThemePalette.HAIRLINE_RULE)
            languagePicker
            Divider().overlay(MonetThemePalette.HAIRLINE_RULE)
            durationRows
            Divider().overlay(MonetThemePalette.HAIRLINE_RULE)
            reminderRows
        }
        .font(.system(size: 12))
        .foregroundColor(MonetThemePalette.INK_SECONDARY)
        .padding(20)
        .frame(width: 342)
        .background(MonetThemePalette.PAPER_BACKGROUND)
    }

    private var header: some View {
        HStack(spacing: 14) {
            Text(language.settingsTitle)
                .font(MonetThemePalette.editorialSerifFont(size: 16))
                .foregroundColor(MonetThemePalette.INK_PRIMARY)
            Spacer()
            Button(language.testReminder) {
                viewModel.applyUpdatedConfiguration(configuration)
                viewModel.sendVerificationReminder()
            }
            Button(language.done) {
                viewModel.applyUpdatedConfiguration(configuration)
                viewModel.isSettingsPresented = false
            }
            .fontWeight(.medium)
            .foregroundColor(MonetThemePalette.INK_PRIMARY)
        }
        .buttonStyle(.plain)
    }

    private var languagePicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("语言 / Language").font(.system(size: 11))
            Picker("语言 / Language", selection: $viewModel.languagePreference) {
                Text(language.systemOption).tag(LanguagePreference.system)
                Text("简体中文").tag(LanguagePreference.simplifiedChinese)
                Text("English").tag(LanguagePreference.english)
            }
            .labelsHidden()
            .pickerStyle(.segmented)
        }
    }

    private var durationRows: some View {
        VStack(alignment: .leading, spacing: 8) {
            stepperRow(language.focusDuration, $configuration.focusMinutes,
                       AppConstants.MIN_FOCUS_MINUTES...AppConstants.MAX_FOCUS_MINUTES)
            stepperRow(language.shortBreak, $configuration.shortBreakMinutes,
                       AppConstants.MIN_BREAK_MINUTES...Self.SHORT_BREAK_PICKER_LIMIT)
            stepperRow(language.longBreak, $configuration.longBreakMinutes,
                       AppConstants.MIN_BREAK_MINUTES...AppConstants.MAX_BREAK_MINUTES)
            Toggle(language.allowOvertime, isOn: $configuration.isFlowOvertimeEnabled)
        }
        .toggleStyle(.checkbox)
    }

    private var reminderRows: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(language.phaseReminders, isOn: $configuration.isPhaseTransitionReminderEnabled)
            Toggle(language.checkIns, isOn: $configuration.isMindfulChimeEnabled)
            if configuration.isMindfulChimeEnabled {
                stepperRow(language.chimeInterval, $configuration.mindfulChimeIntervalMinutes,
                           AppConstants.MIN_MINDFUL_CHIME_MINUTES...AppConstants.MAX_MINDFUL_CHIME_MINUTES)
                    .padding(.leading, 20)
            }
            Toggle(language.idleReminders, isOn: $configuration.isIdleReminderEnabled)
            if configuration.isIdleReminderEnabled {
                stepperRow(language.idleThreshold, $configuration.idleReminderThresholdMinutes,
                           AppConstants.MIN_IDLE_REMINDER_MINUTES...AppConstants.MAX_IDLE_REMINDER_MINUTES)
                    .padding(.leading, 20)
            }
            Toggle(language.mute, isOn: $configuration.isSoundMuted)
        }
        .toggleStyle(.checkbox)
    }

    private func stepperRow(_ label: String, _ value: Binding<Int>, _ range: ClosedRange<Int>) -> some View {
        HStack {
            Text(label)
            Spacer()
            Stepper("\(value.wrappedValue) \(language.minutes)", value: value, in: range)
                .monospacedDigit()
                .accessibilityLabel(label)
        }
    }
}
