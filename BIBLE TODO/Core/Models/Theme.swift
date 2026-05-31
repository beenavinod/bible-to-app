import Foundation
import SwiftUI

enum AppTab: Hashable {
    case home
    case journey
    case settings
}

// MARK: - App-wide Design Tokens (Dawn palette from Project Ray)

/// Unified design token set for the entire app. Uses the fixed "Dawn" palette
/// (terracotta-apricot accent on warm cream) from the Project Ray design system.
/// The home wallpaper picker changes only the background — accent colors stay Dawn.
enum AppDesignTokens {
    // MARK: Text Colors
    static let ink = Color(red: 0.102, green: 0.094, blue: 0.075)           // #1A1813
    static let inkSoft = Color(red: 0.227, green: 0.208, blue: 0.169)       // #3A352B
    static let sub = Color(red: 0.541, green: 0.514, blue: 0.467)           // #8A8377
    static let subFaint = Color(red: 0.706, green: 0.682, blue: 0.635)      // #B4AEA2

    // MARK: Surface Colors
    static let cardBg = Color(red: 0.988, green: 0.984, blue: 0.969)        // #FCFBF7
    static let cardBorder = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.06)
    static let hairline = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.06)
    static let trackBg = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.07)

    // MARK: Dawn Accent (Terracotta-Apricot — sunrise hope)
    static let accent = Color(red: 0.835, green: 0.541, blue: 0.388)        // #D58A63
    static let accentDeep = Color(red: 0.761, green: 0.451, blue: 0.298)    // #C2734C
    static let accentSoft = Color(red: 0.957, green: 0.878, blue: 0.824)    // #F4E0D2
    static let accentRing = Color(red: 0.835, green: 0.541, blue: 0.388).opacity(0.18)

    // MARK: Motif Gradient (for orb/decorative elements)
    static let motifStart = Color(red: 0.965, green: 0.851, blue: 0.722)    // #F6D9B8
    static let motifMid = Color(red: 0.914, green: 0.659, blue: 0.494)      // #E9A87E
    static let motifEnd = Color(red: 0.851, green: 0.557, blue: 0.627)      // #D98EA0

    // MARK: Background Gradient (dawn)
    static let bgCenter = Color(red: 0.984, green: 0.922, blue: 0.878)      // #FBEBE0
    static let bgMid = Color(red: 0.973, green: 0.929, blue: 0.890)         // #F8EDE3
    static let bgEdge = Color(red: 0.957, green: 0.933, blue: 0.886)        // #F4EEE2

    // MARK: Shadows
    static let cardShadow1 = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.03)
    static let cardShadow2 = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.28)
    static let shadow = Color.black.opacity(0.08)

    // MARK: Fonts
    static let serifFamily = "Newsreader"

    /// Medium-weight serif for headlines / display text.
    static func display(size: CGFloat) -> Font {
        .custom("Newsreader-Medium", size: size)
    }

    /// Medium-italic serif for display emphasis.
    static func displayItalic(size: CGFloat) -> Font {
        .custom("Newsreader-MediumItalic", size: size)
    }

    /// Regular-italic serif for quotes, taglines, footers.
    static func serifItalic(size: CGFloat) -> Font {
        .custom("Newsreader-Italic", size: size)
    }

    /// Regular-weight serif for body/verse text.
    static func serifRegular(size: CGFloat) -> Font {
        .custom("Newsreader-Regular", size: size)
    }
}

// MARK: - Home Wallpaper

/// Light solid fills, soft vertical gradients, and bundled photo wallpapers for the Home tab.
enum HomeWallpaper: String, CaseIterable, Codable {
    case w1
    case w2
    case w3
    case w4
    case w5
    case w6
    case w7
    case w8
    case w9
    case w10
    case g1
    case g2
    case g3
    case g4
    case g5
    case g6
    case p1
    case p2
    case p3
    case p4
    case p5
    case p6
    case p7
    case p8
    case p9

