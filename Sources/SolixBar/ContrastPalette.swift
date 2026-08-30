import AppKit

enum ContrastPalette {
    static let primaryText = adaptive(
        light: NSColor(calibratedWhite: 0.08, alpha: 1),
        dark: NSColor(calibratedWhite: 0.98, alpha: 1)
    )

    static let secondaryText = adaptive(
        light: NSColor(calibratedWhite: 0.34, alpha: 1),
        dark: NSColor(calibratedWhite: 0.94, alpha: 1)
    )

    static let batteryHigh = adaptive(
        light: NSColor(calibratedRed: 0.00, green: 0.36, blue: 0.12, alpha: 1),
        dark: NSColor(calibratedRed: 0.42, green: 1.00, blue: 0.58, alpha: 1)
    )

    static let batteryMedium = adaptive(
        light: NSColor(calibratedRed: 0.54, green: 0.35, blue: 0.00, alpha: 1),
        dark: NSColor(calibratedRed: 1.00, green: 0.85, blue: 0.30, alpha: 1)
    )

    static let batteryLow = adaptive(
        light: NSColor(calibratedRed: 0.69, green: 0.00, blue: 0.13, alpha: 1),
        dark: NSColor(calibratedRed: 1.00, green: 0.42, blue: 0.46, alpha: 1)
    )

    static let solar = adaptive(
        light: NSColor(calibratedRed: 0.68, green: 0.34, blue: 0.00, alpha: 1),
        dark: NSColor(calibratedRed: 1.00, green: 0.82, blue: 0.30, alpha: 1)
    )

    static let home = adaptive(
        light: NSColor(calibratedRed: 0.00, green: 0.20, blue: 0.80, alpha: 1),
        dark: NSColor(calibratedRed: 0.40, green: 0.88, blue: 1.00, alpha: 1)
    )

    static let gridImport = home

    static let gridExport = adaptive(
        light: NSColor(calibratedRed: 0.34, green: 0.10, blue: 0.58, alpha: 1),
        dark: NSColor(calibratedRed: 0.82, green: 0.65, blue: 1.00, alpha: 1)
    )

    static let charging = batteryHigh

    static let discharging = adaptive(
        light: NSColor(calibratedRed: 0.55, green: 0.12, blue: 0.00, alpha: 1),
        dark: NSColor(calibratedRed: 1.00, green: 0.55, blue: 0.32, alpha: 1)
    )

    static let yield = adaptive(
        light: NSColor(calibratedRed: 0.42, green: 0.16, blue: 0.70, alpha: 1),
        dark: NSColor(calibratedRed: 0.84, green: 0.69, blue: 1.00, alpha: 1)
    )

    static let graphBattery = adaptive(
        light: NSColor(calibratedRed: 0.00, green: 0.36, blue: 0.12, alpha: 1),
        dark: NSColor(calibratedRed: 0.42, green: 1.00, blue: 0.58, alpha: 1)
    )

    static let graphSolar = adaptive(
        light: NSColor(calibratedRed: 0.68, green: 0.34, blue: 0.00, alpha: 1),
        dark: NSColor(calibratedRed: 1.00, green: 0.82, blue: 0.30, alpha: 1)
    )

    static let graphGrid = adaptive(
        light: NSColor(calibratedRed: 0.69, green: 0.00, blue: 0.13, alpha: 1),
        dark: NSColor(calibratedRed: 1.00, green: 0.42, blue: 0.46, alpha: 1)
    )

    static func isDark(_ appearance: NSAppearance) -> Bool {
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
    }

    static func enhancingDark(_ original: NSColor, with brighter: NSColor) -> NSColor {
        NSColor(name: nil) { appearance in
            resolved(isDark(appearance) ? brighter : original, for: appearance)
        }
    }

    static func resolved(_ color: NSColor, for appearance: NSAppearance) -> NSColor {
        var resolved = color
        appearance.performAsCurrentDrawingAppearance {
            resolved = color.usingColorSpace(.deviceRGB) ?? color
        }
        return resolved
    }

    static func cgColor(_ color: NSColor, for appearance: NSAppearance) -> CGColor {
        resolved(color, for: appearance).cgColor
    }

    private static func adaptive(light: NSColor, dark: NSColor) -> NSColor {
        NSColor(name: nil) { appearance in
            isDark(appearance) ? dark : light
        }
    }
}
