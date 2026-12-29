import SwiftUI

/// Core brand constants and native vector mark for FresnelWorks.
public enum FresnelBrand {
    public static let studioName = "FresnelWorks"
    public static let studioNameZh = "菲涅尔工坊"

    public static func studioName(isChinese: Bool) -> String {
        isChinese ? studioNameZh : studioName
    }
    public static let domain = "fresnelworks.com"
    public static let websiteURL = URL(string: "https://fresnelworks.com")!
    public static let licenseServerURL = URL(string: "https://license.fresnelworks.com")!
    public static let githubOrgURL = URL(string: "https://github.com/fresnelworks")!
    public static let supportEmail = "hi@fresnelworks.com"
    public static let copyrightLine = "Copyright © 2026 FresnelWorks. All rights reserved."

    /// Refracted vermilion optical coating accent used on the right prism facet.
    public static let accentLight = Color(red: 0.769, green: 0.275, blue: 0.106) // #C4461B
    public static let accentDark = Color(red: 0.910, green: 0.416, blue: 0.227)  // #E86A3A

    public static func websiteURL(ref source: FresnelProductID) -> URL {
        var components = URLComponents(url: websiteURL, resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "ref", value: source.rawValue)]
        return components?.url ?? websiteURL
    }
}

/// Pure geometric SwiftUI vector rendering of FresnelWorks Concept A ("Stepped Prism F").
/// Uses zero raster assets and stays razor-sharp at any scale from 14pt menu icons to Retina displays.
public struct FresnelMarkView: View {
    public var size: CGFloat
    public var monochrome: Bool

    @Environment(\.colorScheme) private var colorScheme

    public init(size: CGFloat = 20, monochrome: Bool = false) {
        self.size = size
        self.monochrome = monochrome
    }

    public var body: some View {
        Canvas { context, canvasSize in
            let scaleX = canvasSize.width / 64.0
            let scaleY = canvasSize.height / 64.0

            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: x * scaleX, y: y * scaleY)
            }

            let primaryColor: Color = monochrome
                ? .primary
                : (colorScheme == .dark ? Color(white: 0.97) : Color(red: 0.067, green: 0.071, blue: 0.082))

            let accentColor: Color = monochrome
                ? .primary
                : (colorScheme == .dark ? FresnelBrand.accentDark : FresnelBrand.accentLight)

            var mainPath = Path()
            // Top stepped optical beam
            mainPath.move(to: pt(12, 10))
            mainPath.addLine(to: pt(52, 10))
            mainPath.addLine(to: pt(44, 20))
            mainPath.addLine(to: pt(12, 20))
            mainPath.closeSubpath()

            // Middle refracted Fresnel bar
            mainPath.move(to: pt(12, 27))
            mainPath.addLine(to: pt(41, 27))
            mainPath.addLine(to: pt(34, 36))
            mainPath.addLine(to: pt(12, 36))
            mainPath.closeSubpath()

            // Lower prism stem with stepped foot bevel
            mainPath.move(to: pt(12, 43))
            mainPath.addLine(to: pt(24, 43))
            mainPath.addLine(to: pt(24, 50))
            mainPath.addLine(to: pt(17, 56))
            mainPath.addLine(to: pt(12, 56))
            mainPath.closeSubpath()

            context.fill(mainPath, with: .color(primaryColor))

            // Right optical prism facet
            var facetPath = Path()
            facetPath.move(to: pt(45, 27))
            facetPath.addLine(to: pt(52, 27))
            facetPath.addLine(to: pt(45, 36))
            facetPath.addLine(to: pt(38, 36))
            facetPath.closeSubpath()

            context.fill(facetPath, with: .color(accentColor))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
