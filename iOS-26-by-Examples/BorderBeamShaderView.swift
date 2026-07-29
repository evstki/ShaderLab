import BorderBeamKit
import SwiftUI

struct BorderBeamShaderView: View {
    let configuration: BorderBeamConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let screenRadius = displayCornerRadius(for: proxy.size)
            let cardRadius = max(
                screenRadius + configuration.cornerRadiusOffset,
                0
            )

            ZStack {
                Color.black

                beamCard(size: proxy.size, radius: cardRadius)
                    .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private func beamCard(size: CGSize, radius: CGFloat) -> some View {
        if configuration.usesPackageDefaults, !reduceMotion {
            BorderBeam(size: .md, borderRadius: radius) {
                card(size: size, radius: radius)
            }
        } else {
            BorderBeam(
                size: configuration.size,
                colorVariant: configuration.colorVariant,
                theme: .dark,
                staticColors: configuration.staticColors || reduceMotion,
                duration: reduceMotion ? .infinity : configuration.duration,
                active: configuration.isActive,
                borderRadius: radius,
                brightness: configuration.brightness,
                saturation: configuration.saturation,
                hueRange: configuration.hueRange,
                strength: configuration.strength
            ) {
                card(size: size, radius: radius)
            }
        }
    }

    private func card(size: CGSize, radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Color(white: 0.094))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color(white: 0.22), lineWidth: 1)
            }
            .frame(width: size.width, height: size.height)
    }

    private func displayCornerRadius(for size: CGSize) -> CGFloat {
        let shortEdge = min(size.width, size.height)

        // iPhone 16e display mask: 202.3867 px on a 1170 px short edge.
        return shortEdge * (202.3867 / 1170)
    }
}

#Preview {
    BorderBeamShaderView(configuration: .default)
}
