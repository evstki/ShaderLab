import SwiftUI

struct GlassOrbitShaderView: View {
    let configuration: GlassOrbitConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 45, paused: reduceMotion)) { timeline in
            GeometryReader { proxy in
                Rectangle()
                    .fill(shader(size: proxy.size, date: timeline.date))
            }
        }
        .accessibilityHidden(true)
    }

    private func shader(size: CGSize, date: Date) -> Shader {
        let elapsed = reduceMotion ? 0 : date.timeIntervalSince(startDate)
        var shader = ShaderLibrary.glassOrbit(
            .float2(size),
            .float(elapsed * configuration.speed),
            .color(configuration.background),
            .color(configuration.glassColor),
            .color(configuration.highlightColor),
            .float(configuration.ringRadius),
            .float(configuration.tubeRadius),
            .float(configuration.distortion),
            .float(configuration.glow)
        )
        shader.dithersColor = true
        return shader
    }
}