    static let defaultWallpaper = HomeWallpaper.w1

    var displayName: String {
        switch self {
        case .w1: "Warm cream"
        case .w2: "Lavender mist"
        case .w3: "Mint wash"
        case .w4: "Peach glow"
        case .w5: "Ice blue"
        case .w6: "Pale sage"
        case .w7: "Blush shell"
        case .w8: "Soft butter"
        case .w9: "Sea glass"
        case .w10: "Pearl gray"
        case .g1: "Sky to peach"
        case .g2: "Lilac to cream"
        case .g3: "Mint to butter"
        case .g4: "Rose to shell"
        case .g5: "Periwinkle mist"
        case .g6: "Sage to linen"
        case .p1: "Morning light"
        case .p2: "Olive garden"
        case .p3: "Golden hour"
        case .p4: "Calm waters"
        case .p5: "Mountain mist"
        case .p6: "Desert rose"
        case .p7: "Forest path"
        case .p8: "Sunset glow"
        case .p9: "Meadow bloom"
        }
    }

    /// Asset catalog image name for photo wallpapers, `nil` for color/gradient wallpapers.
    var imageAssetName: String? {
        switch self {
        case .p1: "HomeWallpaper01"
        case .p2: "HomeWallpaper02"
        case .p3: "HomeWallpaper03"
        case .p4: "HomeWallpaper04"
        case .p5: "HomeWallpaper05"
        case .p6: "HomeWallpaper06"
        case .p7: "HomeWallpaper07"
        case .p8: "HomeWallpaper08"
        case .p9: "HomeWallpaper09"
        default: nil
        }
    }

    /// `true` when this wallpaper renders a bundled image rather than a programmatic fill.
    var isImageWallpaper: Bool { imageAssetName != nil }

    /// Full-bleed solid fill, or the **top** stop of a gradient (for previews / fallbacks).
    var solidBackgroundColor: Color {
        switch self {
        case .w1:
            Color(red: 0.98, green: 0.96, blue: 0.91)
        case .w2:
            Color(red: 0.95, green: 0.94, blue: 0.99)
        case .w3:
            Color(red: 0.92, green: 0.97, blue: 0.94)
        case .w4:
            Color(red: 0.99, green: 0.94, blue: 0.92)
        case .w5:
            Color(red: 0.93, green: 0.97, blue: 1.0)
        case .w6:
            Color(red: 0.93, green: 0.96, blue: 0.90)
        case .w7:
            Color(red: 0.99, green: 0.93, blue: 0.94)
        case .w8:
            Color(red: 0.99, green: 0.97, blue: 0.88)
        case .w9:
            Color(red: 0.90, green: 0.97, blue: 0.97)
        case .w10:
            Color(red: 0.94, green: 0.95, blue: 0.97)
        case .g1:
            Color(red: 0.76, green: 0.82, blue: 0.88)
        case .g2:
            Color(red: 0.90, green: 0.88, blue: 0.97)
        case .g3:
            Color(red: 0.86, green: 0.94, blue: 0.90)
        case .g4:
            Color(red: 0.97, green: 0.86, blue: 0.89)
        case .g5:
            Color(red: 0.84, green: 0.87, blue: 0.98)
        case .g6:
            Color(red: 0.86, green: 0.92, blue: 0.87)
        case .p1, .p2, .p3, .p4, .p5, .p6, .p7, .p8, .p9:
            Color(red: 0.94, green: 0.92, blue: 0.88)
        }
    }

