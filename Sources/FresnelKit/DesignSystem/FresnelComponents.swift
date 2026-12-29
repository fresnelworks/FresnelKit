import AppKit
import SwiftUI

// MARK: - Surfaces & Recessed Wells

/// Primary elevated work surface adapting materiality to the active product theme:
/// - Machined (MuxBench): top specular chamfer + crisp 1px anodized seam
/// - Folio (VeilDesk): pure archival paper sheet with taut hairline rule
/// - Porcelain (Aria2Flow): glazed continuous squircle with whisper-quiet ambient depth
/// - Architectural (Studio): calm stone slab with precise structural hairline
public struct FresnelSurface<Content: View>: View {
    @Environment(\.fresnelTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    public var padding: CGFloat
    public var elevated: Bool
    private let content: () -> Content

    public init(
        padding: CGFloat = FresnelSpacing.s4,
        elevated: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.padding = padding
        self.elevated = elevated
        self.content = content
    }

    public var body: some View {
        let radius = theme.geometry.radiusSurface
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)

        content()
            .padding(padding)
            .background {
                if theme.geometry.controlStyle == .folio {
                    ZStack {
                        shape.fill(.ultraThinMaterial)
                        shape.fill((elevated ? theme.palette.raised : theme.palette.surface).opacity(colorScheme == .dark ? 0.58 : 0.72))
                    }
                } else {
                    shape.fill(elevated ? theme.palette.raised : theme.palette.surface)
                }
            }
            .overlay(alignment: .top) {
                if theme.geometry.controlStyle == .machined || theme.geometry.controlStyle == .porcelain || theme.geometry.controlStyle == .folio {
                    shape
                        .strokeBorder(
                            LinearGradient(
                                colors: [theme.palette.bevelTop, Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            ),
                            lineWidth: max(0.75, theme.geometry.borderWidth)
                        )
                        .allowsHitTesting(false)
                }
            }
            .overlay {
                if theme.geometry.borderWidth > 0 {
                    shape.strokeBorder(theme.palette.hairline, lineWidth: theme.geometry.borderWidth)
                }
            }
            .shadow(
                color: surfaceShadowColor,
                radius: surfaceShadowRadius,
                y: surfaceShadowY
            )
    }

    private var surfaceShadowColor: Color {
        switch theme.geometry.controlStyle {
        case .porcelain:
            return Color.black.opacity(colorScheme == .dark ? 0.28 : 0.055)
        case .folio:
            return Color.black.opacity(colorScheme == .dark ? 0.44 : 0.08)
        case .machined:
            return Color.black.opacity(colorScheme == .dark ? 0.34 : 0.04)
        case .architectural:
            return Color.black.opacity(colorScheme == .dark ? 0.20 : 0.025)
        }
    }

    private var surfaceShadowRadius: CGFloat {
        switch theme.geometry.controlStyle {
        case .porcelain, .folio: return elevated ? 18 : 10
        case .machined: return elevated ? 8 : 3
        case .architectural: return elevated ? 6 : 2
        }
    }

    private var surfaceShadowY: CGFloat {
        switch theme.geometry.controlStyle {
        case .porcelain: return elevated ? 6 : 2
        case .machined, .folio, .architectural: return 1
        }
    }
}

/// Recessed optical cavity used for oscilloscope traces, hex dumps, code blocks, and document trays.
public struct FresnelWell<Content: View>: View {
    @Environment(\.fresnelTheme) private var theme

    public var padding: CGFloat
    private let content: () -> Content

    public init(
        padding: CGFloat = FresnelSpacing.s3,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.padding = padding
        self.content = content
    }

    public var body: some View {
        let radius = min(14, max(4, theme.geometry.radiusControl))
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)

        content()
            .padding(padding)
            .background(shape.fill(theme.palette.well))
            .overlay(
                shape.strokeBorder(theme.palette.hairline, lineWidth: max(0.75, theme.geometry.borderWidth))
            )
    }
}

/// Crisp 1px structural divider calibrated to the active theme hairline.
public struct FresnelHairline: View {
    @Environment(\.fresnelTheme) private var theme
    public var strong: Bool

    public init(strong: Bool = false) {
        self.strong = strong
    }

