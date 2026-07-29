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
        view.delegate = nil
    }

    final class Coordinator {
        var renderer: DitherRenderer?
    }
}

private final class DitherMTKView: MTKView {
    override func layoutSubviews() {
        super.layoutSubviews()

        // Paper Shaders defaults to a minimum 2× pixel ratio. Rendering this
        // surface at one drawable pixel per point produces the same physical
        // density on Retina iPhones while cutting the fragment cost by 4×.
        let oneXSize = CGSize(
            width: max(1, bounds.width.rounded(.up)),
            height: max(1, bounds.height.rounded(.up))
        )
        if drawableSize != oneXSize {
            drawableSize = oneXSize
        }
    }
}

#Preview("Paper Dithering port") {
    DitherHeroView()
        .ignoresSafeArea()
}
