import SwiftUI

/// **Tier 1 — primitive tokens.** Raw, context-free color ramps. These are the
/// only place hex values live. UI code must never reference `Palette` directly;
/// it consumes the semantic `ColorTokens` (tier 2) instead, so a re-skin touches
/// one file and the brand stays coherent.
///
/// Brand: an "iris" indigo accent (the AI/trust note) over cool neutrals, with a
/// teal secondary for source/citation accents.
public enum Palette {
    // Neutral ramp (cool gray)
    public static let neutral0   = Color(hex: 0xFFFFFF)
    public static let neutral50  = Color(hex: 0xF7F7F9)
    public static let neutral100 = Color(hex: 0xECECEF)
    public static let neutral200 = Color(hex: 0xDDDDE3)
    public static let neutral300 = Color(hex: 0xC3C3CC)
    public static let neutral400 = Color(hex: 0x9A9AA6)
    public static let neutral500 = Color(hex: 0x71717E)
    public static let neutral600 = Color(hex: 0x52525C)
    public static let neutral700 = Color(hex: 0x393940)
    public static let neutral800 = Color(hex: 0x24242A)
    public static let neutral900 = Color(hex: 0x151518)
    public static let neutral950 = Color(hex: 0x0C0C0E)

    // Iris (accent)
    public static let iris300 = Color(hex: 0xB3B1FF)
    public static let iris400 = Color(hex: 0x8E8CFF)
    public static let iris500 = Color(hex: 0x6E6BF2)
    public static let iris600 = Color(hex: 0x5A57E0)
    public static let iris700 = Color(hex: 0x4845BE)

    // Teal (secondary / sources)
    public static let teal400 = Color(hex: 0x3FD0C0)
    public static let teal500 = Color(hex: 0x19B6A8)
    public static let teal600 = Color(hex: 0x0E9387)

    // Status
    public static let green500  = Color(hex: 0x29A56C)
    public static let amber500  = Color(hex: 0xD99416)
    public static let red500    = Color(hex: 0xDF4D52)
}
