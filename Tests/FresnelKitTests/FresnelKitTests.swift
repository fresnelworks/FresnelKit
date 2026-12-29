import Foundation
import XCTest
@testable import FresnelKit

final class FresnelKitTests: XCTestCase {
    func testCatalogExcludesCurrentApp() {
        for current in FresnelProductID.allCases {
            let others = FresnelCatalog.otherProducts(excluding: current)
            XCTAssertEqual(others.count, FresnelCatalog.allProducts.count - 1)
            XCTAssertFalse(others.contains(where: { $0.id == current }))
        }
    }

    func testReferralURLAppendsSourceQueryParam() {
        let mux = FresnelCatalog.product(for: .muxbench)
        let refFromAria = mux.referralURL(from: .aria2flow)
        XCTAssertEqual(refFromAria.absoluteString, "https://fresnelworks.com/muxbench?ref=aria2flow")

        let aria = FresnelCatalog.product(for: .aria2flow)
        let refFromVeil = aria.referralURL(from: .veildesk)
        XCTAssertEqual(refFromVeil.absoluteString, "https://fresnelworks.com/aria2flow?ref=veildesk")
    }

    func testBundleIdentifiersUseUnifiedFresnelWorksNamespace() {
        XCTAssertEqual(FresnelCatalog.product(for: .muxbench).bundleIdentifier, "com.fresnelworks.muxbench")
        XCTAssertEqual(FresnelCatalog.product(for: .veildesk).bundleIdentifier, "com.fresnelworks.veildesk")
        XCTAssertEqual(FresnelCatalog.product(for: .aria2flow).bundleIdentifier, "com.fresnelworks.aria2flow")
    }

    func testChineseProductNamesPresentForAllProducts() {
        XCTAssertEqual(FresnelBrand.studioNameZh, "菲涅尔工坊")
        XCTAssertEqual(FresnelBrand.studioName(isChinese: true), "菲涅尔工坊")
        XCTAssertEqual(FresnelCatalog.product(for: .muxbench).nameZh, "汇测")
        XCTAssertEqual(FresnelCatalog.product(for: .muxbench).displayName(isChinese: true), "汇测")
        XCTAssertEqual(FresnelCatalog.product(for: .veildesk).nameZh, "隐案")
        XCTAssertEqual(FresnelCatalog.product(for: .veildesk).displayName(isChinese: true), "隐案")
        XCTAssertEqual(FresnelCatalog.product(for: .aria2flow).nameZh, "轻流")
        XCTAssertEqual(FresnelCatalog.product(for: .aria2flow).displayName(isChinese: true), "轻流")
    }

    func testSparkleInfoDictionaryValidation() {
        let validKey = Data(repeating: 0xAB, count: 32).base64EncodedString()

        XCTAssertTrue(FresnelSparkleUpdater.hasValidSparkleInfoDictionary([
            "SUFeedURL": "https://fresnelworks.com/veildesk/appcast.xml",
            "SUPublicEDKey": validKey
        ]))

        // Placeholder key must be rejected
        XCTAssertFalse(FresnelSparkleUpdater.hasValidSparkleInfoDictionary([
            "SUFeedURL": "https://fresnelworks.com/aria2flow/appcast.xml",
            "SUPublicEDKey": "__SPARKLE_EDKEY__"
        ]))

        // Wrong key length must be rejected
        XCTAssertFalse(FresnelSparkleUpdater.hasValidSparkleInfoDictionary([
            "SUFeedURL": "https://fresnelworks.com/muxbench/appcast.xml",
            "SUPublicEDKey": Data(repeating: 0x01, count: 16).base64EncodedString()
        ]))

        // Non-HTTP(S) scheme must be rejected
        XCTAssertFalse(FresnelSparkleUpdater.hasValidSparkleInfoDictionary([
            "SUFeedURL": "file:///tmp/appcast.xml",
            "SUPublicEDKey": validKey
        ]))
    }

