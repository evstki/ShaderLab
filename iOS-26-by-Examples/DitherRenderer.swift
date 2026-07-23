@preconcurrency import MetalKit
import SwiftUI

final class DitherRenderer: NSObject, MTKViewDelegate {
    private static let maximumTrailPoints = 12
    private static let bufferCount = 3

    private weak var view: MTKView?
    private let commandQueue: any MTLCommandQueue
    private let pipelineState: any MTLRenderPipelineState
    private let buffers: [DitherBufferSet]

    private var configuration = DitherRenderConfiguration.default
    private var bufferIndex = 0
    private var animationTime: Double = 0
    private var lastFrameTimestamp: CFTimeInterval?
    private var isActive = false
    private var reduceMotion = false

    // This is a fixed-capacity ring. It is allocated once and mutated in
    // place; draw(in:) never constructs a trail array.
    private var trail = Array(repeating: DitherTrailPoint.empty, count: maximumTrailPoints)
    private var trailCount = 0
    private var nextTrailIndex = 0
    private var lastTrailPosition: SIMD2<Float>?

    init(view: MTKView) throws {
        guard let device = view.device else {
            throw DitherRendererError.metalUnavailable
        }

        view.colorPixelFormat = .bgra8Unorm_srgb
        view.depthStencilPixelFormat = .invalid
        view.sampleCount = 1
        view.framebufferOnly = true
        view.autoResizeDrawable = false
        view.preferredFramesPerSecond = 45
        view.enableSetNeedsDisplay = true
        view.isPaused = true

        guard let commandQueue = device.makeCommandQueue() else {
            throw DitherRendererError.commandQueueUnavailable
        }
        guard let library = device.makeDefaultLibrary(),
              let vertexFunction = library.makeFunction(name: "ditherFieldVertex"),
              let fragmentFunction = library.makeFunction(name: "ditherFieldFragment") else {
            throw DitherRendererError.shaderFunctionsUnavailable
        }

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.label = "Dither Field Pipeline"
        descriptor.vertexFunction = vertexFunction
        descriptor.fragmentFunction = fragmentFunction
        descriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
        descriptor.rasterSampleCount = 1

        pipelineState = try device.makeRenderPipelineState(descriptor: descriptor)
        self.commandQueue = commandQueue

        var bufferSets: [DitherBufferSet] = []
        bufferSets.reserveCapacity(Self.bufferCount)
        for index in 0..<Self.bufferCount {
            guard let frameBuffer = device.makeBuffer(
                length: MemoryLayout<DitherFrameUniforms>.stride,
                options: .storageModeShared
            ), let trailBuffer = device.makeBuffer(
                length: MemoryLayout<SIMD4<Float>>.stride * Self.maximumTrailPoints,
                options: .storageModeShared
            ) else {
                throw DitherRendererError.bufferAllocationFailed
            }
            frameBuffer.label = "Dither Frame \(index)"
            trailBuffer.label = "Dither Trail \(index)"
            bufferSets.append(DitherBufferSet(frame: frameBuffer, trail: trailBuffer))
        }
        buffers = bufferSets
        self.view = view

        super.init()

        view.delegate = self
        applyBackground()
    }

    func update(_ configuration: DitherConfiguration) {
        self.configuration = DitherRenderConfiguration(configuration)
        view?.backgroundColor = UIColor(configuration.palette.background)
        applyBackground()
        requestDraw()
    }

    func setActive(_ active: Bool, reduceMotion: Bool) {
        let changed = isActive != active || self.reduceMotion != reduceMotion
        isActive = active
        self.reduceMotion = reduceMotion
        if changed {
            // Resetting the tick, but not accumulated time, prevents a jump
            // when the view returns from an inactive or offscreen state.
            lastFrameTimestamp = nil
        }
        updatePlayback(requestDraw: changed)
    }

    func addTrailPoint(_ point: SIMD2<Float>, aspectRatio: Float) {
        let timestamp = CACurrentMediaTime()
        if !hasActiveTrail(at: timestamp) {
            lastTrailPosition = nil
        }

        if let lastTrailPosition {
            var distance = point - lastTrailPosition
            distance.x *= max(aspectRatio, 0.001)
            guard simd_length(distance) >= 0.008 else { return }
        }

        trail[nextTrailIndex] = DitherTrailPoint(position: point, timestamp: timestamp)
        nextTrailIndex = (nextTrailIndex + 1) % Self.maximumTrailPoints
        trailCount = min(trailCount + 1, Self.maximumTrailPoints)
        lastTrailPosition = point

        guard isActive, let view else { return }
        view.enableSetNeedsDisplay = false
        view.isPaused = false
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        requestDraw()
    }