    public var body: some View {
        Rectangle()
            .fill(strong ? theme.palette.hairlineStrong : theme.palette.hairline)
            .frame(height: 1)
    }
}

// MARK: - Buttons

public enum FresnelButtonRole: Sendable, Equatable {
    case primary
    case secondary
    case ghost
    case destructive
}

public enum FresnelControlSize: Sendable, Equatable {
    case regular
    case compact
}

/// Tactile button style adapting corner geometry, fill polarity, specular rim, and press detent
/// to the active FresnelWorks product theme.
public struct FresnelButtonStyle: ButtonStyle {
    public var role: FresnelButtonRole
    public var size: FresnelControlSize

    public init(_ role: FresnelButtonRole = .primary, size: FresnelControlSize = .regular) {
        self.role = role
        self.size = size
    }

    public func makeBody(configuration: Configuration) -> some View {
        FresnelButtonBody(configuration: configuration, role: role, size: size)
    }
}

private struct FresnelButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let role: FresnelButtonRole
    let size: FresnelControlSize

    @Environment(\.fresnelTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovering = false

    private var hPad: CGFloat { size == .compact ? 10 : 14 }
    private var vPad: CGFloat { size == .compact ? 5 : 7.5 }
    private var fontSize: CGFloat { size == .compact ? 11.5 : 12.5 }

    private var cornerRadius: CGFloat {
        switch theme.geometry.controlStyle {
        case .porcelain, .architectural: return 999
        case .machined: return theme.geometry.radiusControl
        case .folio: return theme.geometry.radiusControl
        }
    }

    private var backgroundColor: Color {
        switch role {
        case .primary:
            return isHovering ? theme.palette.primaryActionHover : theme.palette.primaryAction
        case .secondary:
            if configuration.isPressed { return theme.palette.selection }
            return isHovering ? theme.palette.raised : theme.palette.surface
        case .ghost:
            if configuration.isPressed { return theme.palette.selection }
            return isHovering ? theme.palette.selection : Color.clear
        case .destructive:
            return theme.palette.statusDanger.opacity(isHovering ? 0.90 : 1.0)
        }
    }

    private var foregroundColor: Color {
        switch role {
        case .primary:
            return theme.palette.primaryActionInk
        case .secondary:
            return theme.palette.ink
        case .ghost:
            return isHovering ? theme.palette.ink : theme.palette.inkSecondary
        case .destructive:
            return Color.white
        }
    }

    private var borderColor: Color {
        switch role {
        case .primary:
            return theme.geometry.controlStyle == .machined ? theme.palette.bevelTop : Color.clear
        case .secondary:
            return isHovering ? theme.palette.hairlineStrong : theme.palette.hairline
        case .ghost:
            return Color.clear
        case .destructive:
            return Color.clear
        }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let pressScale: CGFloat = theme.geometry.controlStyle == .porcelain ? 0.965 : 0.982

        configuration.label
            .font(.system(size: fontSize, weight: role == .primary ? .semibold : .medium))
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, hPad)
            .padding(.vertical, vPad)
            .background(shape.fill(backgroundColor))
            .overlay(shape.strokeBorder(borderColor, lineWidth: theme.geometry.borderWidth))
            .opacity(isEnabled ? (configuration.isPressed ? 0.90 : 1.0) : 0.42)
            .scaleEffect(configuration.isPressed ? pressScale : 1.0)
            .contentShape(shape)
            .onHover { isHovering = $0 }
            .animation(FresnelMotion.instant, value: configuration.isPressed)
            .animation(FresnelMotion.detent, value: isHovering)
    }
}

// MARK: - Segmented Control

/// Product-adaptive segmented switcher:
/// - Machined (MuxBench): engraved recessed bay with raised metallic active cap
/// - Folio (VeilDesk): hairline rail with crisp ink indicator underline
/// - Porcelain (Aria2Flow): sliding ceramic capsule with soft depth
/// - Architectural (Studio): solid high-contrast ledger block
public struct FresnelSegmentedControl<Item: Hashable & Identifiable>: View {
    @Environment(\.fresnelTheme) private var theme
    @Namespace private var activeNamespace

    public let items: [Item]
    @Binding public var selection: Item
    public let label: (Item) -> String

