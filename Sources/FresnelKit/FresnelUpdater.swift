import AppKit
import Foundation
import Observation
import Sparkle

/// Controls when `FresnelSparkleUpdater` is permitted to initialize Sparkle 2's updater controller.
public enum FresnelUpdateNetworkPolicy: Sendable, Equatable {
    /// Standard desktop policy: initializes Sparkle 2 on launch when the bundle has a valid
    /// `SUFeedURL` and 32-byte Base64 `SUPublicEDKey`.
    case automatic

    /// Strict zero-network / air-gap policy (used by VeilDesk and MuxBench Strict Offline Mode):
    /// NEVER instantiates `SPUStandardUpdaterController` at launch unless the user explicitly
    /// opts into automatic checks or manually clicks "Check for Updates…".
    /// Guarantees zero background DNS queries or outbound sockets on cold launch.
    case strictOfflineOptIn
}

/// Unified Sparkle 2 auto-updater manager shared across all FresnelWorks macOS applications.
///
/// Key properties:
/// - Validates `.app` bundle + HTTPS `SUFeedURL` + 32-byte Base64 Ed25519 `SUPublicEDKey` before activating Sparkle.
/// - Supports `.strictOfflineOptIn` with true lazy controller creation so air-gapped apps emit 0 network traffic on launch.
/// - Falls back cleanly via `fallbackCheckHandler` during local `swift run` or unsigned development builds.
@MainActor
@Observable
public final class FresnelSparkleUpdater {
    public nonisolated static let autoCheckDefaultsKey = "SUEnableAutomaticChecks"
    public nonisolated static let autoDownloadDefaultsKey = "SUAutomaticallyUpdate"

    public let policy: FresnelUpdateNetworkPolicy
    public let isSparkleConfigured: Bool

    /// True once `SPUStandardUpdaterController` has actually been constructed in this process lifetime.
    public private(set) var hasInstantiatedController: Bool = false

    /// True when Sparkle can actively perform signed in-place updates.
    public var isSparkleActive: Bool {
        isSparkleConfigured && !isHardOfflineLocked
    }

    public private(set) var canCheckForUpdates: Bool = true
    public private(set) var sessionManualChecks: Int = 0
    public private(set) var sessionAutoChecks: Int = 0

    public var sessionOutboundCheckCount: Int {
        sessionManualChecks + sessionAutoChecks
    }

    /// When true (e.g. MuxBench Strict Offline Mode), blocks even manual interactive Sparkle checks.
    public var isHardOfflineLocked: Bool = false {
        didSet {
            guard isHardOfflineLocked != oldValue else { return }
            if isHardOfflineLocked {
                applyDisabledAutoPreferences()
            }
        }
    }

    public var automaticallyChecksForUpdates: Bool {
        didSet {
            guard !isSyncingPreferences, automaticallyChecksForUpdates != oldValue else { return }
            defaults.set(automaticallyChecksForUpdates, forKey: autoCheckKey)
            if automaticallyChecksForUpdates && !isHardOfflineLocked && isSparkleConfigured {
                ensureControllerStartedIfConfigured()
            }
            updaterController?.updater.automaticallyChecksForUpdates = automaticallyChecksForUpdates
            if !automaticallyChecksForUpdates && automaticallyDownloadsUpdates {
                automaticallyDownloadsUpdates = false
            }
        }
    }

    public var automaticallyDownloadsUpdates: Bool {
        didSet {
            guard !isSyncingPreferences, automaticallyDownloadsUpdates != oldValue else { return }
            defaults.set(automaticallyDownloadsUpdates, forKey: autoDownloadKey)
            updaterController?.updater.automaticallyDownloadsUpdates = automaticallyDownloadsUpdates
        }
    }

    /// Optional fallback invoked when running unbundled (`swift run`) or without `SUPublicEDKey`.
    @ObservationIgnored public var fallbackCheckHandler: (@MainActor () -> Void)?
    /// Optional hook invoked when `isHardOfflineLocked` blocks a manual update check.
    @ObservationIgnored public var offlineBlockedHandler: (@MainActor () -> Void)?
    @ObservationIgnored public var logHandler: (@Sendable (String) -> Void)?

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let autoCheckKey: String
    @ObservationIgnored private let autoDownloadKey: String
    @ObservationIgnored private var updaterController: SPUStandardUpdaterController?
    @ObservationIgnored private var canCheckObservation: NSKeyValueObservation?
    @ObservationIgnored private var autoCheckObservation: NSKeyValueObservation?
    @ObservationIgnored private var isSyncingPreferences: Bool = false

