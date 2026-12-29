import AppKit
import SwiftUI

/// Renders the bundled, real full-color macOS app icon for each FresnelWorks product.
/// Zero external network requests; sharp on all Retina displays.
public struct FresnelProductEmblem: View {
    public let product: FresnelProductID
    public var size: CGFloat

    @Environment(\.colorScheme) private var colorScheme

    public init(product: FresnelProductID, size: CGFloat = 34) {
        self.product = product
        self.size = size
    }

    public var body: some View {
        Group {
            if let image = Self.bundledIcon(for: product, dark: colorScheme == .dark) {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: size * 0.225, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
                    .fill(Color.secondary.opacity(0.18))
                    .overlay(
                        Text(String(FresnelCatalog.product(for: product).name.prefix(1)))
                            .font(.system(size: size * 0.45, weight: .semibold))
                            .foregroundStyle(.primary)
                    )
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    /// Loads the bundled product icon PNG from `Bundle.module` (exposed for tests and custom menus).
    public static func bundledIcon(for product: FresnelProductID, dark: Bool = false) -> NSImage? {
        let resourceName: String
        switch product {
        case .muxbench:
            resourceName = "icon-muxbench"
        case .veildesk:
            resourceName = dark ? "icon-veildesk-dark" : "icon-veildesk-light"
        case .aria2flow:
            resourceName = "icon-aria2flow"
        }
        guard let url = Bundle.module.url(forResource: resourceName, withExtension: "png") else {
            return nil
        }
        return NSImage(contentsOf: url)
    }
}

/// Compact, tasteful, zero-network cross-promotion list displaying sibling FresnelWorks apps.
/// Designed for About windows, Settings tabs, and the "More Apps by FresnelWorks" sheet.
public struct FresnelMoreAppsSection: View {
    public let currentApp: FresnelProductID
    public let isChinese: Bool
    public let compact: Bool

    @State private var installedIDs: Set<FresnelProductID> = []

    public init(currentApp: FresnelProductID, isChinese: Bool = false, compact: Bool = true) {
        self.currentApp = currentApp
        self.isChinese = isChinese
        self.compact = compact
    }

    private var siblings: [FresnelProduct] {
        FresnelCatalog.otherProducts(excluding: currentApp)
    }

    public var body: some View {
        let theme = FresnelDesignTheme.forProduct(currentApp)

        VStack(alignment: .leading, spacing: compact ? FresnelSpacing.s2 : FresnelSpacing.s3) {
            HStack(spacing: 6) {
                FresnelMarkView(size: compact ? 13 : 15)
                Text(isChinese ? "菲涅尔工坊" : "FresnelWorks")
                    .font(theme.metaFont(size: compact ? 11 : 12, weight: .semibold))
                    .foregroundStyle(theme.palette.inkSecondary)
                Spacer()
                Button {
                    NSWorkspace.shared.open(FresnelBrand.websiteURL(ref: currentApp))
                } label: {
                    HStack(spacing: 3) {
                        Text("fresnelworks.com")
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 9, weight: .semibold))
                    }
                    .font(theme.monoFont(size: compact ? 10 : 10.5, weight: .medium))
                    .foregroundStyle(theme.palette.inkTertiary)
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: compact ? 6 : 8) {
                ForEach(siblings) { product in
                    FresnelSiblingAppRow(
                        product: product,
                        sourceApp: currentApp,
                        isChinese: isChinese,
                        isInstalled: installedIDs.contains(product.id),
                        compact: compact
                    )
                }
            }
        }
        .fresnelProductTheme(currentApp)
        .onAppear {
            refreshInstalledStatus()
        }
    }

    private func refreshInstalledStatus() {
        var found = Set<FresnelProductID>()
        for product in siblings where FresnelCatalog.installedApplicationURL(for: product) != nil {
            found.insert(product.id)
        }
        installedIDs = found
    }
}

private struct FresnelSiblingAppRow: View {
    let product: FresnelProduct
    let sourceApp: FresnelProductID
    let isChinese: Bool
    let isInstalled: Bool
    let compact: Bool

    @Environment(\.fresnelTheme) private var theme
    @State private var isHovered = false

    var body: some View {
        let productTheme = FresnelDesignTheme.forProduct(product.id)
        let cornerRadius = compact ? theme.geometry.radiusControl + 2 : theme.geometry.radiusSurface
        let rowShape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        Button {
            FresnelCatalog.openOrLearnMore(product, from: sourceApp)
        } label: {
            HStack(spacing: compact ? 10 : 12) {
                FresnelProductEmblem(product: product.id, size: compact ? 30 : 38)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(product.displayName(isChinese: isChinese))
                            .font(theme.bodyFont(size: compact ? 12 : 13, weight: .semibold))
                            .foregroundStyle(theme.palette.ink)

                        if let badge = product.badge(isChinese: isChinese) {
                            FresnelBadge(badge, tone: .neutral)
                        }
                    }

                    Text(product.tagline(isChinese: isChinese))
                        .font(theme.metaFont(size: compact ? 10.5 : 11.5, weight: .regular))
                        .foregroundStyle(theme.palette.inkSecondary)
                        .lineLimit(compact ? 1 : 2)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 6)

                HStack(spacing: 4) {
                    Text(
                        isInstalled
                            ? (isChinese ? "打开" : "Open")
                            : (isChinese ? "前往" : "View")
                    )
                    .font(theme.monoFont(size: 10.5, weight: .medium))

                    Image(systemName: isInstalled ? "arrow.forward" : "arrow.up.right")
                        .font(.system(size: 9, weight: .semibold))
                }
                .foregroundStyle(isInstalled ? productTheme.palette.accent : theme.palette.inkSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: theme.geometry.radiusControl, style: .continuous)
                        .fill(isHovered ? theme.palette.selection : Color.clear)
                )
            }
            .padding(.horizontal, compact ? 10 : 12)
            .padding(.vertical, compact ? 7 : 10)
            .background(
                rowShape.fill(isHovered ? theme.palette.raised : theme.palette.surface)
            )
            .overlay(
                rowShape.strokeBorder(
                    isHovered ? theme.palette.hairlineStrong : theme.palette.hairline,
                    lineWidth: theme.geometry.borderWidth
                )
            )
            .contentShape(rowShape)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(FresnelMotion.detent) {
                isHovered = hovering
            }
        }
    }
}