    func draw(in view: MTKView) {
        guard isActive,
              view.drawableSize.width > 0,
              view.drawableSize.height > 0,
              let renderPass = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPass) else {
            return
        }

        let timestamp = CACurrentMediaTime()
        tickAnimation(at: timestamp)

        let bufferSet = buffers[bufferIndex]
        bufferIndex = (bufferIndex + 1) % Self.bufferCount
        let activeTrailCount = writeBuffers(
            bufferSet,
            drawableSize: view.drawableSize,
            timestamp: timestamp
        )

        commandBuffer.label = "Dither Field Frame"
        encoder.label = "Dither Field Encoder"
        encoder.setRenderPipelineState(pipelineState)
        encoder.setFragmentBuffer(bufferSet.frame, offset: 0, index: 0)
        encoder.setFragmentBuffer(bufferSet.trail, offset: 0, index: 1)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()

        if reduceMotion, activeTrailCount == 0 {
            view.enableSetNeedsDisplay = true
            view.isPaused = true
        }
    }

    private func tickAnimation(at timestamp: CFTimeInterval) {
        guard !reduceMotion else {
            lastFrameTimestamp = nil
            return
        }
        if let lastFrameTimestamp {
            animationTime += max(0, timestamp - lastFrameTimestamp)
        }
        lastFrameTimestamp = timestamp
    }

    private func writeBuffers(
        _ bufferSet: DitherBufferSet,
        drawableSize: CGSize,
        timestamp: CFTimeInterval
    ) -> Int {
        let trailMemory = bufferSet.trail.contents().bindMemory(
            to: SIMD4<Float>.self,
            capacity: Self.maximumTrailPoints
        )
        var activeTrailCount = 0

        for offset in 0..<trailCount {
            let index = (
                nextTrailIndex - trailCount + offset + Self.maximumTrailPoints
            ) % Self.maximumTrailPoints
            let point = trail[index]
            let age = timestamp - point.timestamp
            guard age >= 0, age < configuration.trailLifetime else { continue }

            let progress = Float(age / configuration.trailLifetime)
            let strength = powf(max(0, 1 - progress), 1.4)
            trailMemory[activeTrailCount] = SIMD4(
                point.position.x,
                point.position.y,
                strength,
                Float(index)
            )
            activeTrailCount += 1
        }

        var frame = DitherFrameUniforms(
            resolution: SIMD2(Float(drawableSize.width), Float(drawableSize.height)),
            time: Float(animationTime) * configuration.speed,
            trailCount: UInt32(activeTrailCount),
            field: SIMD4(
                configuration.noiseScale,
                configuration.warpStrength,
                configuration.boundaryHeight,
                configuration.boundaryRoughness
            ),
            dither: SIMD4(
                configuration.edgeSoftness,
                configuration.ditherCellSize,
                configuration.ditherThreshold,
                configuration.ditherSpread
            ),
            interaction: SIMD4(
                configuration.accentDensity,
                configuration.trailSize,
                0,
                0
            ),
            background: configuration.background,
            deepTeal: configuration.deepTeal,
            darkCyan: configuration.darkCyan,
            deepBlue: configuration.deepBlue,
            mutedBlue: configuration.mutedBlue,
            accentBlue: configuration.accentBlue,
            accentCyan: configuration.accentCyan
        )
        withUnsafeBytes(of: &frame) { bytes in
            bufferSet.frame.contents().copyMemory(
                from: bytes.baseAddress!,
                byteCount: bytes.count
            )
        }
        return activeTrailCount
    }

    private func hasActiveTrail(at timestamp: CFTimeInterval) -> Bool {
        for offset in 0..<trailCount {
            let index = (
                nextTrailIndex - trailCount + offset + Self.maximumTrailPoints
            ) % Self.maximumTrailPoints
            if timestamp - trail[index].timestamp < configuration.trailLifetime {
                return true
            }
        }
        return false
    }

    private func updatePlayback(requestDraw: Bool) {
        guard let view else { return }
        guard isActive else {
            view.enableSetNeedsDisplay = true
            view.isPaused = true
            return
        }

        if reduceMotion, !hasActiveTrail(at: CACurrentMediaTime()) {
            view.enableSetNeedsDisplay = true
            view.isPaused = true
            if requestDraw {
                view.setNeedsDisplay()
            }
        } else {
            view.enableSetNeedsDisplay = false
            view.isPaused = false
        }
    }

    private func requestDraw() {
        guard let view, view.isPaused else { return }
        view.setNeedsDisplay()
    }

    private func applyBackground() {
        view?.clearColor = MTLClearColor(
            red: Double(configuration.background.x),
            green: Double(configuration.background.y),
            blue: Double(configuration.background.z),
            alpha: 1
        )
    }
}