    public init(
        policy: FresnelUpdateNetworkPolicy = .automatic,
        bundle: Bundle = .main,
        defaults: UserDefaults = .standard,
        autoCheckDefaultsKey: String = FresnelSparkleUpdater.autoCheckDefaultsKey,
        autoDownloadDefaultsKey: String = FresnelSparkleUpdater.autoDownloadDefaultsKey,
        isHardOfflineLocked: Bool = false,
        logHandler: (@Sendable (String) -> Void)? = nil
    ) {
        self.policy = policy
        self.defaults = defaults
        self.autoCheckKey = autoCheckDefaultsKey
        self.autoDownloadKey = autoDownloadDefaultsKey
        self.isHardOfflineLocked = isHardOfflineLocked
        self.logHandler = logHandler
        self.isSparkleConfigured = Self.hasValidSparkleConfiguration(bundle: bundle)

        let defaultAutoCheck: Bool = (policy == .automatic)
        let savedAutoCheck: Bool
        let savedAutoDownload: Bool
        if isHardOfflineLocked {
            savedAutoCheck = false
            savedAutoDownload = false
        } else {
            savedAutoCheck = defaults.object(forKey: autoCheckDefaultsKey) as? Bool ?? defaultAutoCheck
            savedAutoDownload = defaults.object(forKey: autoDownloadDefaultsKey) as? Bool ?? false
        }

        self.automaticallyChecksForUpdates = savedAutoCheck
        self.automaticallyDownloadsUpdates = savedAutoDownload

        // Crucial strict-offline guarantee:
        // In `.strictOfflineOptIn` mode, ONLY instantiate Sparkle on launch if the user has
        // explicitly opted into automatic checks. Otherwise zero Sparkle objects or network
        // sessions are created until the user clicks "Check for Updates…".
        let shouldStartAtLaunch: Bool
        switch policy {
        case .automatic:
            shouldStartAtLaunch = !isHardOfflineLocked && isSparkleConfigured
        case .strictOfflineOptIn:
            shouldStartAtLaunch = !isHardOfflineLocked && isSparkleConfigured && savedAutoCheck
        }

        if shouldStartAtLaunch {
            ensureControllerStartedIfConfigured()
            if savedAutoCheck {
                sessionAutoChecks += 1
            }
        }
    }

    /// Triggers an interactive update check via Sparkle 2, lazily starting Sparkle if needed.
    public func checkForUpdates() {
        if isHardOfflineLocked {
            offlineBlockedHandler?()
            return
        }

        if isSparkleConfigured {
            ensureControllerStartedIfConfigured()
            if let controller = updaterController {
                sessionManualChecks += 1
                logHandler?("Sparkle 2 interactive update check started")
                controller.checkForUpdates(nil)
                return
            }
        }

        fallbackCheckHandler?()
    }

    /// Applies a hard offline policy toggle (for apps with a Strict Offline / Air-Gapped switch).
    public func applyHardOfflinePolicy(_ locked: Bool) {
        isHardOfflineLocked = locked
    }

    private func applyDisabledAutoPreferences() {
        isSyncingPreferences = true
        automaticallyChecksForUpdates = false
        automaticallyDownloadsUpdates = false
        defaults.set(false, forKey: autoCheckKey)
        defaults.set(false, forKey: autoDownloadKey)
        updaterController?.updater.automaticallyChecksForUpdates = false
        updaterController?.updater.automaticallyDownloadsUpdates = false
        isSyncingPreferences = false
    }

    private func ensureControllerStartedIfConfigured() {
        guard updaterController == nil, isSparkleConfigured, !isHardOfflineLocked else { return }
        let controller = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
        self.updaterController = controller
        self.hasInstantiatedController = true

        let updater = controller.updater
        // Push our persisted opt-in policy into Sparkle immediately so strict-offline defaults hold.
        updater.automaticallyChecksForUpdates = automaticallyChecksForUpdates
        updater.automaticallyDownloadsUpdates = automaticallyDownloadsUpdates

        self.isSyncingPreferences = true
        self.canCheckForUpdates = updater.canCheckForUpdates
        self.isSyncingPreferences = false

        self.canCheckObservation = updater.observe(\.canCheckForUpdates, options: [.initial, .new]) { [weak self] upd, _ in
            let canCheck = upd.canCheckForUpdates
            Task { @MainActor [weak self] in
                self?.canCheckForUpdates = canCheck
            }
        }
        self.autoCheckObservation = updater.observe(\.automaticallyChecksForUpdates, options: [.new]) { [weak self] upd, _ in
            let auto = upd.automaticallyChecksForUpdates
            Task { @MainActor [weak self] in
                guard let self, self.automaticallyChecksForUpdates != auto else { return }
                self.isSyncingPreferences = true
                self.automaticallyChecksForUpdates = auto
                self.defaults.set(auto, forKey: self.autoCheckKey)
                self.isSyncingPreferences = false
            }
        }

        let feedURL = (Bundle.main.infoDictionary?["SUFeedURL"] as? String) ?? ""
        logHandler?("Sparkle 2 updater initialized (feed: \(feedURL), policy: \(policy))")
    }

    /// Returns true only when running from a bundled `.app` with an HTTPS/HTTP `SUFeedURL`
    /// and a valid 32-byte Base64 Ed25519 `SUPublicEDKey`.
    public nonisolated static func hasValidSparkleConfiguration(bundle: Bundle = .main) -> Bool {
        guard bundle.bundleURL.pathExtension.lowercased() == "app" else {
            return false
        }
        return hasValidSparkleInfoDictionary(bundle.infoDictionary)
    }

    /// Pure Info.plist validator (unit-testable without an `.app` bundle).
    public nonisolated static func hasValidSparkleInfoDictionary(_ info: [String: Any]?) -> Bool {
        guard let info,
              let feedString = info["SUFeedURL"] as? String,
              let feedURL = URL(string: feedString.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = feedURL.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              feedURL.host != nil else {
            return false
        }
        guard let rawKey = info["SUPublicEDKey"] as? String else {
            return false
        }
        let trimmedKey = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty,
              !trimmedKey.hasPrefix("__"),
              let keyData = Data(base64Encoded: trimmedKey),
              keyData.count == 32 else {
            return false
        }
        return true
    }
}
