import MetalKit
import SwiftUI

struct ReactionHeroView: View {
    var configuration: ReactionConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var isVisible = true

    var body: some View {
        ReactionMetalSurface(
            configuration: configuration,
            isActive: isVisible && scenePhase == .active,
            reduceMotion: reduceMotion
        )
        .accessibilityHidden(true)
        .onAppear { isVisible = true }
        .onDisappear { isVisible = false }
    }
}

private struct ReactionMetalSurface: UIViewRepresentable {
    let configuration: ReactionConfiguration
    let isActive: Bool
    let reduceMotion: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> ReactionMTKView {
        let view = ReactionMTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        guard view.device != nil else {
            assertionFailure("Reaction Garden requires Metal")
            return view
        }

        do {
            let renderer = try ReactionRenderer(view: view)
            context.coordinator.renderer = renderer
            view.onInputPoint = { [weak renderer] point in
                renderer?.addBrushPoint(point)
            }
            renderer.update(configuration)
            renderer.setActive(isActive, reduceMotion: reduceMotion)
        } catch {
            assertionFailure("Reaction Garden renderer failed to start: \(error)")
        }
        return view
    }

    func updateUIView(_ view: ReactionMTKView, context: Context) {
        context.coordinator.renderer?.update(configuration)
        context.coordinator.renderer?.setActive(isActive, reduceMotion: reduceMotion)
    }

    static func dismantleUIView(_ view: ReactionMTKView, coordinator: Coordinator) {
        coordinator.renderer?.setActive(false, reduceMotion: true)
        view.onInputPoint = nil
        view.delegate = nil
    }

    final class Coordinator {
        var renderer: ReactionRenderer?
    }
}

private final class ReactionMTKView: MTKView, UIGestureRecognizerDelegate {
    var onInputPoint: ((SIMD2<Float>) -> Void)?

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

        // The simulation texture follows logical points, not Retina pixels.
        // This keeps eight compute steps per frame practical on mobile GPUs.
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
    }

    @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
        guard recognizer.state == .ended else { return }
        emit(recognizer.location(in: self))
    }

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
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