    public init(
        items: [Item],
        selection: Binding<Item>,
        label: @escaping (Item) -> String
    ) {
        self.items = items
        self._selection = selection
        self.label = label
    }

    public var body: some View {
        let outerRadius: CGFloat = (theme.geometry.controlStyle == .porcelain || theme.geometry.controlStyle == .architectural)
            ? 999
            : theme.geometry.radiusControl + 2

        HStack(spacing: theme.geometry.controlStyle == .folio ? 12 : 2) {
            ForEach(items) { item in
                let selected = selection == item
                Button {
                    withAnimation(FresnelMotion.detent) {
                        selection = item
                    }
                } label: {
                    VStack(spacing: 4) {
                        Text(label(item))
                            .font(.system(size: 11.5, weight: selected ? .semibold : .medium))
                            .foregroundStyle(selected ? activeTextColor : theme.palette.inkSecondary)
                            .padding(.horizontal, theme.geometry.controlStyle == .folio ? 4 : 10)
                            .padding(.vertical, theme.geometry.controlStyle == .folio ? 5 : 5)
                            .background {
                                if selected && theme.geometry.controlStyle != .folio {
                                    activePillBackground
                                        .matchedGeometryEffect(id: "fresnel-seg", in: activeNamespace)
                                }
                            }

                        if theme.geometry.controlStyle == .folio {
                            Rectangle()
                                .fill(selected ? theme.palette.ink : Color.clear)
                                .frame(height: 1.5)
                                .matchedGeometryEffect(
                                    id: selected ? "fresnel-folio-rule" : "idle-\(item.id)",
                                    in: activeNamespace
                                )
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(theme.geometry.controlStyle == .folio ? 0 : 3)
        .background {
            if theme.geometry.controlStyle != .folio {
                RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                    .fill(theme.palette.well)
                    .overlay(
                        RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                            .strokeBorder(theme.palette.hairline, lineWidth: theme.geometry.borderWidth)
                    )
            }
        }
    }

    private var activeTextColor: Color {
        switch theme.geometry.controlStyle {
        case .architectural:
            return theme.palette.primaryActionInk
        case .porcelain:
            return theme.palette.accent
        case .machined, .folio:
            return theme.palette.ink
        }
    }

    @ViewBuilder
    private var activePillBackground: some View {
        switch theme.geometry.controlStyle {
        case .porcelain:
            Capsule()
                .fill(theme.palette.raised)
                .shadow(color: .black.opacity(0.08), radius: 3, y: 1)
                .overlay(Capsule().strokeBorder(theme.palette.hairline, lineWidth: 0.75))
        case .machined:
            RoundedRectangle(cornerRadius: theme.geometry.radiusControl, style: .continuous)
                .fill(theme.palette.raised)
                .overlay(
                    RoundedRectangle(cornerRadius: theme.geometry.radiusControl, style: .continuous)
                        .strokeBorder(theme.palette.hairlineStrong, lineWidth: 0.75)
                )
        case .architectural:
            RoundedRectangle(cornerRadius: theme.geometry.radiusControl, style: .continuous)
                .fill(theme.palette.primaryAction)
        case .folio:
            EmptyView()
        }
    }
}

// MARK: - Status Beacon, Badge, Keycap, Readout

public enum FresnelSemanticTone: Sendable, Equatable {
    case neutral
    case accent
    case ok
    case warn
    case danger
}

/// Zero-MainActor-CPU live status dot + optional Core Animation pulse ring + compact label.
public struct FresnelStatusBeacon: View {
    @Environment(\.fresnelTheme) private var theme

    public let label: String?
    public let tone: FresnelSemanticTone
    public let isLive: Bool

    public init(_ label: String? = nil, tone: FresnelSemanticTone = .ok, isLive: Bool = false) {
        self.label = label
        self.tone = tone
        self.isLive = isLive
    }

    private var dotColor: Color {
        switch tone {
        case .neutral: return theme.palette.inkTertiary
        case .accent: return theme.palette.accent
        case .ok: return theme.palette.statusOk
        case .warn: return theme.palette.statusWarn
        case .danger: return theme.palette.statusDanger
        }
    }

    private var nsDotColor: NSColor {
        switch tone {
        case .neutral: return theme.palette.nsInkTertiary
        case .accent: return theme.palette.nsAccent
        case .ok: return theme.palette.nsStatusOk
        case .warn: return theme.palette.nsStatusWarn
        case .danger: return theme.palette.nsStatusDanger
        }
    }

    public var body: some View {
        HStack(spacing: 6) {
            ZStack {
                if isLive {
                    FresnelPulseRingView(color: nsDotColor, diameter: 6.5)
                        .frame(width: 15, height: 15)
                }
                Circle()
                    .fill(dotColor)
                    .frame(width: 6.5, height: 6.5)
            }
            .frame(width: 15, height: 15)

            if let label {
                Text(label)
                    .font(theme.monoFont(size: 11, weight: .medium))
                    .foregroundStyle(theme.palette.inkSecondary)
                    .monospacedDigit()
            }
        }
    }
}

private struct FresnelPulseRingView: NSViewRepresentable {
    let color: NSColor
    let diameter: CGFloat

    func makeNSView(context: Context) -> PulseHostView {
        PulseHostView(color: color, diameter: diameter)
    }

    func updateNSView(_ nsView: PulseHostView, context: Context) {
        nsView.update(color: color, diameter: diameter)
    }

    final class PulseHostView: NSView {
        private let ring = CALayer()
        private var diameter: CGFloat

        init(color: NSColor, diameter: CGFloat) {
            self.diameter = diameter
            super.init(frame: .zero)
            wantsLayer = true
            layer?.masksToBounds = false
            ring.backgroundColor = color.withAlphaComponent(0.36).cgColor
            ring.cornerRadius = diameter / 2
            layer?.addSublayer(ring)
            startAnimation()
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError() }

        override func layout() {
            super.layout()
            ring.bounds = CGRect(x: 0, y: 0, width: diameter, height: diameter)
            ring.position = CGPoint(x: bounds.midX, y: bounds.midY)
            ring.cornerRadius = diameter / 2
        }

        func update(color: NSColor, diameter: CGFloat) {
            self.diameter = diameter
            ring.backgroundColor = color.withAlphaComponent(0.36).cgColor
            ring.cornerRadius = diameter / 2
            if ring.animation(forKey: "fresnelPulse") == nil {
                startAnimation()
            }
        }

        private func startAnimation() {
            let scale = CABasicAnimation(keyPath: "transform.scale")
            scale.fromValue = 1.0
            scale.toValue = 2.15
            let opacity = CABasicAnimation(keyPath: "opacity")
            opacity.fromValue = 0.65
            opacity.toValue = 0.0
            let group = CAAnimationGroup()
            group.animations = [scale, opacity]
            group.duration = 1.7
            group.repeatCount = .infinity
            group.timingFunction = CAMediaTimingFunction(name: .easeOut)
            group.isRemovedOnCompletion = false
            ring.add(group, forKey: "fresnelPulse")
        }
    }
}

/// Minimal semantic tag calibrated to the product's corner geometry.
public struct FresnelBadge: View {
    @Environment(\.fresnelTheme) private var theme

    public let text: String
    public let tone: FresnelSemanticTone

    public init(_ text: String, tone: FresnelSemanticTone = .neutral) {
        self.text = text
        self.tone = tone
    }

    private var tint: Color {
        switch tone {
        case .neutral: return theme.palette.inkSecondary
        case .accent: return theme.palette.accent
        case .ok: return theme.palette.statusOk
        case .warn: return theme.palette.statusWarn
        case .danger: return theme.palette.statusDanger
        }
    }

    public var body: some View {
        let radius = theme.geometry.controlStyle == .porcelain ? CGFloat(999) : theme.geometry.radiusMicro
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)

        Text(text)
            .font(theme.monoFont(size: 10, weight: .medium))
            .foregroundStyle(tint)
            .padding(.horizontal, 6.5)
            .padding(.vertical, 2.5)
            .background(
                shape.fill(tone == .neutral ? theme.palette.selection : tint.opacity(0.11))
            )
            .overlay(
                shape.strokeBorder(
                    tone == .neutral ? theme.palette.hairline : tint.opacity(0.28),
                    lineWidth: 0.75
                )
            )
    }
}

/// Silkscreened hardware-style shortcut keycap (`⇧⌘T`, `⌃⌥S`).
public struct FresnelKeycap: View {
    @Environment(\.fresnelTheme) private var theme

    public let glyph: String

    public init(_ glyph: String) {
        self.glyph = glyph
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: theme.geometry.radiusMicro + 1, style: .continuous)
        Text(glyph)
            .font(theme.monoFont(size: 10.5, weight: .medium))
            .foregroundStyle(theme.palette.inkSecondary)
            .padding(.horizontal, 5.5)
            .padding(.vertical, 2)
            .background(shape.fill(theme.palette.well))
            .overlay(shape.strokeBorder(theme.palette.hairlineStrong, lineWidth: 0.75))
    }
}

/// High-signal tabular instrument readout displaying a numeric datum, unit, and micro label.
public struct FresnelReadout: View {
    @Environment(\.fresnelTheme) private var theme

    public let label: String
    public let value: String
    public let unit: String?
    public let accentValue: Bool

    public init(label: String, value: String, unit: String? = nil, accentValue: Bool = false) {
        self.label = label
        self.value = value
        self.unit = unit
        self.accentValue = accentValue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(theme.monoFont(size: 10, weight: .medium))
                .foregroundStyle(theme.palette.inkTertiary)
                .textCase(.uppercase)
                .tracking(0.7)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(theme.readoutFont(size: 20, weight: .medium))
                    .foregroundStyle(accentValue ? theme.palette.accent : theme.palette.ink)
                    .monospacedDigit()

                if let unit {
                    Text(unit)
                        .font(theme.monoFont(size: 11, weight: .regular))
                        .foregroundStyle(theme.palette.inkSecondary)
                }
            }
        }
    }
}

/// Calibrated progress / throughput track adapting its form to the active product:
/// - Porcelain (Aria2Flow): smooth hydrodynamic capsule
/// - Machined (MuxBench): crisp 3pt meter bar
/// - Folio / Architectural: razor-fine ink progress rule
public struct FresnelProgressTrack: View {
    @Environment(\.fresnelTheme) private var theme

