import SwiftUI

/// Live interactive SwiftUI specimen demonstrating all four FresnelWorks product design languages
/// and every shared component in real time (zero verbose copy—pure tactile craft).
public struct FresnelDesignGalleryView: View {
    @State private var activeTheme: FresnelThemeID = .studio
    @State private var selectedSegment: GalleryMode = .instrument
    @State private var setpointRPM: Double = 1850
    @State private var redactionState: FresnelRedactionToken.State = .tokenized

    private enum GalleryMode: String, CaseIterable, Identifiable {
        case instrument = "Controls"
        case telemetry = "Readouts"
        case folio = "Folio"
        var id: String { rawValue }
    }

    public init() {}

    public var body: some View {
        let theme = FresnelDesignTheme(id: activeTheme)

        VStack(alignment: .leading, spacing: FresnelSpacing.s5) {
            HStack {
                HStack(spacing: 8) {
                    FresnelMarkView(size: 18)
                    Text("Fresnel Optics")
                        .font(theme.titleFont(size: 15))
                        .foregroundStyle(theme.palette.ink)
                }
                Spacer()
                FresnelSegmentedControl(
                    items: FresnelThemeID.allCases,
                    selection: $activeTheme
                ) { id in
                    switch id {
                    case .studio: return "Atelier"
                    case .muxbench: return "MuxBench"
                    case .veildesk: return "VeilDesk"
                    case .aria2flow: return "Aria2Flow"
                    }
                }
                .frame(maxWidth: 340)
            }

            FresnelHairline()

            HStack(alignment: .top, spacing: FresnelSpacing.s4) {
                FresnelSurface {
                    VStack(alignment: .leading, spacing: FresnelSpacing.s4) {
                        FresnelSectionHeader("Controls", index: "01") {
                            FresnelKeycap("⇧⌘K")
                        }

                        HStack(spacing: 8) {
                            Button("Execute") {}
                                .buttonStyle(FresnelButtonStyle(.primary))
                            Button("Inspect") {}
                                .buttonStyle(FresnelButtonStyle(.secondary))
                            Button("Reset") {}
                                .buttonStyle(FresnelButtonStyle(.ghost))
                        }

                        FresnelSegmentedControl(
                            items: GalleryMode.allCases,
                            selection: $selectedSegment,
                            label: \.rawValue
                        )

                        FresnelDetentSlider(
                            label: "Target Velocity",
                            unit: "RPM",
                            value: $setpointRPM,
                            in: 400...3600
                        )
                    }
                }

                FresnelSurface {
                    VStack(alignment: .leading, spacing: FresnelSpacing.s4) {
                        FresnelSectionHeader("Signals", index: "02") {
                            FresnelStatusBeacon("120 Hz", tone: .ok, isLive: true)
                        }

                        HStack(spacing: FresnelSpacing.s6) {
                            FresnelReadout(label: "Throughput", value: "43.6", unit: "MB/s", accentValue: true)
                            FresnelReadout(label: "Latency", value: "0.31", unit: "ms")
                        }

                        FresnelProgressTrack(progress: 0.68, tone: .accent)

                        FresnelWell {
                            HStack(spacing: 6) {
                                Text("Party:")
                                    .font(theme.monoFont(size: 11.5))
                                    .foregroundStyle(theme.palette.inkSecondary)
                                FresnelRedactionToken(
                                    original: "Bramwell Tooling, Inc.",
                                    token: "[COMPANY_1]",
                                    state: $redactionState
                                )
                                Spacer()
                                FresnelBadge("SHA-256", tone: .ok)
                            }
                        }
                    }
                }
            }
        }
        .padding(FresnelSpacing.s6)
        .background(theme.palette.canvas)
        .fresnelTheme(activeTheme)
        .preferredColorScheme(theme.preferredColorScheme)
    }
}
