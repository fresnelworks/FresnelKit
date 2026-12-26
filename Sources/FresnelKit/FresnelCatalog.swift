import AppKit
import Foundation

/// Canonical identifiers for every FresnelWorks desktop application.
public enum FresnelProductID: String, CaseIterable, Codable, Sendable, Identifiable {
    case muxbench
    case veildesk
    case aria2flow

    public var id: String { rawValue }
}

/// Static, zero-network metadata for an application in the FresnelWorks suite.
public struct FresnelProduct: Identifiable, Hashable, Sendable {
    public let id: FresnelProductID
    public let name: String
    public let nameZh: String
    public let bundleIdentifier: String
    public let legacyBundleIdentifiers: [String]
    public let homepageURL: URL
    public let taglineEn: String
    public let taglineZh: String
    public let categoryEn: String
    public let categoryZh: String
    public let badgeEn: String?
    public let badgeZh: String?
    public let isOpenSource: Bool
    public let platforms: [String]
    /// Production 32-byte raw Ed25519 public key (Base64) for verifying offline signed certificates,
    /// or `nil` for open-source products without licensing.
    public let licensePublicKeyBase64: String?

    public func displayName(isChinese: Bool) -> String {
        isChinese ? nameZh : name
    }

    public func tagline(isChinese: Bool) -> String {
        isChinese ? taglineZh : taglineEn
    }

    public func category(isChinese: Bool) -> String {
        isChinese ? categoryZh : categoryEn
    }

    public func badge(isChinese: Bool) -> String? {
        isChinese ? badgeZh : badgeEn
    }

    /// Returns the product homepage URL tagged with `?ref=<source>` for privacy-friendly referral attribution.
    public func referralURL(from source: FresnelProductID) -> URL {
        var components = URLComponents(url: homepageURL, resolvingAgainstBaseURL: false)
        var items = components?.queryItems ?? []
        items.removeAll { $0.name == "ref" }
        items.append(URLQueryItem(name: "ref", value: source.rawValue))
        components?.queryItems = items
        return components?.url ?? homepageURL
    }
}

/// Zero-network catalog of FresnelWorks products.
/// All metadata is statically compiled in—no background JSON fetches are ever made.
public enum FresnelCatalog {
    public static let allProducts: [FresnelProduct] = [
        FresnelProduct(
            id: .muxbench,
            name: "MuxBench",
            nameZh: "汇测",
            bundleIdentifier: "com.fresnelworks.muxbench",
            legacyBundleIdentifiers: ["app.muxbench.mac"],
            homepageURL: URL(string: "https://fresnelworks.com/muxbench")!,
            taglineEn: "Native hardware telemetry workbench for UART, BLE, CAN/DBC, Modbus & FFT.",
            taglineZh: "原生硬件遥测工作台：串口、BLE、CAN/DBC、Modbus 与实时 FFT。",
            categoryEn: "Developer Tools",
            categoryZh: "硬件开发工具",
            badgeEn: "macOS",
            badgeZh: "macOS",
            isOpenSource: false,
            platforms: ["macOS"],
            licensePublicKeyBase64: "DmHdYcwjXgrASlUvvH63bHdqXWeAsHEvIyeXkUOuwUU="
        ),
        FresnelProduct(
            id: .veildesk,
            name: "VeilDesk",
            nameZh: "隐案",
            bundleIdentifier: "com.fresnelworks.veildesk",
            legacyBundleIdentifiers: ["app.veildesk.macos"],
            homepageURL: URL(string: "https://fresnelworks.com/veildesk")!,
            taglineEn: "Zero-network reversible document, PDF & screenshot redaction workbench for AI workflows.",
            taglineZh: "零联网可逆文档/PDF/截图脱敏工作台，安全对接 AI 并原位还原。",
            categoryEn: "Privacy & Compliance",
            categoryZh: "隐私与文档脱敏",
            badgeEn: "Offline",
            badgeZh: "零联网",
            isOpenSource: false,
            platforms: ["macOS", "Windows", "CLI"],
            licensePublicKeyBase64: "nHBLbn33z3IDWRY/e6+5G9LG0SkH5tNuiTOWLfWv5rU="
        ),
        FresnelProduct(
            id: .aria2flow,
            name: "Aria2Flow",
            nameZh: "轻流",
            bundleIdentifier: "com.fresnelworks.aria2flow",
            legacyBundleIdentifiers: ["io.github.natelindev.Aria2Flow"],
            homepageURL: URL(string: "https://fresnelworks.com/aria2flow")!,
            taglineEn: "Clean native macOS client for local and remote HTTPS/WSS aria2 servers.",
            taglineZh: "轻量优雅的原生 macOS aria2 客户端，支持本地与远程 HTTPS/WSS。",
            categoryEn: "Utilities",
            categoryZh: "效率工具",
            badgeEn: "Open Source",
            badgeZh: "开源免费",
            isOpenSource: true,
            platforms: ["macOS"],
            licensePublicKeyBase64: nil
        )
    ]

    public static func product(for id: FresnelProductID) -> FresnelProduct {
        allProducts.first { $0.id == id }!
    }

    public static func otherProducts(excluding current: FresnelProductID) -> [FresnelProduct] {
        allProducts.filter { $0.id != current }
    }

    /// Checks locally via LaunchServices whether the sibling app is already installed on this Mac.
    /// Completely offline—never touches the network.
    @MainActor
    public static func installedApplicationURL(for product: FresnelProduct) -> URL? {
        let workspace = NSWorkspace.shared
        for bundleID in [product.bundleIdentifier] + product.legacyBundleIdentifiers {
            if let url = workspace.urlForApplication(withBundleIdentifier: bundleID) {
                return url
            }
        }
        return nil
    }

    /// Opens the installed sibling app directly, or opens its tagged website URL in the default browser.
    @MainActor
    public static func openOrLearnMore(_ product: FresnelProduct, from source: FresnelProductID) {
        if let appURL = installedApplicationURL(for: product) {
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            NSWorkspace.shared.openApplication(at: appURL, configuration: config)
        } else {
            NSWorkspace.shared.open(product.referralURL(from: source))
        }
    }
}
