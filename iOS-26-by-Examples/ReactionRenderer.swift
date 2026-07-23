@preconcurrency import MetalKit
import SwiftUI

final class ReactionRenderer: NSObject, MTKViewDelegate {
    private static let bufferCount = 3

    private weak var view: MTKView?
    private let device: any MTLDevice
    private let commandQueue: any MTLCommandQueue
    private let resetPipeline: any MTLComputePipelineState
    private let updatePipeline: any MTLComputePipelineState
    private let renderPipeline: any MTLRenderPipelineState
    private let uniformBuffers: [any MTLBuffer]

    private var textures: [any MTLTexture] = []
    private var currentTextureIndex = 0
    private var uniformBufferIndex = 0
    private var configuration = ReactionRenderConfiguration.default
    private var needsReset = true
    private var pendingBrush: SIMD2<Float>?
    private var isActive = false
    private var reduceMotion = false

    init(view: MTKView) throws {
        guard let device = view.device else {
            throw ReactionRendererError.metalUnavailable
        }
        guard let commandQueue = device.makeCommandQueue() else {
            throw ReactionRendererError.commandQueueUnavailable
        }
        guard let library = device.makeDefaultLibrary(),
              let resetFunction = library.makeFunction(name: "reactionReset"),
              let updateFunction = library.makeFunction(name: "reactionUpdate"),
              let vertexFunction = library.makeFunction(name: "reactionVertex"),
              let fragmentFunction = library.makeFunction(name: "reactionFragment") else {
            throw ReactionRendererError.shaderFunctionsUnavailable
        }

        view.colorPixelFormat = .bgra8Unorm_srgb
        view.depthStencilPixelFormat = .invalid
        view.sampleCount = 1
        view.framebufferOnly = true
        view.autoResizeDrawable = false
        view.preferredFramesPerSecond = 45
        view.enableSetNeedsDisplay = true
        view.isPaused = true

        resetPipeline = try device.makeComputePipelineState(function: resetFunction)
        updatePipeline = try device.makeComputePipelineState(function: updateFunction)

        let renderDescriptor = MTLRenderPipelineDescriptor()
        renderDescriptor.label = "Reaction Garden Render Pipeline"
        renderDescriptor.vertexFunction = vertexFunction
        renderDescriptor.fragmentFunction = fragmentFunction
        renderDescriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
        renderPipeline = try device.makeRenderPipelineState(descriptor: renderDescriptor)

        var buffers: [any MTLBuffer] = []
        buffers.reserveCapacity(Self.bufferCount)
        for index in 0..<Self.bufferCount {
            guard let buffer = device.makeBuffer(
                length: MemoryLayout<ReactionUniforms>.stride,
                options: .storageModeShared
            ) else {
                throw ReactionRendererError.bufferAllocationFailed
            }
            buffer.label = "Reaction Uniforms \(index)"
            buffers.append(buffer)
        }

        self.device = device
        self.commandQueue = commandQueue
        uniformBuffers = buffers
        self.view = view

        super.init()

        view.delegate = self
        applyBackground()
    }

    func update(_ configuration: ReactionConfiguration) {
        if self.configuration.restartID != configuration.restartID {
            needsReset = true
        }
        self.configuration = ReactionRenderConfiguration(configuration)
        view?.backgroundColor = UIColor(configuration.background)
        applyBackground()
        requestDraw()
    }

    func setActive(_ active: Bool, reduceMotion: Bool) {
        isActive = active
        self.reduceMotion = reduceMotion
        updatePlayback()
    }

    func addBrushPoint(_ point: SIMD2<Float>) {
        pendingBrush = point
        requestDraw()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        textures.removeAll(keepingCapacity: true)
        needsReset = true
        requestDraw()
    }

    func draw(in view: MTKView) {
        guard isActive,
              let renderPass = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let computeEncoder = commandBuffer.makeComputeCommandEncoder() else {
            return
        }

        guard ensureTextures(for: view.drawableSize) else {
            computeEncoder.endEncoding()
            return
        }

        let uniformBuffer = uniformBuffers[uniformBufferIndex]
        uniformBufferIndex = (uniformBufferIndex + 1) % Self.bufferCount
        writeUniforms(to: uniformBuffer)

        commandBuffer.label = "Reaction Garden Frame"
        computeEncoder.label = "Reaction Garden Simulation"

        if needsReset {
            computeEncoder.setComputePipelineState(resetPipeline)
            computeEncoder.setTexture(textures[0], index: 0)
            computeEncoder.setBuffer(uniformBuffer, offset: 0, index: 0)
            dispatch(computeEncoder, pipeline: resetPipeline)
            currentTextureIndex = 0
            needsReset = false
        }

        let stepCount = min(max(Int(configuration.stepsPerFrame.rounded()), 1), 12)
        computeEncoder.setComputePipelineState(updatePipeline)
        computeEncoder.setBuffer(uniformBuffer, offset: 0, index: 0)

        for _ in 0..<stepCount {
            let nextTextureIndex = 1 - currentTextureIndex
            computeEncoder.setTexture(textures[currentTextureIndex], index: 0)
            computeEncoder.setTexture(textures[nextTextureIndex], index: 1)
            dispatch(computeEncoder, pipeline: updatePipeline)
            currentTextureIndex = nextTextureIndex
        }
        computeEncoder.endEncoding()
        pendingBrush = nil

        guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(
            descriptor: renderPass
        ) else {
            return
        }
        renderEncoder.label = "Reaction Garden Display"
        renderEncoder.setRenderPipelineState(renderPipeline)
        renderEncoder.setFragmentTexture(textures[currentTextureIndex], index: 0)
        renderEncoder.setFragmentBuffer(uniformBuffer, offset: 0, index: 0)
        renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        renderEncoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()

        if reduceMotion {
            view.enableSetNeedsDisplay = true
            view.isPaused = true
        }
    }

