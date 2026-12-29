import AppKit
import SwiftUI

/// Clickable external resource row displayed inside `FresnelAboutWindowView`.
public struct FresnelAboutLink: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let systemImage: String
    public let url: URL

    public init(
        id: String? = nil,
        title: String,
        subtitle: String,
        systemImage: String,
        url: URL
    ) {
        self.id = id ?? url.absoluteString
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.url = url
    }
}

/// Studio-unified, zero-network About window shared across FresnelWorks macOS apps.
/// Automatically inherits the product's icon, tagline, design tokens, and sibling apps list.
public struct FresnelAboutWindowView: View {
    public let product: FresnelProductID
    public let isChinese: Bool
    public let version: String
    public let build: String
    public let licenseSummary: String?
    public let licenseFootnote: String?
    public let licenseFootnoteURL: URL?
    public let links: [FresnelAboutLink]
    public let copyrightText: String

    @Environment(\.colorScheme) private var colorScheme

    public init(
        product: FresnelProductID,
        isChinese: Bool = false,
        version: String? = nil,
        build: String? = nil,
        licenseSummary: String? = nil,
        licenseFootnote: String? = nil,
        licenseFootnoteURL: URL? = nil,
        links: [FresnelAboutLink]? = nil,
        copyrightText: String? = nil
    ) {
        self.product = product
        self.isChinese = isChinese
        self.version = version
            ?? (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String)
            ?? "1.0.0"
        self.build = build
            ?? (Bundle.main.infoDictionary?["CFBundleVersion"] as? String)
            ?? "1"
        self.licenseSummary = licenseSummary
        self.licenseFootnote = licenseFootnote
        self.licenseFootnoteURL = licenseFootnoteURL
        self.links = links ?? Self.defaultLinks(for: product, isChinese: isChinese)
        self.copyrightText = copyrightText ?? FresnelBrand.copyrightLine
    }

    public static func defaultLinks(for product: FresnelProductID, isChinese: Bool) -> [FresnelAboutLink] {
        let meta = FresnelCatalog.product(for: product)
        let hostPath = meta.homepageURL.absoluteString
            .replacingOccurrences(of: "https://", with: "")
        var items: [FresnelAboutLink] = [
            FresnelAboutLink(
                title: isChinese ? "产品主页" : "Product Website",
                subtitle: hostPath,
                systemImage: "globe",
                url: meta.homepageURL
            )
        ]
        if let supportURL = URL(string: "mailto:\(FresnelBrand.supportEmail)") {
            items.append(
                FresnelAboutLink(
                    title: isChinese ? "技术支持" : "Support",
                    subtitle: FresnelBrand.supportEmail,
                    systemImage: "envelope",
                    url: supportURL
                )
            )
        }
        return items
    }

    public var body: some View {
        let meta = FresnelCatalog.product(for: product)
        let theme = FresnelDesignTheme.forProduct(product)

        VStack(spacing: 16) {
            VStack(spacing: 10) {
                FresnelProductEmblem(product: product, size: 74)
                    .shadow(color: .black.opacity(colorScheme == .dark ? 0.42 : 0.14), radius: 10, y: 4)

                VStack(spacing: 4) {
                    Text(isChinese ? "\(meta.name) · \(meta.nameZh)" : meta.name)
                        .font(theme.titleFont(size: 19))
                        .foregroundStyle(theme.palette.ink)

                    Text(isChinese ? "版本 \(version) (\(build))" : "Version \(version) (\(build))")
                        .font(theme.monoFont(size: 11.5, weight: .medium))
                        .foregroundStyle(theme.palette.inkSecondary)
                }

                if let licenseSummary, !licenseSummary.isEmpty {
                    FresnelBadge(licenseSummary, tone: .accent)
                }

                Text(meta.tagline(isChinese: isChinese))
                    .font(theme.bodyFont(size: 12))
                    .foregroundStyle(theme.palette.inkSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 10)
            }

            if !links.isEmpty {
                VStack(spacing: 6) {
                    ForEach(links) { link in
                        FresnelAboutLinkRow(link: link, theme: theme)
                    }
                }
            }

            Divider().opacity(0.45)

            FresnelMoreAppsSection(currentApp: product, isChinese: isChinese, compact: true)

            Divider().opacity(0.45)

            VStack(spacing: 5) {
                FresnelStudioSignatureView(currentApp: product, isChinese: isChinese)

                if let licenseFootnote, !licenseFootnote.isEmpty {
                    if let licenseFootnoteURL {
                        Button {
                            NSWorkspace.shared.open(licenseFootnoteURL)
                        } label: {
                            Text(licenseFootnote)
                                .font(theme.metaFont(size: 11, weight: .medium))
                                .foregroundStyle(theme.palette.accent)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text(licenseFootnote)
                            .font(theme.metaFont(size: 11, weight: .regular))
                            .foregroundStyle(theme.palette.inkSecondary)
                    }
                }

                Text(copyrightText)
                    .font(theme.microFont(size: 10.5, weight: .regular))
                    .foregroundStyle(theme.palette.inkTertiary)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 22)
        .padding(.bottom, 18)
        .frame(width: 400)
        .fresnelProductTheme(product)
    }
}

private struct FresnelAboutLinkRow: View {
    let link: FresnelAboutLink
    let theme: FresnelDesignTheme
    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: theme.geometry.radiusControl + 2, style: .continuous)

        Button {
            NSWorkspace.shared.open(link.url)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: link.systemImage)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(theme.palette.inkSecondary)
                    .frame(width: 22)

                VStack(alignment: .leading, spacing: 1) {
                    Text(link.title)
                        .font(theme.bodyFont(size: 12, weight: .medium))
                        .foregroundStyle(theme.palette.ink)
                    Text(link.subtitle)
                        .font(theme.monoFont(size: 10.5, weight: .regular))
                        .foregroundStyle(theme.palette.inkSecondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(theme.palette.inkTertiary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(shape.fill(isHovered ? theme.palette.raised : theme.palette.surface))
            .overlay(
                shape.strokeBorder(
                    isHovered ? theme.palette.hairlineStrong : theme.palette.hairline,
                    lineWidth: theme.geometry.borderWidth
                )
            )
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(FresnelMotion.detent) {
                isHovered = hovering
            }
        }
    }
}
