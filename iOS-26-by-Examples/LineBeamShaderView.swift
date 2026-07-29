import BorderBeamKit
import SwiftUI

struct LineBeamShaderView: View {
    let configuration: LineBeamConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let screenRadius = proxy.resolvedContainerCornerRadius
                ?? fallbackCornerRadius(for: proxy.size)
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
                Color(white: 0.094)

                BorderBeam(
                    size: .line,
                    lineLayout: .perimeter,
                    colorVariant: configuration.colorVariant,
                    theme: .dark,
                    staticColors: configuration.staticColors || reduceMotion,
                    duration: reduceMotion ? .infinity : configuration.duration,
                    active: configuration.isActive,
                    borderRadius: beamRadius,
                    brightness: configuration.brightness,
                    saturation: configuration.saturation,
                    hueRange: configuration.hueRange,
                    strength: configuration.strength
                ) {
                    Color(white: 0.094)
                        .frame(width: beamSize.width, height: beamSize.height)
                }
                .clipShape(ConcentricRectangle())
                .accessibilityHidden(true)
            }
        }
    }

    private func fallbackCornerRadius(for size: CGSize) -> CGFloat {
        min(size.width, size.height) * 0.17
    }
}

#Preview {
    LineBeamShaderView(configuration: .default)
}