    /// When non-`nil`, use this instead of `solidBackgroundColor` for the full-screen Home backdrop.
    var homeLinearGradient: LinearGradient? {
        switch self {
        case .w1, .w2, .w3, .w4, .w5, .w6, .w7, .w8, .w9, .w10,
             .p1, .p2, .p3, .p4, .p5, .p6, .p7, .p8, .p9:
            nil
        case .g1:
            LinearGradient(
                colors: [
                    Color(red: 0.76, green: 0.82, blue: 0.88),
                    Color(red: 0.92, green: 0.88, blue: 0.84),
                    Color(red: 0.99, green: 0.90, blue: 0.80),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .g2:
            LinearGradient(
                colors: [
                    Color(red: 0.90, green: 0.88, blue: 0.97),
                    Color(red: 0.97, green: 0.95, blue: 0.99),
                    Color(red: 0.99, green: 0.97, blue: 0.94),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .g3:
            LinearGradient(
                colors: [
                    Color(red: 0.86, green: 0.94, blue: 0.90),
                    Color(red: 0.94, green: 0.97, blue: 0.88),
                    Color(red: 0.99, green: 0.96, blue: 0.88),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .g4:
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.86, blue: 0.89),
                    Color(red: 0.99, green: 0.91, blue: 0.90),
                    Color(red: 0.99, green: 0.94, blue: 0.92),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .g5:
            LinearGradient(
                colors: [
                    Color(red: 0.84, green: 0.87, blue: 0.98),
                    Color(red: 0.91, green: 0.93, blue: 0.99),
                    Color(red: 0.95, green: 0.96, blue: 0.99),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .g6:
            LinearGradient(
                colors: [
                    Color(red: 0.86, green: 0.92, blue: 0.87),
                    Color(red: 0.93, green: 0.95, blue: 0.90),
                    Color(red: 0.97, green: 0.96, blue: 0.91),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    /// Text / chrome on the Home screen.
    var homeForeground: HomeForegroundStyle {
        if isImageWallpaper {
            return HomeForegroundStyle(
                primary: .white,
                secondary: Color.white.opacity(0.82),
                tertiary: Color.white.opacity(0.60),
                glassStroke: Color.white.opacity(0.25),
                legibilityShadow: Color.black.opacity(0.55),
                iconBackdrop: Color.black.opacity(0.32),
                taskCardFill: Color(red: 0.99, green: 0.98, blue: 0.97),
                taskHoldTrackFill: Color.white.opacity(0.15),
                taskCardShadow: Color.black.opacity(0.28),
                prefersLightStatusBar: true
            )
        }
        return HomeForegroundStyle(
            primary: Color(red: 0.11, green: 0.11, blue: 0.12),
            secondary: Color(red: 0.11, green: 0.11, blue: 0.12).opacity(0.62),
            tertiary: Color(red: 0.11, green: 0.11, blue: 0.12).opacity(0.42),
            glassStroke: Color.black.opacity(0.1),
            legibilityShadow: Color.white.opacity(0.35),
            iconBackdrop: Color.white.opacity(0.72),
            taskCardFill: Color(red: 0.99, green: 0.98, blue: 0.97),
            taskHoldTrackFill: Color.black.opacity(0.06),
            taskCardShadow: Color.black.opacity(0.12),
            prefersLightStatusBar: false
        )
    }
}

struct HomeForegroundStyle {
    let primary: Color
    let secondary: Color
    let tertiary: Color
    let glassStroke: Color
    let legibilityShadow: Color
    let iconBackdrop: Color
    let taskCardFill: Color
    let taskHoldTrackFill: Color
    let taskCardShadow: Color
    let prefersLightStatusBar: Bool

    var taskCardPrimary: Color {
        Color(red: 0.11, green: 0.11, blue: 0.12)
    }
    var taskCardSecondary: Color {
        Color(red: 0.11, green: 0.11, blue: 0.12).opacity(0.62)
    }
    var taskCardTertiary: Color {
        Color(red: 0.11, green: 0.11, blue: 0.12).opacity(0.42)
    }
}

extension HomeWallpaper {
    /// Gradient and photo wallpapers require Premium.
    var isPremiumOnly: Bool { homeLinearGradient != nil || isImageWallpaper }
}
