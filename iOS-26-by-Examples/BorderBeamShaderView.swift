import BorderBeamKit
import SwiftUI

struct BorderBeamShaderView: View {
    let configuration: BorderBeamConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = min(proxy.size.width - 40, 348)

            ZStack {
                Color.black

                beamCard(width: cardWidth)
                .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private func beamCard(width: CGFloat) -> some View {
        if configuration.usesPackageDefaults, !reduceMotion {
            BorderBeam(size: .md) {
                card(width: width, radius: 16)
            }
        } else {
            BorderBeam(
                size: configuration.size,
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
            ) {
                card(width: width, radius: configuration.borderRadius)
            }
        }
    }

    private func card(width: CGFloat, radius: Double) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Color(white: 0.094))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color(white: 0.22), lineWidth: 1)
            }
            .frame(width: width, height: 122)
    }
}

#Preview {
    BorderBeamShaderView(configuration: .default)
}