/// Standalone sheet/window view presented from Help → "More Apps by FresnelWorks…".
public struct FresnelMoreAppsWindowView: View {
    public let currentApp: FresnelProductID
    public let isChinese: Bool

    public init(currentApp: FresnelProductID, isChinese: Bool = false) {
        self.currentApp = currentApp
        self.isChinese = isChinese
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                FresnelMarkView(size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(FresnelBrand.studioName(isChinese: isChinese))
                        .font(.system(size: 17, weight: .semibold))
                    Text(
                        isChinese
                            ? "专注本地优先的原生桌面工具。"
                            : "Focused, native, local-first desktop software."
                    )
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Divider().opacity(0.5)

            FresnelMoreAppsSection(currentApp: currentApp, isChinese: isChinese, compact: false)

            Divider().opacity(0.5)

            HStack {
                Text(FresnelBrand.copyrightLine)
                    .font(.system(size: 10.5))
                    .foregroundStyle(.tertiary)
                Spacer()
                Button(isChinese ? "访问官网" : "Visit Website") {
                    NSWorkspace.shared.open(FresnelBrand.websiteURL(ref: currentApp))
                }
                .controlSize(.small)
            }
        }
        .padding(20)
        .frame(width: 460)
    }
}

/// Minimal inline brand signature for About panels and Settings footers.
public struct FresnelStudioSignatureView: View {
    public let currentApp: FresnelProductID
    public let isChinese: Bool

    public init(currentApp: FresnelProductID, isChinese: Bool = false) {
        self.currentApp = currentApp
        self.isChinese = isChinese
    }

    public var body: some View {
        Button {
            NSWorkspace.shared.open(FresnelBrand.websiteURL(ref: currentApp))
        } label: {
            HStack(spacing: 6) {
                FresnelMarkView(size: 13)
                Text(isChinese ? "由菲涅尔工坊打造" : "Crafted by FresnelWorks")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}
