import SwiftUI

private enum ShaderDestination: String, CaseIterable, Identifiable, Hashable {
    case waveBlur = "Wave Blur"
    case ditherField = "Dither Field"
    case reactionGarden = "Reaction Garden"
    case glassOrbit = "Glass Orbit"
    case signalRibbons = "Signal Ribbons"
    case cellularTides = "Cellular Tides"
    case juliaBloom = "Julia Bloom"
    case particleFlow = "Particle Flow"
    case chromaticHalftone = "Chromatic Halftone"
    case chladniPlate = "Chladni Plate"
    case magneticFlux = "Magnetic Flux"
    case chromeMatter = "Chrome Matter"
    case kaleidoscope = "Kaleidoscope"
    case moireLens = "Moiré Lens"
    case eventHorizon = "Event Horizon"
    case quasicrystal = "Quasicrystal"
    case supershape = "Supershape"
    case oilSlick = "Oil Slick"
    case neonFold = "Neon Fold"
    case borderBeam = "Border Beam"
    case lineBeam = "Line Beam"

    var id: String { rawValue }

    var previewIndex: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }

    var sampleUIStyle: SampleUIStyle {
        self == .ditherField ? .inverted : .standard
    }
}

struct ContentView: View {
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(ShaderDestination.allCases) { destination in
                        NavigationLink(value: destination) {
                            ShaderCard(destination: destination)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(destination.rawValue) shader")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Shaders")
            .navigationSubtitle("Explore and tweak")
            .navigationDestination(for: ShaderDestination.self) { destination in
                ShaderDestinationView(destination: destination)
                    .sampleUIOverlay(style: destination.sampleUIStyle)
            }
        }
    }
}

private struct ShaderCard: View {
    let destination: ShaderDestination

    var body: some View {
        VStack(spacing: 0) {
            ShaderPreviewImage(index: destination.previewIndex)
                .aspectRatio(1, contentMode: .fit)

            HStack(spacing: 8) {
                Text(destination.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 12)
            .frame(height: 56)
        }
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(.rect(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color(uiColor: .separator).opacity(0.22), lineWidth: 0.5)
        }
        .contentShape(.rect(cornerRadius: 20, style: .continuous))
    }
}

private struct ShaderPreviewImage: View {
    let index: Int

    private let columns = 5
    private let rows = 5

    var body: some View {
        GeometryReader { proxy in
            let cellSize = proxy.size.width
            let column = index % columns
            let row = index / columns

            Image("ShaderPreviewAtlas")
                .resizable()
                .interpolation(.high)
                .frame(
                    width: cellSize * CGFloat(columns),
                    height: cellSize * CGFloat(rows)
                )
                .offset(
                    x: -CGFloat(column) * cellSize,
                    y: -CGFloat(row) * cellSize
                )
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

private struct ShaderDestinationView: View {
    let destination: ShaderDestination

    @ViewBuilder
    var body: some View {
        switch destination {
        case .waveBlur:
            WaveExplorerView()
        case .ditherField:
            DitherExplorerView()
        case .reactionGarden:
            ReactionExplorerView()
        case .glassOrbit:
            GlassOrbitExplorerView()
        case .signalRibbons:
            SignalRibbonsExplorerView()
        case .cellularTides:
            CellularTidesExplorerView()
        case .juliaBloom:
            JuliaBloomExplorerView()
        case .particleFlow:
            ParticleFlowExplorerView()
        case .chromaticHalftone:
            ChromaticHalftoneExplorerView()
        case .chladniPlate:
            ChladniPlateExplorerView()
        case .magneticFlux:
            MagneticFluxExplorerView()
        case .chromeMatter:
            ChromeMatterExplorerView()
        case .kaleidoscope:
            KaleidoscopeExplorerView()
        case .moireLens:
            MoireLensExplorerView()
        case .eventHorizon:
            EventHorizonExplorerView()
        case .quasicrystal:
            QuasicrystalExplorerView()
        case .supershape:
            SupershapeExplorerView()
        case .oilSlick:
            OilSlickExplorerView()
        case .neonFold:
            NeonFoldExplorerView()
        case .borderBeam:
            BorderBeamExplorerView()
        case .lineBeam:
            LineBeamExplorerView()
        }
    }
}

#Preview {
    ContentView()
}
