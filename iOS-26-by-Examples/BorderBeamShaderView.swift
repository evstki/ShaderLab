import BorderBeamKit
import SwiftUI

struct BorderBeamShaderView: View {
    let configuration: BorderBeamConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Color.black
            .deviceEdgeBeam(configuration, reduceMotion: reduceMotion)
            .deviceEdgeBeam(configuration, reduceMotion: reduceMotion)
    }
}

private extension View {
    func deviceEdgeBeam(
        _ configuration: BorderBeamConfiguration,
        reduceMotion: Bool
    ) -> some View {
        borderBeam(
            configuration.size,
            colorVariant: configuration.colorVariant,
            theme: .dark,
            staticColors: configuration.staticColors || reduceMotion,
            duration: reduceMotion ? .infinity : configuration.duration,
            active: configuration.isActive,
            borderRadius: configuration.borderRadius,
            brightness: configuration.brightness,
            saturation: configuration.saturation,
            hueRange: configuration.hueRange,
            strength: configuration.strength
        )
    }
}

#Preview {
    BorderBeamShaderView(configuration: .default)
}
