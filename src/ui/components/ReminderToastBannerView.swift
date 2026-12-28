import FlotteTypes
import SwiftUI

public struct ReminderToastBannerView: View {
    public let banner: ReminderEvent
    public let onDismiss: () -> Void

    public init(banner: ReminderEvent, onDismiss: @escaping () -> Void) {
        self.banner = banner
        self.onDismiss = onDismiss
    }

    public var body: some View {
        VStack {
            Spacer()
            HStack(spacing: 10) {
                Text(banner.body)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(MonetThemePalette.INK_SECONDARY)
                    .lineLimit(2)
                Button("知悉", action: onDismiss)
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
            .padding(.bottom, 12)
        }
    }
}
