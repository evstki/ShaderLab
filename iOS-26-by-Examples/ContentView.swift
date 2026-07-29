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

    var sampleUIStyle: SampleUIStyle {
        self == .ditherField ? .inverted : .standard
    }
}

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List(ShaderDestination.allCases) { destination in
                NavigationLink(destination.rawValue, value: destination)
            }
            .navigationTitle("Shaders")
            .navigationSubtitle("Explore and tweak")
            .navigationDestination(for: ShaderDestination.self) { destination in
                Group {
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
                .sampleUIOverlay(style: destination.sampleUIStyle)
            }
        }
    }
}

#Preview {
    ContentView()
}