    @MainActor
    func testStrictOfflineOptInDoesNotInstantiateSparkleOnLaunch() {
        let suiteName = "com.fresnelworks.fresnelkit.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let updater = FresnelSparkleUpdater(
            policy: .strictOfflineOptIn,
            defaults: defaults
        )

        XCTAssertFalse(updater.automaticallyChecksForUpdates)
        XCTAssertFalse(updater.automaticallyDownloadsUpdates)
        XCTAssertFalse(updater.hasInstantiatedController)
        XCTAssertEqual(updater.sessionOutboundCheckCount, 0)
    }

    @MainActor
    func testHardOfflineLockBlocksManualCheckAndInvokesHandler() {
        let suiteName = "com.fresnelworks.fresnelkit.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let updater = FresnelSparkleUpdater(
            policy: .automatic,
            defaults: defaults,
            isHardOfflineLocked: true
        )

        var blocked = false
        updater.offlineBlockedHandler = { blocked = true }
        updater.checkForUpdates()

        XCTAssertTrue(blocked)
        XCTAssertFalse(updater.hasInstantiatedController)
        XCTAssertEqual(updater.sessionOutboundCheckCount, 0)
    }

    func testBundledRealAppIconsAndProductionPublicKeysPresent() {
        for product in FresnelProductID.allCases {
            XCTAssertNotNil(FresnelProductEmblem.bundledIcon(for: product, dark: false), "Missing light icon for \(product)")
            XCTAssertNotNil(FresnelProductEmblem.bundledIcon(for: product, dark: true), "Missing dark icon for \(product)")
        }

        let muxKey = FresnelCatalog.product(for: .muxbench).licensePublicKeyBase64.flatMap { Data(base64Encoded: $0) }
        XCTAssertEqual(muxKey?.count, 32)
        let veilKey = FresnelCatalog.product(for: .veildesk).licensePublicKeyBase64.flatMap { Data(base64Encoded: $0) }
        XCTAssertEqual(veilKey?.count, 32)
        XCTAssertNil(FresnelCatalog.product(for: .aria2flow).licensePublicKeyBase64)
    }

    func testDesignSystemDefinesFourDistinctProductPersonalities() {
        let themes = FresnelThemeID.allCases.map(FresnelDesignTheme.init(id:))
        XCTAssertEqual(themes.count, 4)

        // Each product must have a distinct physical control grammar
        let styles = Set(themes.map(\.geometry.controlStyle))
        XCTAssertEqual(styles.count, 4)

        // Distinct default polarities: MuxBench & VeilDesk dark nocturnal vs Studio & Aria2Flow light
        XCTAssertEqual(FresnelDesignTheme.muxbench.preferredColorScheme, .dark)
        XCTAssertEqual(FresnelDesignTheme.veildesk.preferredColorScheme, .dark)
        XCTAssertEqual(FresnelDesignTheme.studio.preferredColorScheme, .light)
        XCTAssertEqual(FresnelDesignTheme.aria2flow.preferredColorScheme, .light)

        // Distinct corner radius hierarchy: MuxBench sharpest, Aria2Flow softest porcelain squircle
        XCTAssertLessThan(
            FresnelDesignTheme.muxbench.geometry.radiusSurface,
            FresnelDesignTheme.aria2flow.geometry.radiusSurface
        )
        XCTAssertEqual(FresnelDesignTheme.forProduct(.muxbench).id, .muxbench)
        XCTAssertEqual(FresnelDesignTheme.forProduct(.veildesk).id, .veildesk)
        XCTAssertEqual(FresnelDesignTheme.forProduct(.aria2flow).id, .aria2flow)
    }

    func testDefaultAboutLinksPresentForAllProducts() {
        for product in FresnelProductID.allCases {
            let linksEn = FresnelAboutWindowView.defaultLinks(for: product, isChinese: false)
            let linksZh = FresnelAboutWindowView.defaultLinks(for: product, isChinese: true)
            XCTAssertGreaterThanOrEqual(linksEn.count, 2)
            XCTAssertEqual(linksEn.count, linksZh.count)
            XCTAssertEqual(linksEn.first?.url, FresnelCatalog.product(for: product).homepageURL)
        }
    }
}
