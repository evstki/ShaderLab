import MetalKit
import SwiftUI

struct DitherHeroView: View {
    var configuration: DitherConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var isVisible = true

    init(configuration: DitherConfiguration = .default) {
        self.configuration = configuration
    }

    var body: some View {
        DitherMetalSurface(
            configuration: configuration,
            isActive: isVisible && scenePhase == .active,
            reduceMotion: motionIsReduced
        )
        .accessibilityHidden(true)
        .onAppear { isVisible = true }
        .onDisappear { isVisible = false }
    }

    private var motionIsReduced: Bool {
        #if DEBUG
        reduceMotion || ProcessInfo.processInfo.arguments.contains("--pause-dither-animation")
        #else
        reduceMotion
        #endif
    }
}

private struct DitherMetalSurface: UIViewRepresentable {
    let configuration: DitherConfiguration
    let isActive: Bool
    let reduceMotion: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> DitherMTKView {
        let view = DitherMTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        guard view.device != nil else {
            assertionFailure("Dither Field requires Metal")
            return view
        }

        do {
            let renderer = try DitherRenderer(view: view)
            context.coordinator.renderer = renderer
            view.onInputPoint = { [weak renderer, weak view] point in
                renderer?.addTrailPoint(point, aspectRatio: view?.drawableAspectRatio ?? 1)
            }
            renderer.update(configuration)
            renderer.setActive(isActive, reduceMotion: reduceMotion)
        } catch {
            assertionFailure("Dither Field renderer failed to start: \(error)")
        }
        return view
    }

    func updateUIView(_ view: DitherMTKView, context: Context) {
        context.coordinator.renderer?.update(configuration)
        context.coordinator.renderer?.setActive(isActive, reduceMotion: reduceMotion)
    }

    static func dismantleUIView(_ view: DitherMTKView, coordinator: Coordinator) {
        coordinator.renderer?.setActive(false, reduceMotion: true)
        view.onInputPoint = nil
        view.delegate = nil
    }

    final class Coordinator {
        var renderer: DitherRenderer?
    }
}

private final class DitherMTKView: MTKView, UIGestureRecognizerDelegate {
    var onInputPoint: ((SIMD2<Float>) -> Void)?

    var drawableAspectRatio: Float {
        Float(bounds.width / max(bounds.height, 1))
    }

    override init(frame frameRect: CGRect, device: (any MTLDevice)?) {
        super.init(frame: frameRect, device: device)
        installInteraction()
    }

    required init(coder: NSCoder) {
        super.init(coder: coder)
        installInteraction()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        // drawableSize is expressed in rendered pixels. Keeping it equal to
        // the logical point size caps rendering at 1× instead of Retina scale.
        let oneXSize = CGSize(
            width: max(1, bounds.width.rounded(.up)),
            height: max(1, bounds.height.rounded(.up))
        )
        if drawableSize != oneXSize {
            drawableSize = oneXSize
        }
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }

    private func installInteraction() {
        isOpaque = true
        isMultipleTouchEnabled = false

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tap.cancelsTouchesInView = false
        tap.delegate = self
        addGestureRecognizer(tap)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.maximumNumberOfTouches = 1
        pan.cancelsTouchesInView = false
        pan.delegate = self
        addGestureRecognizer(pan)

        let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleHover(_:)))
        hover.cancelsTouchesInView = false
        hover.delegate = self
        addGestureRecognizer(hover)
    }

    @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
        guard recognizer.state == .ended else { return }
        emit(recognizer.location(in: self))
    }

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        guard recognizer.state == .began || recognizer.state == .changed else { return }
        emit(recognizer.location(in: self))
    }

    @objc private func handleHover(_ recognizer: UIHoverGestureRecognizer) {
        guard recognizer.state == .began || recognizer.state == .changed else { return }
        emit(recognizer.location(in: self))
    }

    private func emit(_ location: CGPoint) {
        guard bounds.width > 0, bounds.height > 0 else { return }
        onInputPoint?(
            SIMD2(
                Float(min(max(location.x / bounds.width, 0), 1)),
                Float(min(max(location.y / bounds.height, 0), 1))
            )
        )
    }
}

#Preview("Reusable hero") {
    ZStack {
        DitherHeroView()
            .ignoresSafeArea()

        Text("Hero content")
            .font(.largeTitle.bold())
            .foregroundStyle(.white)
    }
}
