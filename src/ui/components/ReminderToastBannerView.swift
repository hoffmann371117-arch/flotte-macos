import FlotteTypes
import SwiftUI

public struct ReminderToastBannerView: View {
    public let banner: ReminderEvent
    public let language: AppLanguage
    public let onDismiss: () -> Void

    public init(banner: ReminderEvent, language: AppLanguage, onDismiss: @escaping () -> Void) {
        self.banner = banner
        self.language = language
        self.onDismiss = onDismiss
    }

    public var body: some View {
        VStack {
            HStack(spacing: 10) {
                Text(banner.localized(in: language).body)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(MonetThemePalette.INK_SECONDARY)
                    .lineLimit(3)
                Button(language.dismiss, action: onDismiss)
                    .fixedSize()
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(MonetThemePalette.INK_PRIMARY)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(MonetThemePalette.PAPER_ELEVATED)
                    .shadow(color: Color.black.opacity(0.07), radius: 8, x: 0, y: 3)
            )
            .padding(.horizontal, 20)
            .padding(.top, 51)
            Spacer()
        }
    }
}