    private func ensureTextures(for drawableSize: CGSize) -> Bool {
        let width = max(Int(drawableSize.width.rounded()), 1)
        let height = max(Int(drawableSize.height.rounded()), 1)
        if textures.count == 2,
           textures[0].width == width,
           textures[0].height == height {
            return true
        }

        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rg16Float,
            width: width,
            height: height,
            mipmapped: false
        )
        descriptor.usage = [.shaderRead, .shaderWrite]
        descriptor.storageMode = .private

        guard let first = device.makeTexture(descriptor: descriptor),
              let second = device.makeTexture(descriptor: descriptor) else {
            return false
        }
        first.label = "Reaction State A"
        second.label = "Reaction State B"
        textures = [first, second]
        currentTextureIndex = 0
        needsReset = true
        return true
    }

    private func dispatch(
        _ encoder: any MTLComputeCommandEncoder,
        pipeline: any MTLComputePipelineState
    ) {
        guard let texture = textures.first else { return }
        let width = pipeline.threadExecutionWidth
        let height = max(pipeline.maxTotalThreadsPerThreadgroup / width, 1)
        encoder.dispatchThreads(
            MTLSize(width: texture.width, height: texture.height, depth: 1),
            threadsPerThreadgroup: MTLSize(width: width, height: height, depth: 1)
        )
    }

    private func writeUniforms(to buffer: any MTLBuffer) {
        guard let texture = textures.first else { return }
        let brush = pendingBrush ?? .zero
        var uniforms = ReactionUniforms(
            resolution: SIMD2(UInt32(texture.width), UInt32(texture.height)),
            timeStep: configuration.timeStep,
            feed: configuration.feed,
            kill: configuration.kill,
            diffusionA: configuration.diffusionA,
            diffusionB: configuration.diffusionB,
            brushRadius: configuration.brushSize,
            brush: SIMD4(
                brush.x,
                brush.y,
                pendingBrush == nil ? 0 : 1,
                configuration.contrast
            ),
            background: configuration.background,
            lowColor: configuration.lowColor,
            highColor: configuration.highColor,
            accentColor: configuration.accentColor
        )
        withUnsafeBytes(of: &uniforms) { bytes in
            buffer.contents().copyMemory(
                from: bytes.baseAddress!,
                byteCount: bytes.count
            )
        }
    }

    private func updatePlayback() {
        guard let view else { return }
        if isActive, !reduceMotion {
            view.enableSetNeedsDisplay = false
            view.isPaused = false
        } else {
            view.enableSetNeedsDisplay = true
            view.isPaused = true
            if isActive {
                view.setNeedsDisplay()
            }
        }
    }

    private func requestDraw() {
        guard let view, isActive else { return }
        if view.isPaused {
            view.setNeedsDisplay()
        }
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

private struct ReactionUniforms {
    var resolution: SIMD2<UInt32>
    var timeStep: Float
    var feed: Float
    var kill: Float
    var diffusionA: Float
    var diffusionB: Float
    var brushRadius: Float
    var brush: SIMD4<Float>
    var background: SIMD4<Float>
    var lowColor: SIMD4<Float>
    var highColor: SIMD4<Float>
    var accentColor: SIMD4<Float>
}

private struct ReactionRenderConfiguration {
    var restartID: UInt32
    var feed: Float
    var kill: Float
    var diffusionA: Float
    var diffusionB: Float
    var timeStep: Float
    var stepsPerFrame: Float
    var brushSize: Float
    var contrast: Float
    var background: SIMD4<Float>
    var lowColor: SIMD4<Float>
    var highColor: SIMD4<Float>
    var accentColor: SIMD4<Float>

    init(_ configuration: ReactionConfiguration) {
        restartID = configuration.restartID
        feed = Float(configuration.feed)
        kill = Float(configuration.kill)
        diffusionA = Float(configuration.diffusionA)
        diffusionB = Float(configuration.diffusionB)
        timeStep = Float(configuration.timeStep)
        stepsPerFrame = Float(configuration.stepsPerFrame)
        brushSize = Float(configuration.brushSize)
        contrast = Float(configuration.contrast)
        background = configuration.background.reactionLinearRGBA
        lowColor = configuration.lowColor.reactionLinearRGBA
        highColor = configuration.highColor.reactionLinearRGBA
        accentColor = configuration.accentColor.reactionLinearRGBA
    }

    static let `default` = ReactionRenderConfiguration(.default)
}

private enum ReactionRendererError: Error {
    case metalUnavailable
    case commandQueueUnavailable
    case shaderFunctionsUnavailable
    case bufferAllocationFailed
}

private extension Color {
    var reactionLinearRGBA: SIMD4<Float> {
        let color = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return SIMD4(0, 0, 0, 1)
        }
        return SIMD4(
            reactionLinearize(Float(red)),
            reactionLinearize(Float(green)),
            reactionLinearize(Float(blue)),
            Float(alpha)
        )
    }
}

private func reactionLinearize(_ component: Float) -> Float {
    if component <= 0.04045 {
        return component / 12.92
    }
    return powf((component + 0.055) / 1.055, 2.4)
}
