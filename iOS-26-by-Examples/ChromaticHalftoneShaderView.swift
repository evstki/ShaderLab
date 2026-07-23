import SwiftUI

struct ChromaticHalftoneShaderView: View {
    let configuration: ChromaticHalftoneConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date()
    @State private var focus = CGPoint(x: 0.5, y: 0.5)

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 45, paused: reduceMotion)) { timeline in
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
        var shader = ShaderLibrary.chromaticHalftone(
            .float2(size),
            .float(elapsed * configuration.speed),
            .float2(CGSize(width: focus.x, height: focus.y)),
            .color(configuration.background),
            .color(configuration.colorA),
            .color(configuration.colorB),
            .color(configuration.colorC),
            .float(configuration.cellSize),
            .float(configuration.fieldScale),
            .float(configuration.contrast),
            .float(configuration.screenAngle * .pi / 180),
            .float(configuration.chromaticSeparation),
            .float(configuration.dotSoftness),
            .float(configuration.glow),
            .float(configuration.dotShape.rawValue)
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
