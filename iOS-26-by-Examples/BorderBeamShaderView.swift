import BorderBeamKit
import SwiftUI

struct BorderBeamShaderView: View {
    let configuration: BorderBeamConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let screenRadius = displayCornerRadius(for: proxy.size)
            let beamInset: CGFloat = 1
            let beamSize = CGSize(
                width: max(proxy.size.width - beamInset * 2, 1),
                height: max(proxy.size.height - beamInset * 2, 1)
            )
            let beamRadius = max(
                screenRadius - beamInset + configuration.cornerRadiusOffset,
                0
            )

            ZStack {
                // The system display mask supplies the real device contour.
                // Drawing a second rounded rectangle here only approximates it.
                Color(white: 0.094)

                beamCard(size: beamSize, radius: beamRadius)
                    .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private func beamCard(size: CGSize, radius: CGFloat) -> some View {
        if configuration.usesPackageDefaults, !reduceMotion {
            BorderBeam(size: .md, borderRadius: radius) {
                card(size: size)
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
                card(size: size)
            }
        }
    }

    private func card(size: CGSize) -> some View {
        Color(white: 0.094)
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
