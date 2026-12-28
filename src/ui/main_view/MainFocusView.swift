import FlotteTypes
import SwiftUI

public struct MainFocusView: View {
    @ObservedObject private var viewModel: FocusViewModel
    @FocusState private var editingIntent: Bool
    private var language: AppLanguage { viewModel.language }

    public init(viewModel: FocusViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ZStack {
            MonetThemePalette.PAPER_BACKGROUND.ignoresSafeArea()

            VStack(spacing: 0) {
                topUtilityRow.padding(.top, 12).padding(.horizontal, 22)
                Spacer(minLength: 16)
                WatercolorCanvasView(
                    phase: viewModel.snapshot.phase,
                    progressRatio: viewModel.snapshot.progressRatio,
                    hasActiveReminder: viewModel.activeBanner != nil
                )
                Spacer(minLength: 20)
                timerDisplaySection
                sessionDotsRow.padding(.top, 11)
                intentEditorRow.padding(.top, 14).padding(.horizontal, 42)
                Spacer(minLength: 22)
                transportActionRow
                presetAndSettingsRow.padding(.top, 16)
                dailyTallyFooter.padding(.top, 6).padding(.bottom, 22)
            }

            if let banner = viewModel.activeBanner {
                ReminderToastBannerView(banner: banner, language: language) { viewModel.dismissBanner() }
            }
        }
        .frame(width: MonetThemePalette.MAIN_WINDOW_WIDTH, height: MonetThemePalette.MAIN_WINDOW_HEIGHT)
        .sheet(isPresented: $viewModel.isSettingsPresented) {
            ReminderSettingsSheetView(viewModel: viewModel)
        }
    }

    private var topUtilityRow: some View {
        HStack {
            if !viewModel.phaseStatusLabel.isEmpty {
                Text(viewModel.phaseStatusLabel)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(
                        viewModel.snapshot.phase == .overtime
                            ? MonetThemePalette.OCHRE_ACCENT
                            : MonetThemePalette.INK_MUTED
                    )
            }
            Spacer()
            Button(action: { viewModel.collapseToMiniBookmark() }) {
                EditorialHairlineIcon(symbol: .shrinkToMini, size: 13)
                    .opacity(0.55)
                    .padding(6)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(language.collapse)
            .accessibilityLabel(language.collapse)
        }
    }

    private var timerDisplaySection: some View {
        HStack(spacing: 18) {
            Rectangle().fill(Color(red: 0.725, green: 0.698, blue: 0.651)).frame(width: 32, height: 1.0)
            Text(viewModel.primaryClockText)
                .font(MonetThemePalette.timerDisplayFont(size: 46))
                .foregroundColor(MonetThemePalette.INK_PRIMARY)
            Rectangle().fill(Color(red: 0.725, green: 0.698, blue: 0.651)).frame(width: 32, height: 1.0)
        }
    }

    private var sessionDotsRow: some View {
        let total = max(2, viewModel.configuration.sessionsPerCycle)
        let filled = min(total, viewModel.snapshot.completedInCycle)
        return HStack(spacing: 8) {
            ForEach(0..<total, id: \.self) { index in
                if index < filled {
                    Circle().fill(MonetThemePalette.INK_PRIMARY).frame(width: 6.5, height: 6.5)
                } else {
                    Circle().stroke(MonetThemePalette.INK_MUTED, lineWidth: 0.85).frame(width: 6.5, height: 6.5)
                }
            }
        }
    }

    private var intentEditorRow: some View {
        TextField(language.placeholder, text: $viewModel.intentDraft)
            .focused($editingIntent)
            .onChange(of: editingIntent) { focused in
                if !focused { viewModel.endIntentEditing() }
            }
            .onSubmit { viewModel.endIntentEditing() }
            .textFieldStyle(.plain)
            .multilineTextAlignment(.center)
            .font(.system(size: 12.5, weight: .light, design: .serif))
            .foregroundColor(MonetThemePalette.INK_SECONDARY)
    }

    private var transportActionRow: some View {
        ZStack {
            Button(action: { viewModel.togglePrimaryTransport() }) {
                EditorialHairlineIcon(symbol: primaryTransportSymbol, size: 17)
                    .padding(8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(language.primaryAction(for: viewModel.snapshot.phase))
            .accessibilityLabel(language.primaryAction(for: viewModel.snapshot.phase))

            HStack {
                if viewModel.snapshot.phase == .paused || viewModel.snapshot.phase == .overtime {
                    Button(language.reset) { viewModel.resetSession() }
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5, weight: .light))
                        .foregroundColor(MonetThemePalette.INK_MUTED)
                }
                Spacer()
                if viewModel.snapshot.phase == .focusing || viewModel.snapshot.phase == .overtime {
                    Button(language.finish) { viewModel.finishFlowToBreak() }
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5, weight: .light))
                        .foregroundColor(MonetThemePalette.INK_SECONDARY)
                }
            }
            .frame(width: 196)
        }
    }

    private var presetAndSettingsRow: some View {
        HStack(spacing: 6) {
            presetTextButton(title: "25m", focus: 25, shortBreak: 5)
            Text("/").font(.system(size: 11)).foregroundColor(MonetThemePalette.INK_MUTED)
            presetTextButton(title: "45m", focus: 45, shortBreak: 10)
            Text("·").font(.system(size: 11)).foregroundColor(MonetThemePalette.INK_MUTED)
            Button(language.settings) {
                viewModel.isSettingsPresented = true
            }
            .buttonStyle(.plain)
            .font(.system(size: 12, weight: .light))
            .foregroundColor(MonetThemePalette.INK_SECONDARY)
        }
    }

    private var dailyTallyFooter: some View {
        Text(viewModel.dailySummaryText)
            .font(.system(size: 11.5, weight: .light).monospacedDigit())
            .foregroundColor(MonetThemePalette.INK_MUTED)
    }

    private func presetTextButton(title: String, focus: Int, shortBreak: Int) -> some View {
        let isSelected = viewModel.configuration.focusMinutes == focus
        return Button(title) { viewModel.selectPreset(focusMinutes: focus, shortBreakMinutes: shortBreak) }
            .buttonStyle(.plain)
            .font(.system(size: 12.5, weight: isSelected ? .medium : .light).monospacedDigit())
            .foregroundColor(isSelected ? MonetThemePalette.INK_PRIMARY : MonetThemePalette.INK_MUTED)
    }

    private var primaryTransportSymbol: EditorialHairlineIcon.Symbol {
        switch viewModel.snapshot.phase {
        case .focusing: return .pause
        case .overtime: return .checkFinish
        case .idle, .paused, .shortBreak, .longBreak, .breakEnded: return .play
        }
    }
}