private struct DitherFrameUniforms {
    var resolution: SIMD2<Float>
    var time: Float
    var trailCount: UInt32
    var field: SIMD4<Float>
    var dither: SIMD4<Float>
    var interaction: SIMD4<Float>
    var background: SIMD4<Float>
    var deepTeal: SIMD4<Float>
    var darkCyan: SIMD4<Float>
    var deepBlue: SIMD4<Float>
    var mutedBlue: SIMD4<Float>
    var accentBlue: SIMD4<Float>
    var accentCyan: SIMD4<Float>
}

private struct DitherBufferSet {
    let frame: any MTLBuffer
    let trail: any MTLBuffer
}

private struct DitherTrailPoint {
    var position: SIMD2<Float>
    var timestamp: CFTimeInterval

    static let empty = DitherTrailPoint(position: .zero, timestamp: -.infinity)
}

private struct DitherRenderConfiguration {
    var speed: Float
    var noiseScale: Float
    var warpStrength: Float
    var boundaryHeight: Float
    var boundaryRoughness: Float
    var edgeSoftness: Float
    var ditherCellSize: Float
    var ditherThreshold: Float
    var ditherSpread: Float
    var accentDensity: Float
    var trailLifetime: Double
    var trailSize: Float
    var background: SIMD4<Float>
    var deepTeal: SIMD4<Float>
    var darkCyan: SIMD4<Float>
    var deepBlue: SIMD4<Float>
    var mutedBlue: SIMD4<Float>
    var accentBlue: SIMD4<Float>
    var accentCyan: SIMD4<Float>

    init(_ configuration: DitherConfiguration) {
        speed = Float(max(0, configuration.speed))
        noiseScale = Float(max(0.01, configuration.noiseScale))
        warpStrength = Float(max(0, configuration.warpStrength))
        boundaryHeight = Float(configuration.boundaryHeight)
        boundaryRoughness = Float(max(0, configuration.boundaryRoughness))
        edgeSoftness = Float(max(0.05, configuration.edgeSoftness))
        ditherCellSize = Float(max(1, configuration.ditherCellSize))
        ditherThreshold = Float(configuration.ditherThreshold)
        ditherSpread = Float(max(0, configuration.ditherSpread))
        accentDensity = Float(min(max(configuration.accentDensity, 0), 1))
        trailLifetime = max(0.05, configuration.trailLifetime)
        trailSize = Float(max(0.1, configuration.trailSize))
        background = configuration.palette.background.linearRGBA
        deepTeal = configuration.palette.deepTeal.linearRGBA
        darkCyan = configuration.palette.darkCyan.linearRGBA
        deepBlue = configuration.palette.deepBlue.linearRGBA
        mutedBlue = configuration.palette.mutedBlue.linearRGBA
        accentBlue = configuration.palette.accentBlue.linearRGBA
        accentCyan = configuration.palette.accentCyan.linearRGBA
    }

    static let `default` = DitherRenderConfiguration(.default)
}

private enum DitherRendererError: Error {
    case metalUnavailable
    case commandQueueUnavailable
    case shaderFunctionsUnavailable
    case bufferAllocationFailed
}

private extension Color {
    var linearRGBA: SIMD4<Float> {
        let color = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return SIMD4(0, 0, 0, 1)
        }
        return SIMD4(
            linearize(Float(red)),
            linearize(Float(green)),
            linearize(Float(blue)),
            Float(alpha)
        )
    }
}

private func linearize(_ component: Float) -> Float {
    if component <= 0.04045 {
        return component / 12.92
    }
    return powf((component + 0.055) / 1.055, 2.4)
}
