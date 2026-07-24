import SwiftUI

struct EventHorizonShaderView: View {
    let configuration: EventHorizonConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date()
    @State private var focus = CGPoint(x: 0.5, y: 0.5)

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 60, paused: reduceMotion)) { timeline in
            GeometryReader { proxy in
                Rectangle()
                    .fill(shader(size: proxy.size, date: timeline.date))
                    .contentShape(Rectangle())
                    .gesture(focusGesture(in: proxy.size))
            }
        }
        .accessibilityHidden(true)
    }

    private func shader(size: CGSize, date: Date) -> Shader {
        let elapsed = reduceMotion ? 0 : date.timeIntervalSince(startDate)
        var shader = ShaderLibrary.eventHorizon(
            .float2(size),
            .float(elapsed * configuration.speed),
            .float2(CGSize(width: focus.x, height: focus.y)),
            .color(configuration.background),
            .color(configuration.hotColor),
            .color(configuration.coolColor),
            .float(configuration.gravity),
            .float(configuration.horizonRadius),
            .float(configuration.diskRadius),
            .float(configuration.diskTilt * .pi / 180),
            .float(configuration.starDensity),
            .float(configuration.flare)
        )
        shader.dithersColor = true
        return shader
    }

    private func focusGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                focus = CGPoint(
                    x: min(max(value.location.x / max(size.width, 1), 0), 1),
                    y: min(max(value.location.y / max(size.height, 1), 0), 1)
                )
            }
    }
}
