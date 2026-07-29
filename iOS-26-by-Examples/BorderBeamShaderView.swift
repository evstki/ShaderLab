import BorderBeamKit
import SwiftUI

struct BorderBeamShaderView: View {
    let configuration: BorderBeamConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color.black

            if configuration.isActive {
                BorderSplashField(
                    configuration: configuration,
                    reduceMotion: reduceMotion
                )
                .transition(.opacity)
            }

            Color.clear
                .deviceEdgeBeam(
                    configuration,
                    reduceMotion: reduceMotion,
                    durationScale: 1,
                    strengthScale: 1
                )

            Color.clear
                .deviceEdgeBeam(
                    configuration,
                    reduceMotion: reduceMotion,
                    durationScale: 0.79,
                    strengthScale: 0.72
                )
                .scaleEffect(x: -1, y: -1)
                .compositingGroup()
                .blur(radius: configuration.glowBlur * 0.22)
        }
        .animation(.easeInOut(duration: 0.5), value: configuration.isActive)
    }
}

private struct BorderSplashField: View {
    let configuration: BorderBeamConfiguration
    let reduceMotion: Bool

    @ViewBuilder
    var body: some View {
        if reduceMotion {
            splashCanvas(phase: 0)
        } else {
            TimelineView(.animation) { timeline in
                splashCanvas(
                    phase: timeline.date.timeIntervalSinceReferenceDate
                        / configuration.duration
                )
            }
        }
    }

    private func splashCanvas(phase: Double) -> some View {
        Canvas(opaque: false, colorMode: .linear, rendersAsynchronously: true) {
            context, size in
            guard size.width > 1, size.height > 1 else { return }

            let blur = CGFloat(configuration.glowBlur)
            let radius = min(
                CGFloat(configuration.borderRadius),
                min(size.width, size.height) * 0.5
            )

            context.drawLayer { layer in
                layer.addFilter(.blur(radius: blur))

                for index in 0..<configuration.splashCount {
                    let offset = Double(index) / Double(configuration.splashCount)
                    let point = point(
                        at: phase + offset,
                        size: size,
                        radius: radius
                    )
                    let spread = max(blur * 3.2, 44)
                    let color = splashColors[index % splashColors.count]
                        .opacity(0.82 * configuration.strength)
                    let rect = CGRect(
                        x: point.x - spread,
                        y: point.y - spread,
                        width: spread * 2,
                        height: spread * 2
                    )

                    layer.fill(
                        Path(ellipseIn: rect),
                        with: .radialGradient(
                            Gradient(colors: [color, color.opacity(0)]),
                            center: point,
                            startRadius: 0,
                            endRadius: spread
                        )
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }

    private var splashColors: [Color] {
        switch configuration.colorVariant {
        case .colorful:
            [.cyan, .blue, .purple, .pink, .orange, .mint]
        case .ocean:
            [
                Color(red: 0.08, green: 0.78, blue: 1),
                Color(red: 0.14, green: 0.38, blue: 1),
                Color(red: 0.48, green: 0.20, blue: 1),
            ]
        case .sunset:
            [
                Color(red: 1, green: 0.24, blue: 0.12),
                Color(red: 1, green: 0.58, blue: 0.08),
                Color(red: 1, green: 0.10, blue: 0.46),
            ]
        case .mono:
            [.white, Color(white: 0.72), Color(white: 0.42)]
        }
    }

    private func point(at progress: Double, size: CGSize, radius: CGFloat) -> CGPoint {
        let straightWidth = max(size.width - radius * 2, 0)
        let straightHeight = max(size.height - radius * 2, 0)
        let arcLength = .pi * radius * 0.5
        let perimeter = straightWidth * 2 + straightHeight * 2 + arcLength * 4
        var distance = CGFloat(progress - floor(progress)) * perimeter

        if distance <= straightWidth {
            return CGPoint(x: radius + distance, y: 0)
        }
        distance -= straightWidth

        if distance <= arcLength {
            return arcPoint(
                center: CGPoint(x: size.width - radius, y: radius),
                radius: radius,
                angle: -.pi / 2 + distance / radius
            )
        }
        distance -= arcLength

        if distance <= straightHeight {
            return CGPoint(x: size.width, y: radius + distance)
        }
        distance -= straightHeight

        if distance <= arcLength {
            return arcPoint(
                center: CGPoint(x: size.width - radius, y: size.height - radius),
                radius: radius,
                angle: distance / radius
            )
        }
        distance -= arcLength

        if distance <= straightWidth {
            return CGPoint(x: size.width - radius - distance, y: size.height)
        }
        distance -= straightWidth

        if distance <= arcLength {
            return arcPoint(
                center: CGPoint(x: radius, y: size.height - radius),
                radius: radius,
                angle: .pi / 2 + distance / radius
            )
        }
        distance -= arcLength

        if distance <= straightHeight {
            return CGPoint(x: 0, y: size.height - radius - distance)
        }
        distance -= straightHeight

        return arcPoint(
            center: CGPoint(x: radius, y: radius),
            radius: radius,
            angle: .pi + distance / radius
        )
    }

    private func arcPoint(
        center: CGPoint,
        radius: CGFloat,
        angle: CGFloat
    ) -> CGPoint {
        CGPoint(
            x: center.x + cos(angle) * radius,
            y: center.y + sin(angle) * radius
        )
    }
}

private extension View {
    func deviceEdgeBeam(
        _ configuration: BorderBeamConfiguration,
        reduceMotion: Bool,
        durationScale: Double,
        strengthScale: Double
    ) -> some View {
        borderBeam(
            configuration.size,
            colorVariant: configuration.colorVariant,
            theme: .dark,
            staticColors: configuration.staticColors || reduceMotion,
            duration: reduceMotion ? .infinity : configuration.duration * durationScale,
            active: configuration.isActive,
            borderRadius: configuration.borderRadius,
            brightness: configuration.brightness,
            saturation: configuration.saturation,
            hueRange: configuration.hueRange,
            strength: configuration.strength * strengthScale
        )
    }
}

#Preview {
    BorderBeamShaderView(configuration: .default)
}
