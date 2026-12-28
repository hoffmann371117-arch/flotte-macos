import AppKit
import SwiftUI

public enum MonetThemePalette {
    public static let PAPER_BACKGROUND = Color(red: 0.963, green: 0.949, blue: 0.915)
    public static let PAPER_ELEVATED = Color(red: 0.973, green: 0.961, blue: 0.933)
    public static let PAPER_TRACK = Color(red: 0.910, green: 0.890, blue: 0.847)
    public static let PAPER_BORDER = Color(red: 0.855, green: 0.831, blue: 0.784)

    public static let INK_PRIMARY = Color(red: 0.153, green: 0.145, blue: 0.137)
    public static let INK_SECONDARY = Color(red: 0.396, green: 0.376, blue: 0.349)
    public static let INK_MUTED = Color(red: 0.569, green: 0.545, blue: 0.506)
    public static let HAIRLINE_RULE = Color(red: 0.784, green: 0.761, blue: 0.718)

    public static let SAGE_DROPLET_NS = NSColor(srgbRed: 0.502, green: 0.588, blue: 0.490, alpha: 1.0)
    public static let OCHRE_ACCENT = Color(red: 0.745, green: 0.541, blue: 0.384)
    public static let SAGE_ACCENT = Color(red: 0.486, green: 0.576, blue: 0.478)

    public static let MAIN_WINDOW_WIDTH: CGFloat = 368
    public static let MAIN_WINDOW_HEIGHT: CGFloat = 516
    public static let MINI_PILL_WIDTH: CGFloat = 256
    public static let MINI_PILL_HEIGHT: CGFloat = 48
    public static let POPOVER_WIDTH: CGFloat = 256
    public static let POPOVER_HEIGHT: CGFloat = 152

    public static func timerDisplayFont(size: CGFloat) -> Font {
        if NSFont(name: "Baskerville", size: size) != nil {
            return Font.custom("Baskerville", size: size).monospacedDigit()
        }
        return Font.system(size: size, weight: .regular, design: .serif).monospacedDigit()
    }

    public static func editorialSerifFont(size: CGFloat) -> Font {
        if NSFont(name: "Baskerville", size: size) != nil {
            return Font.custom("Baskerville", size: size)
        }
        return Font.system(size: size, weight: .regular, design: .serif)
    }
}