    public let progress: Double
    public let tone: FresnelSemanticTone

    public init(progress: Double, tone: FresnelSemanticTone = .accent) {
        self.progress = progress
        self.tone = tone
    }

    private var fillColor: Color {
        switch tone {
        case .neutral: return theme.palette.ink
        case .accent: return theme.palette.accent
        case .ok: return theme.palette.statusOk
        case .warn: return theme.palette.statusWarn
        case .danger: return theme.palette.statusDanger
        }
    }

    private var trackHeight: CGFloat {
        switch theme.geometry.controlStyle {
        case .porcelain: return 5
        case .machined: return 3.5
        case .folio, .architectural: return 2.5
        }
    }

    public var body: some View {
        GeometryReader { geo in
            let clamped = min(1.0, max(0.0, progress))
            let radius: CGFloat = theme.geometry.controlStyle == .porcelain ? trackHeight / 2 : 1

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(theme.palette.well)
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fillColor)
                    .frame(width: max(clamped > 0 ? trackHeight : 0, geo.size.width * clamped))
                    .animation(FresnelMotion.flow, value: clamped)
            }
        }
        .frame(height: trackHeight)
    }
}

// MARK: - Product-Signature Tactile Components

/// VeilDesk signature: interactive reversible redaction & cipher bar.
/// Toggles smoothly between solid carbon-ink redaction, Prussian cipher token, and revealed text.
public struct FresnelRedactionToken: View {
    @Environment(\.fresnelTheme) private var theme

