@preconcurrency import MetalKit
import SwiftUI

final class DitherRenderer: NSObject, MTKViewDelegate {
    private static let bufferCount = 3

    private weak var view: MTKView?
    private let commandQueue: any MTLCommandQueue
    private let pipelineState: any MTLRenderPipelineState
    private let frameBuffers: [any MTLBuffer]

    private var configuration = DitherRenderConfiguration.default
    private var bufferIndex = 0
    private var animationTime: Double = 0
    private var lastFrameTimestamp: CFTimeInterval?
    private var isActive = false
    private var reduceMotion = false

    init(view: MTKView) throws {
        guard let device = view.device else {
            throw DitherRendererError.metalUnavailable
        }

        view.colorPixelFormat = .bgra8Unorm_srgb
        view.depthStencilPixelFormat = .invalid
        view.sampleCount = 1
        view.framebufferOnly = true
        view.autoResizeDrawable = false
        view.preferredFramesPerSecond = 60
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
        descriptor.label = "Paper Dithering Pipeline"
        descriptor.vertexFunction = vertexFunction
        descriptor.fragmentFunction = fragmentFunction
        descriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
        descriptor.rasterSampleCount = 1

        pipelineState = try device.makeRenderPipelineState(descriptor: descriptor)
        self.commandQueue = commandQueue

        var buffers: [any MTLBuffer] = []
        buffers.reserveCapacity(Self.bufferCount)
        for index in 0..<Self.bufferCount {
            guard let buffer = device.makeBuffer(
                length: MemoryLayout<DitherFrameUniforms>.stride,
                options: .storageModeShared
            ) else {
                throw DitherRendererError.bufferAllocationFailed
            }
            buffer.label = "Paper Dithering Frame \(index)"
            buffers.append(buffer)
        }
        frameBuffers = buffers
        self.view = view

        super.init()

        view.delegate = self
        applyBackground()
    }

    func update(_ configuration: DitherConfiguration) {
        self.configuration = DitherRenderConfiguration(configuration)
        view?.backgroundColor = UIColor(configuration.colorBack)
        applyBackground()
        requestDraw()
    }

    func setActive(_ active: Bool, reduceMotion: Bool) {
        let changed = isActive != active || self.reduceMotion != reduceMotion
        isActive = active
        self.reduceMotion = reduceMotion

        if changed {
            lastFrameTimestamp = nil
        }
        updatePlayback(requestDraw: changed)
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

        tickAnimation(at: CACurrentMediaTime())

        let frameBuffer = frameBuffers[bufferIndex]
        bufferIndex = (bufferIndex + 1) % Self.bufferCount
        writeFrame(frameBuffer, drawableSize: view.drawableSize)

        commandBuffer.label = "Paper Dithering Frame"
        encoder.label = "Paper Dithering Encoder"
        encoder.setRenderPipelineState(pipelineState)
        encoder.setFragmentBuffer(frameBuffer, offset: 0, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()

        if reduceMotion {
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

    private func writeFrame(_ buffer: any MTLBuffer, drawableSize: CGSize) {
        var frame = DitherFrameUniforms(
            viewport: SIMD4(
                Float(drawableSize.width),
                Float(drawableSize.height),
                Float(animationTime) * configuration.speed,
                1
            ),
            colorBack: configuration.colorBack,
            colorFront: configuration.colorFront,
            transform: SIMD4(
                configuration.size,
                configuration.scale,
                configuration.rotation,
                configuration.offsetX
            ),
            positioning: SIMD4(
                configuration.offsetY,
                0.5,
                0.5,
                0
            )
        )
        withUnsafeBytes(of: &frame) { bytes in
            buffer.contents().copyMemory(
                from: bytes.baseAddress!,
                byteCount: bytes.count
            )
        }
    }

    private func updatePlayback(requestDraw: Bool) {
        guard let view else { return }
        guard isActive else {
            view.enableSetNeedsDisplay = true
            view.isPaused = true
            return
        }

        if reduceMotion {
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
            red: Double(configuration.colorBack.x),
            green: Double(configuration.colorBack.y),
            blue: Double(configuration.colorBack.z),
            alpha: 1
        )
    }
}

private struct DitherFrameUniforms {
    var viewport: SIMD4<Float>
    var colorBack: SIMD4<Float>
    var colorFront: SIMD4<Float>
    var transform: SIMD4<Float>
    var positioning: SIMD4<Float>
}

private struct DitherRenderConfiguration {
    var colorBack: SIMD4<Float>
    var colorFront: SIMD4<Float>
    var size: Float
    var speed: Float
    var scale: Float
    var rotation: Float
    var offsetX: Float
    var offsetY: Float

    init(_ configuration: DitherConfiguration) {
        colorBack = configuration.colorBack.linearRGBA
        colorFront = configuration.colorFront.linearRGBA
        size = Float(max(0.1, configuration.size))
        speed = Float(configuration.speed)
        scale = Float(max(0.01, configuration.scale))
        rotation = Float(configuration.rotation)
        offsetX = Float(configuration.offsetX)
        offsetY = Float(configuration.offsetY)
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
