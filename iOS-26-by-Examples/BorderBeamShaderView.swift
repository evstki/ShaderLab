import BorderBeamKit
import SwiftUI

struct BorderBeamShaderView: View {
    let configuration: BorderBeamConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = min(
                proxy.size.width * configuration.cardWidthFraction,
                420
            )
            let cardHeight = min(
                cardWidth / configuration.cardAspectRatio,
                proxy.size.height * 0.56
            )

            ZStack {
                Color.black

                RoundedRectangle(
                    cornerRadius: configuration.borderRadius,
                    style: .continuous
                )
                .fill(Color(white: 0.035))
                .frame(width: cardWidth, height: cardHeight)
                .insetCardBeam(configuration, reduceMotion: reduceMotion)
                .accessibilityHidden(true)
            }
        }
    }
}

private extension View {
    func insetCardBeam(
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