    public enum State: Sendable, Equatable {
        case redacted
        case tokenized
        case revealed
    }

    public let original: String
    public let token: String
    @Binding public var state: State

    public init(original: String, token: String, state: Binding<State>) {
        self.original = original
        self.token = token
        self._state = state
    }

    public var body: some View {
        Button {
            withAnimation(FresnelMotion.detent) {
                switch state {
                case .redacted: state = .tokenized
                case .tokenized: state = .revealed
                case .revealed: state = .redacted
                }
            }
        } label: {
            Group {
                switch state {
                case .redacted:
                    Text(original)
                        .font(theme.monoFont(size: 11.5, weight: .medium))
                        .foregroundStyle(Color.clear)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(theme.palette.ink)
                        )
                case .tokenized:
                    Text(token)
                        .font(theme.monoFont(size: 11.5, weight: .medium))
                        .foregroundStyle(theme.palette.accent)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(theme.palette.accentSoft)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .strokeBorder(theme.palette.accent.opacity(0.32), lineWidth: 0.75)
                        )
                case .revealed:
                    Text(original)
                        .font(theme.monoFont(size: 11.5, weight: .medium))
                        .foregroundStyle(theme.palette.statusOk)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(theme.palette.statusOk.opacity(0.11))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .strokeBorder(theme.palette.statusOk.opacity(0.32), lineWidth: 0.75)
                        )
                }
            }
        }
        .buttonStyle(.plain)
    }
}

