// GENERATED FROM design-system/tokens.json — DO NOT EDIT DIRECTLY
// Fresnel Optics Design System v2.0.0

import AppKit
import SwiftUI

/// Distinct product design identities united by the Fresnel Optics architectural grammar.
public enum FresnelThemeID: String, CaseIterable, Codable, Sendable, Identifiable {
    case studio
    case muxbench
    case veildesk
    case aria2flow

    public var id: String { rawValue }

    public init(product: FresnelProductID) {
        switch product {
        case .muxbench: self = .muxbench
        case .veildesk: self = .veildesk
        case .aria2flow: self = .aria2flow
        }
    }
}

/// Structural corner and tactile control grammar for a FresnelWorks product.
public enum FresnelControlStyle: String, Sendable, Equatable {
    case architectural
    case machined
    case folio
    case porcelain
}

public struct FresnelGeometryTokens: Sendable, Equatable {
    public let radiusMicro: CGFloat
    public let radiusControl: CGFloat
    public let radiusSurface: CGFloat
    public let radiusModal: CGFloat
    public let borderWidth: CGFloat
    public let controlStyle: FresnelControlStyle
}

public struct FresnelTypographyTokens: Sendable, Equatable {
    public let displayDesign: Font.Design
    public let displayWeight: Font.Weight
    public let displayTracking: CGFloat
}

/// Adaptive sRGB palette resolved dynamically for macOS Light & Dark appearances.
public struct FresnelPaletteTokens: @unchecked Sendable {
    public let nsCanvas: NSColor
    public let nsSurface: NSColor
    public let nsRaised: NSColor
    public let nsWell: NSColor
    public let nsInk: NSColor
    public let nsInkSecondary: NSColor
    public let nsInkTertiary: NSColor
    public let nsHairline: NSColor
    public let nsHairlineStrong: NSColor
    public let nsBevelTop: NSColor
    public let nsSelection: NSColor
    public let nsPrimaryAction: NSColor
    public let nsPrimaryActionHover: NSColor
    public let nsPrimaryActionInk: NSColor
    public let nsAccent: NSColor
    public let nsAccentHover: NSColor
    public let nsAccentSoft: NSColor
    public let nsAccentInk: NSColor
    public let nsStatusOk: NSColor
    public let nsStatusWarn: NSColor
    public let nsStatusDanger: NSColor
    public let nsSignal1: NSColor
    public let nsSignal2: NSColor
    public let nsSignal3: NSColor
    public let nsSignal4: NSColor

    public var canvas: Color { Color(nsColor: nsCanvas) }
    public var surface: Color { Color(nsColor: nsSurface) }
    public var raised: Color { Color(nsColor: nsRaised) }
    public var well: Color { Color(nsColor: nsWell) }
    public var ink: Color { Color(nsColor: nsInk) }
    public var inkSecondary: Color { Color(nsColor: nsInkSecondary) }
    public var inkTertiary: Color { Color(nsColor: nsInkTertiary) }
    public var hairline: Color { Color(nsColor: nsHairline) }
    public var hairlineStrong: Color { Color(nsColor: nsHairlineStrong) }
    public var bevelTop: Color { Color(nsColor: nsBevelTop) }
    public var selection: Color { Color(nsColor: nsSelection) }
    public var primaryAction: Color { Color(nsColor: nsPrimaryAction) }
    public var primaryActionHover: Color { Color(nsColor: nsPrimaryActionHover) }
    public var primaryActionInk: Color { Color(nsColor: nsPrimaryActionInk) }
    public var accent: Color { Color(nsColor: nsAccent) }
    public var accentHover: Color { Color(nsColor: nsAccentHover) }
    public var accentSoft: Color { Color(nsColor: nsAccentSoft) }
    public var accentInk: Color { Color(nsColor: nsAccentInk) }
    public var statusOk: Color { Color(nsColor: nsStatusOk) }
    public var statusWarn: Color { Color(nsColor: nsStatusWarn) }
    public var statusDanger: Color { Color(nsColor: nsStatusDanger) }
    public var signal1: Color { Color(nsColor: nsSignal1) }
    public var signal2: Color { Color(nsColor: nsSignal2) }
    public var signal3: Color { Color(nsColor: nsSignal3) }
    public var signal4: Color { Color(nsColor: nsSignal4) }
}

