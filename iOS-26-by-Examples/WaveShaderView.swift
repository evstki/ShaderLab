import SwiftUI

struct WaveShaderView: View {
    let configuration: WaveConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 60, paused: animationIsPaused)) { timeline in
            GeometryReader { proxy in
                Rectangle()
                    .fill(shader(size: proxy.size, date: timeline.date))
            }
        }
        .accessibilityHidden(true)
    }

    private func shader(size: CGSize, date: Date) -> Shader {
        let elapsedTime = animationIsPaused ? 0 : date.timeIntervalSince(startDate)
        var shader = ShaderLibrary.waveGradient(
            .float2(size),
            .float(elapsedTime * configuration.speed),
            .color(configuration.palette.topLeading),
            .color(configuration.palette.topTrailing),
            .color(configuration.palette.bottomLeading),
            .color(configuration.palette.bottomTrailing),
            .float(configuration.strength),
            .float(configuration.softness)
        )
        shader.dithersColor = true
        return shader
    }

    private var animationIsPaused: Bool {
        #if DEBUG
        reduceMotion || ProcessInfo.processInfo.arguments.contains("--pause-wave-animation")
        #else
        reduceMotion
        #endif
    }
}