/// MuxBench signature: precision vernier detent slider with engraved tick marks and tabular readout.
public struct FresnelDetentSlider: View {
    @Environment(\.fresnelTheme) private var theme

    public let label: String
    public let unit: String
    @Binding public var value: Double
    public let range: ClosedRange<Double>
    public let ticks: Int

    public init(
        label: String,
        unit: String = "",
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        ticks: Int = 24
    ) {
        self.label = label
        self.unit = unit
        self._value = value
        self.range = range
        self.ticks = max(4, ticks)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .font(theme.metaFont(size: 11.5, weight: .medium))
                    .foregroundStyle(theme.palette.inkSecondary)
                Spacer()
                Text(unit.isEmpty ? String(format: "%.0f", value) : "\(String(format: "%.0f", value)) \(unit)")
                    .font(theme.monoFont(size: 12, weight: .semibold))
                    .foregroundStyle(theme.palette.ink)
                    .monospacedDigit()
            }

            GeometryReader { geo in
                let fraction = (value - range.lowerBound) / max(0.0001, range.upperBound - range.lowerBound)
                let clamped = min(1, max(0, fraction))
                let thumbX = clamped * geo.size.width

                ZStack(alignment: .leading) {
                    // Engraved vernier tick scale
                    HStack(spacing: 0) {
                        ForEach(0...ticks, id: \.self) { idx in
                            let isMajor = idx % 6 == 0
                            Rectangle()
                                .fill(
                                    Double(idx) / Double(ticks) <= clamped
                                        ? theme.palette.accent.opacity(isMajor ? 0.9 : 0.45)
                                        : theme.palette.hairlineStrong
                                )
                                .frame(width: 1, height: isMajor ? 10 : 5)
                            if idx < ticks { Spacer(minLength: 0) }
                        }
                    }

                    // Precision machined thumb
                    RoundedRectangle(cornerRadius: theme.geometry.radiusMicro, style: .continuous)
                        .fill(theme.palette.raised)
                        .overlay(
                            RoundedRectangle(cornerRadius: theme.geometry.radiusMicro, style: .continuous)
                                .strokeBorder(theme.palette.accent, lineWidth: 1.25)
                        )
                        .frame(width: 10, height: 18)
                        .offset(x: max(0, min(geo.size.width - 10, thumbX - 5)))
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            let ratio = min(1, max(0, gesture.location.x / max(1, geo.size.width)))
                            value = range.lowerBound + ratio * (range.upperBound - range.lowerBound)
                        }
                )
            }
            .frame(height: 20)
        }
    }
}

/// Concise architectural section header with optional right-aligned index or accessory.
public struct FresnelSectionHeader<Trailing: View>: View {
    @Environment(\.fresnelTheme) private var theme

    public let title: String
    public let index: String?
    private let trailing: () -> Trailing

    public init(
        _ title: String,
        index: String? = nil,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.title = title
        self.index = index
        self.trailing = trailing
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if let index {
                Text(index)
                    .font(theme.monoFont(size: 10.5, weight: .medium))
                    .foregroundStyle(theme.palette.accent)
                    .monospacedDigit()
            }
            Text(title)
                .font(theme.sectionFont(size: 12.5))
                .foregroundStyle(theme.palette.ink)
            Spacer()
            trailing()
        }
    }
}

public extension FresnelSectionHeader where Trailing == EmptyView {
    init(_ title: String, index: String? = nil) {
        self.init(title, index: index) { EmptyView() }
    }
}