public enum FresnelSpacing {
    public static let s0: CGFloat = 0
    public static let s1: CGFloat = 4
    public static let s2: CGFloat = 8
    public static let s3: CGFloat = 12
    public static let s4: CGFloat = 16
    public static let s5: CGFloat = 20
    public static let s6: CGFloat = 24
    public static let s8: CGFloat = 32
    public static let s10: CGFloat = 40
    public static let s12: CGFloat = 48
    public static let s16: CGFloat = 64
    public static let s20: CGFloat = 80
    public static let s24: CGFloat = 96
    public static let s32: CGFloat = 128
}

public enum FresnelTokenRegistry {
    private static func adaptive(light: NSColor, dark: NSColor) -> NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
        }
    }

    public static let paletteStudio = FresnelPaletteTokens(
        nsCanvas: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 1.0000)),
        nsSurface: adaptive(light: NSColor(srgbRed: 0.9569, green: 0.9569, blue: 0.9647, alpha: 1.0000), dark: NSColor(srgbRed: 0.0745, green: 0.0745, blue: 0.0863, alpha: 1.0000)),
        nsRaised: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.1098, green: 0.1098, blue: 0.1294, alpha: 1.0000)),
        nsWell: adaptive(light: NSColor(srgbRed: 0.9098, green: 0.9098, blue: 0.9255, alpha: 1.0000), dark: NSColor(srgbRed: 0.0196, green: 0.0196, blue: 0.0275, alpha: 1.0000)),
        nsInk: adaptive(light: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 1.0000), dark: NSColor(srgbRed: 0.9804, green: 0.9804, blue: 0.9804, alpha: 1.0000)),
        nsInkSecondary: adaptive(light: NSColor(srgbRed: 0.3216, green: 0.3216, blue: 0.3569, alpha: 1.0000), dark: NSColor(srgbRed: 0.6314, green: 0.6314, blue: 0.6667, alpha: 1.0000)),
        nsInkTertiary: adaptive(light: NSColor(srgbRed: 0.4431, green: 0.4431, blue: 0.4784, alpha: 1.0000), dark: NSColor(srgbRed: 0.4431, green: 0.4431, blue: 0.4784, alpha: 1.0000)),
        nsHairline: adaptive(light: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 0.0900), dark: NSColor(srgbRed: 0.9804, green: 0.9804, blue: 0.9804, alpha: 0.1000)),
        nsHairlineStrong: adaptive(light: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 0.2400), dark: NSColor(srgbRed: 0.9804, green: 0.9804, blue: 0.9804, alpha: 0.2400)),
        nsBevelTop: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.9200), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.0700)),
        nsSelection: adaptive(light: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 0.0550), dark: NSColor(srgbRed: 0.9804, green: 0.9804, blue: 0.9804, alpha: 0.0700)),
        nsPrimaryAction: adaptive(light: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 1.0000), dark: NSColor(srgbRed: 0.9804, green: 0.9804, blue: 0.9804, alpha: 1.0000)),
        nsPrimaryActionHover: adaptive(light: NSColor(srgbRed: 0.1412, green: 0.1412, blue: 0.1608, alpha: 1.0000), dark: NSColor(srgbRed: 0.8941, green: 0.8941, blue: 0.9059, alpha: 1.0000)),
        nsPrimaryActionInk: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 1.0000)),
        nsAccent: adaptive(light: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 1.0000), dark: NSColor(srgbRed: 0.9804, green: 0.9804, blue: 0.9804, alpha: 1.0000)),
        nsAccentHover: adaptive(light: NSColor(srgbRed: 0.1412, green: 0.1412, blue: 0.1608, alpha: 1.0000), dark: NSColor(srgbRed: 0.8941, green: 0.8941, blue: 0.9059, alpha: 1.0000)),
        nsAccentSoft: adaptive(light: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 0.0750), dark: NSColor(srgbRed: 0.9804, green: 0.9804, blue: 0.9804, alpha: 0.1100)),
        nsAccentInk: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 1.0000)),
        nsStatusOk: adaptive(light: NSColor(srgbRed: 0.0824, green: 0.4784, blue: 0.2980, alpha: 1.0000), dark: NSColor(srgbRed: 0.2431, green: 0.7608, blue: 0.5176, alpha: 1.0000)),
        nsStatusWarn: adaptive(light: NSColor(srgbRed: 0.6118, green: 0.3804, blue: 0.0353, alpha: 1.0000), dark: NSColor(srgbRed: 0.8980, green: 0.6431, blue: 0.2314, alpha: 1.0000)),
        nsStatusDanger: adaptive(light: NSColor(srgbRed: 0.7882, green: 0.1216, blue: 0.1569, alpha: 1.0000), dark: NSColor(srgbRed: 0.9490, green: 0.2824, blue: 0.3059, alpha: 1.0000)),
        nsSignal1: adaptive(light: NSColor(srgbRed: 0.0353, green: 0.0353, blue: 0.0431, alpha: 1.0000), dark: NSColor(srgbRed: 0.9804, green: 0.9804, blue: 0.9804, alpha: 1.0000)),
        nsSignal2: adaptive(light: NSColor(srgbRed: 0.9412, green: 0.4863, blue: 0.1412, alpha: 1.0000), dark: NSColor(srgbRed: 0.9412, green: 0.4863, blue: 0.1412, alpha: 1.0000)),
        nsSignal3: adaptive(light: NSColor(srgbRed: 0.7882, green: 0.1216, blue: 0.1569, alpha: 1.0000), dark: NSColor(srgbRed: 0.9490, green: 0.2824, blue: 0.3059, alpha: 1.0000)),
        nsSignal4: adaptive(light: NSColor(srgbRed: 0.0784, green: 0.3373, blue: 0.9098, alpha: 1.0000), dark: NSColor(srgbRed: 0.3059, green: 0.5451, blue: 1.0000, alpha: 1.0000))
    )

    public static let geometryStudio = FresnelGeometryTokens(
        radiusMicro: 2,
        radiusControl: 999,
        radiusSurface: 0,
        radiusModal: 8,
        borderWidth: 1,
        controlStyle: .architectural
    )

    public static let typographyStudio = FresnelTypographyTokens(
        displayDesign: .default,
        displayWeight: .medium,
        displayTracking: -0.91
    )

    public static let paletteMuxbench = FresnelPaletteTokens(
        nsCanvas: adaptive(light: NSColor(srgbRed: 0.9176, green: 0.9294, blue: 0.9451, alpha: 1.0000), dark: NSColor(srgbRed: 0.0196, green: 0.0235, blue: 0.0275, alpha: 1.0000)),
        nsSurface: adaptive(light: NSColor(srgbRed: 0.9647, green: 0.9686, blue: 0.9765, alpha: 1.0000), dark: NSColor(srgbRed: 0.0471, green: 0.0510, blue: 0.0627, alpha: 1.0000)),
        nsRaised: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0784, green: 0.0902, blue: 0.1137, alpha: 1.0000)),
        nsWell: adaptive(light: NSColor(srgbRed: 0.8667, green: 0.8863, blue: 0.9137, alpha: 1.0000), dark: NSColor(srgbRed: 0.0118, green: 0.0157, blue: 0.0196, alpha: 1.0000)),
        nsInk: adaptive(light: NSColor(srgbRed: 0.0549, green: 0.0667, blue: 0.0863, alpha: 1.0000), dark: NSColor(srgbRed: 0.9608, green: 0.9647, blue: 0.9725, alpha: 1.0000)),
        nsInkSecondary: adaptive(light: NSColor(srgbRed: 0.3020, green: 0.3333, blue: 0.3882, alpha: 1.0000), dark: NSColor(srgbRed: 0.6078, green: 0.6353, blue: 0.6902, alpha: 1.0000)),
        nsInkTertiary: adaptive(light: NSColor(srgbRed: 0.4275, green: 0.4627, blue: 0.5255, alpha: 1.0000), dark: NSColor(srgbRed: 0.4078, green: 0.4392, blue: 0.4980, alpha: 1.0000)),
        nsHairline: adaptive(light: NSColor(srgbRed: 0.0549, green: 0.0667, blue: 0.0863, alpha: 0.1100), dark: NSColor(srgbRed: 0.9608, green: 0.9647, blue: 0.9725, alpha: 0.1000)),
        nsHairlineStrong: adaptive(light: NSColor(srgbRed: 0.0549, green: 0.0667, blue: 0.0863, alpha: 0.2400), dark: NSColor(srgbRed: 0.9608, green: 0.9647, blue: 0.9725, alpha: 0.2100)),
        nsBevelTop: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.9200), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.0850)),
        nsSelection: adaptive(light: NSColor(srgbRed: 0.0549, green: 0.0667, blue: 0.0863, alpha: 0.0600), dark: NSColor(srgbRed: 0.9608, green: 0.9647, blue: 0.9725, alpha: 0.0750)),
        nsPrimaryAction: adaptive(light: NSColor(srgbRed: 0.0549, green: 0.0667, blue: 0.0863, alpha: 1.0000), dark: NSColor(srgbRed: 0.9608, green: 0.9647, blue: 0.9725, alpha: 1.0000)),
        nsPrimaryActionHover: adaptive(light: NSColor(srgbRed: 0.1412, green: 0.1647, blue: 0.2078, alpha: 1.0000), dark: NSColor(srgbRed: 0.8745, green: 0.8902, blue: 0.9176, alpha: 1.0000)),
        nsPrimaryActionInk: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0196, green: 0.0235, blue: 0.0275, alpha: 1.0000)),
        nsAccent: adaptive(light: NSColor(srgbRed: 0.7059, green: 0.2824, blue: 0.0235, alpha: 1.0000), dark: NSColor(srgbRed: 0.9412, green: 0.4863, blue: 0.1412, alpha: 1.0000)),
        nsAccentHover: adaptive(light: NSColor(srgbRed: 0.5961, green: 0.2314, blue: 0.0157, alpha: 1.0000), dark: NSColor(srgbRed: 1.0000, green: 0.5608, blue: 0.2275, alpha: 1.0000)),
        nsAccentSoft: adaptive(light: NSColor(srgbRed: 0.7059, green: 0.2824, blue: 0.0235, alpha: 0.1000), dark: NSColor(srgbRed: 0.9412, green: 0.4863, blue: 0.1412, alpha: 0.1400)),
        nsAccentInk: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0196, green: 0.0235, blue: 0.0275, alpha: 1.0000)),
        nsStatusOk: adaptive(light: NSColor(srgbRed: 0.0863, green: 0.5098, blue: 0.3216, alpha: 1.0000), dark: NSColor(srgbRed: 0.1804, green: 0.7608, blue: 0.4941, alpha: 1.0000)),
        nsStatusWarn: adaptive(light: NSColor(srgbRed: 0.6039, green: 0.4196, blue: 0.0157, alpha: 1.0000), dark: NSColor(srgbRed: 0.9176, green: 0.7020, blue: 0.2196, alpha: 1.0000)),
        nsStatusDanger: adaptive(light: NSColor(srgbRed: 0.7608, green: 0.1765, blue: 0.2392, alpha: 1.0000), dark: NSColor(srgbRed: 0.9412, green: 0.3216, blue: 0.3686, alpha: 1.0000)),
        nsSignal1: adaptive(light: NSColor(srgbRed: 0.0431, green: 0.4980, blue: 0.6588, alpha: 1.0000), dark: NSColor(srgbRed: 0.2235, green: 0.7373, blue: 0.8902, alpha: 1.0000)),
        nsSignal2: adaptive(light: NSColor(srgbRed: 0.7059, green: 0.2824, blue: 0.0235, alpha: 1.0000), dark: NSColor(srgbRed: 0.9412, green: 0.4863, blue: 0.1412, alpha: 1.0000)),
        nsSignal3: adaptive(light: NSColor(srgbRed: 0.0863, green: 0.5098, blue: 0.3216, alpha: 1.0000), dark: NSColor(srgbRed: 0.1804, green: 0.7608, blue: 0.4941, alpha: 1.0000)),
        nsSignal4: adaptive(light: NSColor(srgbRed: 0.6039, green: 0.4196, blue: 0.0157, alpha: 1.0000), dark: NSColor(srgbRed: 0.9176, green: 0.7020, blue: 0.2196, alpha: 1.0000))
    )

    public static let geometryMuxbench = FresnelGeometryTokens(
        radiusMicro: 3,
        radiusControl: 6,
        radiusSurface: 12,
        radiusModal: 16,
        borderWidth: 1,
        controlStyle: .machined
    )

    public static let typographyMuxbench = FresnelTypographyTokens(
        displayDesign: .default,
        displayWeight: .medium,
        displayTracking: -0.91
    )

    public static let paletteVeildesk = FresnelPaletteTokens(
        nsCanvas: adaptive(light: NSColor(srgbRed: 0.9569, green: 0.9686, blue: 0.9843, alpha: 1.0000), dark: NSColor(srgbRed: 0.0275, green: 0.0549, blue: 0.1098, alpha: 1.0000)),
        nsSurface: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0588, green: 0.1059, blue: 0.2000, alpha: 1.0000)),
        nsRaised: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0863, green: 0.1490, blue: 0.2784, alpha: 1.0000)),
        nsWell: adaptive(light: NSColor(srgbRed: 0.9020, green: 0.9255, blue: 0.9608, alpha: 1.0000), dark: NSColor(srgbRed: 0.0157, green: 0.0314, blue: 0.0667, alpha: 1.0000)),
        nsInk: adaptive(light: NSColor(srgbRed: 0.0314, green: 0.0706, blue: 0.1490, alpha: 1.0000), dark: NSColor(srgbRed: 0.9608, green: 0.9725, blue: 1.0000, alpha: 1.0000)),
        nsInkSecondary: adaptive(light: NSColor(srgbRed: 0.2784, green: 0.3451, blue: 0.4706, alpha: 1.0000), dark: NSColor(srgbRed: 0.6235, green: 0.6902, blue: 0.8000, alpha: 1.0000)),
        nsInkTertiary: adaptive(light: NSColor(srgbRed: 0.4078, green: 0.4784, blue: 0.6078, alpha: 1.0000), dark: NSColor(srgbRed: 0.4275, green: 0.5020, blue: 0.6392, alpha: 1.0000)),
        nsHairline: adaptive(light: NSColor(srgbRed: 0.0314, green: 0.0706, blue: 0.1490, alpha: 0.1000), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.1200)),
        nsHairlineStrong: adaptive(light: NSColor(srgbRed: 0.0314, green: 0.0706, blue: 0.1490, alpha: 0.2200), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.2400)),
        nsBevelTop: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.9400), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.2000)),
        nsSelection: adaptive(light: NSColor(srgbRed: 0.0431, green: 0.1333, blue: 0.3020, alpha: 0.0650), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.0800)),
        nsPrimaryAction: adaptive(light: NSColor(srgbRed: 0.0431, green: 0.1333, blue: 0.3020, alpha: 1.0000), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000)),
        nsPrimaryActionHover: adaptive(light: NSColor(srgbRed: 0.0784, green: 0.2039, blue: 0.4314, alpha: 1.0000), dark: NSColor(srgbRed: 0.8941, green: 0.9255, blue: 0.9804, alpha: 1.0000)),
        nsPrimaryActionInk: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0235, green: 0.0431, blue: 0.0863, alpha: 1.0000)),
        nsAccent: adaptive(light: NSColor(srgbRed: 0.0941, green: 0.2745, blue: 0.6039, alpha: 1.0000), dark: NSColor(srgbRed: 0.4235, green: 0.6431, blue: 1.0000, alpha: 1.0000)),
        nsAccentHover: adaptive(light: NSColor(srgbRed: 0.0667, green: 0.2078, blue: 0.4784, alpha: 1.0000), dark: NSColor(srgbRed: 0.5490, green: 0.7255, blue: 1.0000, alpha: 1.0000)),
        nsAccentSoft: adaptive(light: NSColor(srgbRed: 0.0941, green: 0.2745, blue: 0.6039, alpha: 0.0950), dark: NSColor(srgbRed: 0.4235, green: 0.6431, blue: 1.0000, alpha: 0.1400)),
        nsAccentInk: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0235, green: 0.0549, blue: 0.1216, alpha: 1.0000)),
        nsStatusOk: adaptive(light: NSColor(srgbRed: 0.0706, green: 0.4784, blue: 0.3216, alpha: 1.0000), dark: NSColor(srgbRed: 0.2392, green: 0.8196, blue: 0.5725, alpha: 1.0000)),
        nsStatusWarn: adaptive(light: NSColor(srgbRed: 0.6118, green: 0.3843, blue: 0.0314, alpha: 1.0000), dark: NSColor(srgbRed: 0.9098, green: 0.6980, blue: 0.2902, alpha: 1.0000)),
        nsStatusDanger: adaptive(light: NSColor(srgbRed: 0.7608, green: 0.1686, blue: 0.2196, alpha: 1.0000), dark: NSColor(srgbRed: 0.9412, green: 0.3686, blue: 0.4078, alpha: 1.0000)),
        nsSignal1: adaptive(light: NSColor(srgbRed: 0.0941, green: 0.2745, blue: 0.6039, alpha: 1.0000), dark: NSColor(srgbRed: 0.4235, green: 0.6431, blue: 1.0000, alpha: 1.0000)),
        nsSignal2: adaptive(light: NSColor(srgbRed: 0.0431, green: 0.1333, blue: 0.3020, alpha: 1.0000), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000)),
        nsSignal3: adaptive(light: NSColor(srgbRed: 0.0706, green: 0.4784, blue: 0.3216, alpha: 1.0000), dark: NSColor(srgbRed: 0.2392, green: 0.8196, blue: 0.5725, alpha: 1.0000)),
        nsSignal4: adaptive(light: NSColor(srgbRed: 0.2784, green: 0.3451, blue: 0.4706, alpha: 1.0000), dark: NSColor(srgbRed: 0.6235, green: 0.6902, blue: 0.8000, alpha: 1.0000))
    )

    public static let geometryVeildesk = FresnelGeometryTokens(
        radiusMicro: 3,
        radiusControl: 8,
        radiusSurface: 14,
        radiusModal: 18,
        borderWidth: 1,
        controlStyle: .folio
    )

    public static let typographyVeildesk = FresnelTypographyTokens(
        displayDesign: .default,
        displayWeight: .medium,
        displayTracking: -0.91
    )

    public static let paletteAria2flow = FresnelPaletteTokens(
        nsCanvas: adaptive(light: NSColor(srgbRed: 0.9608, green: 0.9647, blue: 0.9725, alpha: 1.0000), dark: NSColor(srgbRed: 0.0588, green: 0.0706, blue: 0.0941, alpha: 1.0000)),
        nsSurface: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0902, green: 0.1098, blue: 0.1451, alpha: 1.0000)),
        nsRaised: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.1255, green: 0.1529, blue: 0.2039, alpha: 1.0000)),
        nsWell: adaptive(light: NSColor(srgbRed: 0.9255, green: 0.9373, blue: 0.9569, alpha: 1.0000), dark: NSColor(srgbRed: 0.0431, green: 0.0549, blue: 0.0745, alpha: 1.0000)),
        nsInk: adaptive(light: NSColor(srgbRed: 0.0706, green: 0.0863, blue: 0.1255, alpha: 1.0000), dark: NSColor(srgbRed: 0.9490, green: 0.9608, blue: 0.9804, alpha: 1.0000)),
        nsInkSecondary: adaptive(light: NSColor(srgbRed: 0.3294, green: 0.3725, blue: 0.4510, alpha: 1.0000), dark: NSColor(srgbRed: 0.5843, green: 0.6314, blue: 0.7137, alpha: 1.0000)),
        nsInkTertiary: adaptive(light: NSColor(srgbRed: 0.4627, green: 0.5098, blue: 0.5961, alpha: 1.0000), dark: NSColor(srgbRed: 0.4196, green: 0.4667, blue: 0.5529, alpha: 1.0000)),
        nsHairline: adaptive(light: NSColor(srgbRed: 0.0706, green: 0.0863, blue: 0.1255, alpha: 0.0750), dark: NSColor(srgbRed: 0.9490, green: 0.9608, blue: 0.9804, alpha: 0.0900)),
        nsHairlineStrong: adaptive(light: NSColor(srgbRed: 0.0706, green: 0.0863, blue: 0.1255, alpha: 0.1500), dark: NSColor(srgbRed: 0.9490, green: 0.9608, blue: 0.9804, alpha: 0.1800)),
        nsBevelTop: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.9600), dark: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 0.0800)),
        nsSelection: adaptive(light: NSColor(srgbRed: 0.0784, green: 0.3373, blue: 0.9098, alpha: 0.0800), dark: NSColor(srgbRed: 0.3059, green: 0.5451, blue: 1.0000, alpha: 0.1400)),
        nsPrimaryAction: adaptive(light: NSColor(srgbRed: 0.0784, green: 0.3373, blue: 0.9098, alpha: 1.0000), dark: NSColor(srgbRed: 0.3059, green: 0.5451, blue: 1.0000, alpha: 1.0000)),
        nsPrimaryActionHover: adaptive(light: NSColor(srgbRed: 0.0510, green: 0.2706, blue: 0.7804, alpha: 1.0000), dark: NSColor(srgbRed: 0.4235, green: 0.6275, blue: 1.0000, alpha: 1.0000)),
        nsPrimaryActionInk: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0314, green: 0.0667, blue: 0.1412, alpha: 1.0000)),
        nsAccent: adaptive(light: NSColor(srgbRed: 0.0784, green: 0.3373, blue: 0.9098, alpha: 1.0000), dark: NSColor(srgbRed: 0.3059, green: 0.5451, blue: 1.0000, alpha: 1.0000)),
        nsAccentHover: adaptive(light: NSColor(srgbRed: 0.0510, green: 0.2706, blue: 0.7804, alpha: 1.0000), dark: NSColor(srgbRed: 0.4235, green: 0.6275, blue: 1.0000, alpha: 1.0000)),
        nsAccentSoft: adaptive(light: NSColor(srgbRed: 0.0784, green: 0.3373, blue: 0.9098, alpha: 0.0900), dark: NSColor(srgbRed: 0.3059, green: 0.5451, blue: 1.0000, alpha: 0.1400)),
        nsAccentInk: adaptive(light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1.0000), dark: NSColor(srgbRed: 0.0314, green: 0.0667, blue: 0.1412, alpha: 1.0000)),
        nsStatusOk: adaptive(light: NSColor(srgbRed: 0.0706, green: 0.5020, blue: 0.3569, alpha: 1.0000), dark: NSColor(srgbRed: 0.2392, green: 0.7686, blue: 0.5490, alpha: 1.0000)),
        nsStatusWarn: adaptive(light: NSColor(srgbRed: 0.7608, green: 0.4510, blue: 0.0706, alpha: 1.0000), dark: NSColor(srgbRed: 0.9020, green: 0.6235, blue: 0.2431, alpha: 1.0000)),
        nsStatusDanger: adaptive(light: NSColor(srgbRed: 0.8196, green: 0.1882, blue: 0.2510, alpha: 1.0000), dark: NSColor(srgbRed: 0.9373, green: 0.3843, blue: 0.4392, alpha: 1.0000)),
        nsSignal1: adaptive(light: NSColor(srgbRed: 0.0784, green: 0.3373, blue: 0.9098, alpha: 1.0000), dark: NSColor(srgbRed: 0.3059, green: 0.5451, blue: 1.0000, alpha: 1.0000)),
        nsSignal2: adaptive(light: NSColor(srgbRed: 0.0824, green: 0.0863, blue: 0.0941, alpha: 1.0000), dark: NSColor(srgbRed: 0.9490, green: 0.9608, blue: 0.9804, alpha: 1.0000)),
        nsSignal3: adaptive(light: NSColor(srgbRed: 0.0706, green: 0.5020, blue: 0.3569, alpha: 1.0000), dark: NSColor(srgbRed: 0.2392, green: 0.7686, blue: 0.5490, alpha: 1.0000)),
        nsSignal4: adaptive(light: NSColor(srgbRed: 0.7608, green: 0.4510, blue: 0.0706, alpha: 1.0000), dark: NSColor(srgbRed: 0.9020, green: 0.6235, blue: 0.2431, alpha: 1.0000))
    )

    public static let geometryAria2flow = FresnelGeometryTokens(
        radiusMicro: 6,
        radiusControl: 999,
        radiusSurface: 22,
        radiusModal: 28,
        borderWidth: 0,
        controlStyle: .porcelain
    )

    public static let typographyAria2flow = FresnelTypographyTokens(
        displayDesign: .rounded,
        displayWeight: .semibold,
        displayTracking: -0.86
    )

    public static func palette(for theme: FresnelThemeID) -> FresnelPaletteTokens {
        switch theme {
        case .studio: return paletteStudio
        case .muxbench: return paletteMuxbench
        case .veildesk: return paletteVeildesk
        case .aria2flow: return paletteAria2flow
        }
    }

    public static func geometry(for theme: FresnelThemeID) -> FresnelGeometryTokens {
        switch theme {
        case .studio: return geometryStudio
        case .muxbench: return geometryMuxbench
        case .veildesk: return geometryVeildesk
        case .aria2flow: return geometryAria2flow
        }
    }

    public static func typography(for theme: FresnelThemeID) -> FresnelTypographyTokens {
        switch theme {
        case .studio: return typographyStudio
        case .muxbench: return typographyMuxbench
        case .veildesk: return typographyVeildesk
        case .aria2flow: return typographyAria2flow
        }
    }

    public static func preferredColorScheme(for theme: FresnelThemeID) -> ColorScheme {
        switch theme {
        case .studio: return .light
        case .muxbench: return .dark
        case .veildesk: return .dark
        case .aria2flow: return .light
        }
    }
}
