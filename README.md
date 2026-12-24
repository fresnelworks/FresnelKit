# FresnelKit

Shared MIT-licensed Swift package for **FresnelWorks** native macOS applications (`MuxBench`, `VeilDesk`, `Aria2Flow`).

## Modules & Guarantees

- **`FresnelBrand` & `FresnelMarkView`**: Pure vector SwiftUI rendering of the FresnelWorks Concept A ("Stepped Prism F") mark.
- **`FresnelCatalog`**: Zero-network static catalog of all FresnelWorks apps with local LaunchServices (`NSWorkspace`) installed-app detection and `?ref=<app>` attribution.
- **`FresnelSparkleUpdater`**: Unified Sparkle 2 controller supporting both `.automatic` and `.strictOfflineOptIn` (true lazy instantiation—guarantees zero outbound DNS/socket traffic on cold launch for air-gapped apps like VeilDesk).
- **`FresnelMoreAppsSection` / `FresnelMoreAppsWindowView`**: Tasteful, native macOS cross-promotion views for About windows, Settings tabs, and Help menus.

## Usage

```swift
// Local development (sibling checkout)
.package(path: "../FresnelWorks/FresnelKit")

// Production (after pushing to GitHub)
// .package(url: "https://github.com/fresnelworks/FresnelKit.git", from: "1.0.0")
```
