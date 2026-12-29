import AppKit
import SwiftUI

/// Mechanical, damped motion curves shared across all FresnelWorks native macOS apps.
public enum FresnelMotion {
    public static let instant = Animation.spring(response: 0.16, dampingFraction: 0.90)
    public static let detent = Animation.spring(response: 0.22, dampingFraction: 0.88)
    public static let shutter = Animation.spring(response: 0.30, dampingFraction: 0.86)
    public static let flow = Animation.spring(response: 0.40, dampingFraction: 0.84)
}

/// Complete resolved theme context combining color palette, corner geometry, typography, and polarity.
public struct FresnelDesignTheme: Sendable {
    public let id: FresnelThemeID
    public let palette: FresnelPaletteTokens
    public let geometry: FresnelGeometryTokens
    public let typography: FresnelTypographyTokens
    public let preferredColorScheme: ColorScheme

    public init(id: FresnelThemeID) {
        self.id = id
        self.palette = FresnelTokenRegistry.palette(for: id)
        self.geometry = FresnelTokenRegistry.geometry(for: id)
        self.typography = FresnelTokenRegistry.typography(for: id)
        self.preferredColorScheme = FresnelTokenRegistry.preferredColorScheme(for: id)
    }

    public static let studio = FresnelDesignTheme(id: .studio)
    public static let muxbench = FresnelDesignTheme(id: .muxbench)
    public static let veildesk = FresnelDesignTheme(id: .veildesk)
    public static let aria2flow = FresnelDesignTheme(id: .aria2flow)

    public static func forProduct(_ product: FresnelProductID) -> FresnelDesignTheme {
        FresnelDesignTheme(id: FresnelThemeID(product: product))
    }

    // MARK: - Product-Calibrated Typography Ladder

    public func displayFont(size: CGFloat = 24) -> Font {
        .system(size: size, weight: typography.displayWeight, design: typography.displayDesign)
    }

    public func titleFont(size: CGFloat = 16) -> Font {
        let weight: Font.Weight = geometry.controlStyle == .folio ? .medium : .semibold
        return .system(size: size, weight: weight, design: typography.displayDesign)
    }

    public func sectionFont(size: CGFloat = 13) -> Font {
        .system(size: size, weight: .semibold)
    }

    public func bodyFont(size: CGFloat = 12.5, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    public func metaFont(size: CGFloat = 11.5, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight)
    }

    public func microFont(size: CGFloat = 10.5, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight)
    }

    public func monoFont(size: CGFloat = 11.5, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    public func readoutFont(size: CGFloat = 22, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

private struct FresnelThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue: FresnelDesignTheme = .studio
}

public extension EnvironmentValues {
    var fresnelTheme: FresnelDesignTheme {
        get { self[FresnelThemeEnvironmentKey.self] }
        set { self[FresnelThemeEnvironmentKey.self] = newValue }
    }
}

public extension View {
    /// Scopes the subtree to one of FresnelWorks' four distinct product design languages.
    func fresnelTheme(_ id: FresnelThemeID) -> some View {
        environment(\.fresnelTheme, FresnelDesignTheme(id: id))
    }

    /// Scopes the subtree to the design language of a specific FresnelWorks product.
    func fresnelProductTheme(_ product: FresnelProductID) -> some View {
        environment(\.fresnelTheme, FresnelDesignTheme.forProduct(product))
    }
}
