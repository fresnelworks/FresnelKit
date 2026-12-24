import SwiftUI

/// Lightweight native SwiftUI vector emblems for each FresnelWorks product.
/// Zero external network requests, sharp on all Retina displays.
public struct FresnelProductEmblem: View {
    public let product: FresnelProductID
    public var size: CGFloat

    public init(product: FresnelProductID, size: CGFloat = 34) {
        self.product = product
        self.size = size
    }

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                .fill(backgroundGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                        .strokeBorder(.white.opacity(0.16), lineWidth: 0.75)
                )

            Image(systemName: symbolName)
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var symbolName: String {
        switch product {
        case .muxbench:
            return "waveform.path.ecg"
        case .veildesk:
            return "eye.slash.fill"
        case .aria2flow:
            return "arrow.down.circle.fill"
        }
    }

    private var backgroundGradient: LinearGradient {
        switch product {
        case .muxbench:
            return LinearGradient(
                colors: [Color(red: 0.10, green: 0.16, blue: 0.24), Color(red: 0.06, green: 0.42, blue: 0.56)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .veildesk:
            return LinearGradient(
                colors: [Color(red: 0.14, green: 0.15, blue: 0.19), Color(red: 0.28, green: 0.31, blue: 0.38)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .aria2flow:
            return LinearGradient(
                colors: [Color(red: 0.11, green: 0.32, blue: 0.76), Color(red: 0.09, green: 0.55, blue: 0.86)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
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
        VStack(alignment: .leading, spacing: compact ? 8 : 10) {
            HStack(spacing: 6) {
                FresnelMarkView(size: compact ? 13 : 15)
                Text(isChinese ? "同工作室出品 · FresnelWorks" : "Also by FresnelWorks")
                    .font(.system(size: compact ? 11 : 12.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    NSWorkspace.shared.open(FresnelBrand.websiteURL(ref: currentApp))
                } label: {
                    HStack(spacing: 3) {
                        Text("fresnelworks.com")
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 9, weight: .semibold))
                    }
                    .font(.system(size: compact ? 10.5 : 11, weight: .medium))
                    .foregroundStyle(.secondary)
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

    @State private var isHovered = false

    var body: some View {
        Button {
            FresnelCatalog.openOrLearnMore(product, from: sourceApp)
        } label: {
            HStack(spacing: compact ? 10 : 12) {
                FresnelProductEmblem(product: product.id, size: compact ? 30 : 38)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(product.name)
                            .font(.system(size: compact ? 12 : 13, weight: .semibold))
                            .foregroundStyle(.primary)

                        if let badge = product.badge(isChinese: isChinese) {
                            Text(badge)
                                .font(.system(size: 9.5, weight: .medium))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1.5)
                                .background(
                                    Capsule()
                                        .fill(Color.primary.opacity(0.06))
                                )
                        }
                    }

                    Text(product.tagline(isChinese: isChinese))
                        .font(.system(size: compact ? 10.5 : 11.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(compact ? 1 : 2)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 6)

                HStack(spacing: 3) {
                    Text(
                        isInstalled
                            ? (isChinese ? "打开" : "Open")
                            : (isChinese ? "了解" : "View")
                    )
                    .font(.system(size: 10.5, weight: .medium))

                    Image(systemName: isInstalled ? "arrow.forward.circle" : "arrow.up.right")
                        .font(.system(size: 9.5, weight: .semibold))
                }
                .foregroundStyle(isInstalled ? Color.accentColor : Color.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(isHovered ? Color.primary.opacity(0.09) : Color.primary.opacity(0.05))
                )
            }
            .padding(.horizontal, compact ? 10 : 12)
            .padding(.vertical, compact ? 7 : 10)
            .background(
                RoundedRectangle(cornerRadius: compact ? 9 : 11, style: .continuous)
                    .fill(isHovered ? Color.primary.opacity(0.055) : Color.primary.opacity(0.028))
            )
            .overlay(
                RoundedRectangle(cornerRadius: compact ? 9 : 11, style: .continuous)
                    .strokeBorder(Color.primary.opacity(isHovered ? 0.12 : 0.07), lineWidth: 0.75)
            )
            .contentShape(RoundedRectangle(cornerRadius: compact ? 9 : 11, style: .continuous))
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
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
                    Text(FresnelBrand.studioName)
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
                Text(isChinese ? "由 FresnelWorks 打造" : "Crafted by FresnelWorks")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}
