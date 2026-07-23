@preconcurrency import MetalKit
import SwiftUI

final class ParticleFlowRenderer: NSObject, MTKViewDelegate {
    private static let maximumParticles = 20_000
    private static let uniformBufferCount = 3

    private weak var view: MTKView?
    private let commandQueue: any MTLCommandQueue
    private let updatePipeline: any MTLComputePipelineState
    private let renderPipeline: any MTLRenderPipelineState
    private let particleBuffers: [any MTLBuffer]
    private let uniformBuffers: [any MTLBuffer]

    private var configuration = ParticleFlowRenderConfiguration.default
    private var currentParticleBufferIndex = 0
    private var currentUniformBufferIndex = 0
    private var focus = SIMD2<Float>(0, 0)
    private var elapsedTime: Float = 0
    private var lastTimestamp: CFTimeInterval?
    private var isActive = false
    private var reduceMotion = false

    init(view: MTKView) throws {
        guard let device = view.device else {
            throw ParticleFlowRendererError.metalUnavailable
        }
        guard let commandQueue = device.makeCommandQueue() else {
            throw ParticleFlowRendererError.commandQueueUnavailable
        }
        guard let library = device.makeDefaultLibrary(),
              let updateFunction = library.makeFunction(name: "particleFlowUpdate"),
              let vertexFunction = library.makeFunction(name: "particleFlowVertex"),
              let fragmentFunction = library.makeFunction(name: "particleFlowFragment") else {
            throw ParticleFlowRendererError.shaderFunctionsUnavailable
        }

        view.colorPixelFormat = .bgra8Unorm_srgb
        view.depthStencilPixelFormat = .invalid
        view.sampleCount = 1
        view.framebufferOnly = true
        view.autoResizeDrawable = false
        view.preferredFramesPerSecond = 60
        view.enableSetNeedsDisplay = true
        view.isPaused = true

        updatePipeline = try device.makeComputePipelineState(function: updateFunction)

        let renderDescriptor = MTLRenderPipelineDescriptor()
        renderDescriptor.label = "Particle Flow Render Pipeline"
        renderDescriptor.vertexFunction = vertexFunction
        renderDescriptor.fragmentFunction = fragmentFunction
        let attachment = renderDescriptor.colorAttachments[0]!
        attachment.pixelFormat = view.colorPixelFormat
        attachment.isBlendingEnabled = true
        attachment.rgbBlendOperation = .add
        attachment.alphaBlendOperation = .add
        attachment.sourceRGBBlendFactor = .sourceAlpha
        attachment.destinationRGBBlendFactor = .one
        attachment.sourceAlphaBlendFactor = .one
        attachment.destinationAlphaBlendFactor = .one
        renderPipeline = try device.makeRenderPipelineState(descriptor: renderDescriptor)

        var particles: [any MTLBuffer] = []
        for index in 0..<2 {
            guard let buffer = device.makeBuffer(
                length: MemoryLayout<SIMD4<Float>>.stride * Self.maximumParticles,
                options: .storageModeShared
            ) else {
                throw ParticleFlowRendererError.bufferAllocationFailed
            }
            buffer.label = "Particle State \(index)"
            particles.append(buffer)
        }

        var uniforms: [any MTLBuffer] = []
        for index in 0..<Self.uniformBufferCount {
            guard let buffer = device.makeBuffer(
                length: MemoryLayout<ParticleFlowUniforms>.stride,
                options: .storageModeShared
            ) else {
                throw ParticleFlowRendererError.bufferAllocationFailed
            }
            buffer.label = "Particle Flow Uniforms \(index)"
            uniforms.append(buffer)
        }

        self.commandQueue = commandQueue
        particleBuffers = particles
        uniformBuffers = uniforms
        self.view = view

        super.init()

        initializeParticles()
        view.delegate = self
        applyBackground()
    }

    func update(_ configuration: ParticleFlowConfiguration) {
        self.configuration = ParticleFlowRenderConfiguration(configuration)
        view?.backgroundColor = UIColor(configuration.background)
        applyBackground()
        requestDraw()
    }

    func setActive(_ active: Bool, reduceMotion: Bool) {
        let changed = isActive != active || self.reduceMotion != reduceMotion
        isActive = active
        self.reduceMotion = reduceMotion
        if changed {
            lastTimestamp = nil
        }
        updatePlayback()
    }

    func setFocus(_ point: SIMD2<Float>) {
        focus = SIMD2(point.x * 2 - 1, 1 - point.y * 2)
        requestDraw()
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
              let computeEncoder = commandBuffer.makeComputeCommandEncoder() else {
            return
        }

        let timestamp = CACurrentMediaTime()
        let deltaTime = updateClock(timestamp: timestamp)
        let activeParticleCount = min(
            max(Int(configuration.particleCount.rounded()), 1),
            Self.maximumParticles
        )
        let uniformBuffer = uniformBuffers[currentUniformBufferIndex]
        currentUniformBufferIndex = (
            currentUniformBufferIndex + 1
        ) % Self.uniformBufferCount
        writeUniforms(
            to: uniformBuffer,
            deltaTime: deltaTime,
            particleCount: activeParticleCount,
            drawableSize: view.drawableSize
        )

        constEncodeParticles(
            computeEncoder,
            uniforms: uniformBuffer,
            particleCount: activeParticleCount
        )
        computeEncoder.endEncoding()
        currentParticleBufferIndex = 1 - currentParticleBufferIndex

        guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(
            descriptor: renderPass
        ) else {
            return
        }
        renderEncoder.label = "Particle Flow Display"
        renderEncoder.setRenderPipelineState(renderPipeline)
        renderEncoder.setVertexBuffer(
            particleBuffers[currentParticleBufferIndex],
            offset: 0,
            index: 0
        )
        renderEncoder.setVertexBuffer(uniformBuffer, offset: 0, index: 1)
        renderEncoder.drawPrimitives(
            type: .point,
            vertexStart: 0,
            vertexCount: activeParticleCount
        )
        renderEncoder.endEncoding()

        commandBuffer.label = "Particle Flow Frame"
        commandBuffer.present(drawable)
        commandBuffer.commit()

        if reduceMotion {
            view.enableSetNeedsDisplay = true
            view.isPaused = true
        }
    }

    private func constEncodeParticles(
        _ encoder: any MTLComputeCommandEncoder,
        uniforms: any MTLBuffer,
        particleCount: Int
    ) {
        encoder.label = "Particle Flow Simulation"
        encoder.setComputePipelineState(updatePipeline)
        encoder.setBuffer(
            particleBuffers[currentParticleBufferIndex],
            offset: 0,
            index: 0
        )
        encoder.setBuffer(
            particleBuffers[1 - currentParticleBufferIndex],
            offset: 0,
            index: 1
        )
        encoder.setBuffer(uniforms, offset: 0, index: 2)

        let width = updatePipeline.threadExecutionWidth
        encoder.dispatchThreads(
            MTLSize(width: particleCount, height: 1, depth: 1),
            threadsPerThreadgroup: MTLSize(width: width, height: 1, depth: 1)
        )
    }

    private func updateClock(timestamp: CFTimeInterval) -> Float {
        guard !reduceMotion else {
            lastTimestamp = nil
            return 1 / 60
        }
        let delta: Float
        if let lastTimestamp {
            delta = Float(min(max(timestamp - lastTimestamp, 0), 1.0 / 20.0))
        } else {
            delta = 1 / 60
        }
        self.lastTimestamp = timestamp
        elapsedTime += delta
        return delta
    }

    private func writeUniforms(
        to buffer: any MTLBuffer,
        deltaTime: Float,
        particleCount: Int,
        drawableSize: CGSize
    ) {
        var uniforms = ParticleFlowUniforms(
            time: elapsedTime,
            deltaTime: deltaTime,
            speed: configuration.speed,
            turbulence: configuration.turbulence,
            attraction: configuration.attraction,
            damping: configuration.damping,
            pointSize: configuration.pointSize,
            particleCount: UInt32(particleCount),
            focus: focus,
            resolution: SIMD2(
                Float(drawableSize.width),
                Float(drawableSize.height)
            ),
            background: configuration.background,
            colorA: configuration.colorA,
            colorB: configuration.colorB
        )
        withUnsafeBytes(of: &uniforms) { bytes in
            buffer.contents().copyMemory(
                from: bytes.baseAddress!,
                byteCount: bytes.count
            )
        }
    }

    private func initializeParticles() {
        for buffer in particleBuffers {
            let memory = buffer.contents().bindMemory(
                to: SIMD4<Float>.self,
                capacity: Self.maximumParticles
            )
            var generator = ParticleFlowGenerator(seed: 0xC0FFEE)
            for index in 0..<Self.maximumParticles {
                let angle = generator.nextUnit() * .pi * 2
                let radius = sqrt(generator.nextUnit())
                let position = SIMD2(
                    cos(angle) * radius,
                    sin(angle) * radius
                )
                let velocity = SIMD2(
                    generator.nextSigned() * 0.006,
                    generator.nextSigned() * 0.006
                )
                memory[index] = SIMD4(
                    position.x,
                    position.y,
                    velocity.x,
                    velocity.y
                )
            }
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
        guard let view, isActive, view.isPaused else { return }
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

private struct ParticleFlowUniforms {
    var time: Float
    var deltaTime: Float
    var speed: Float
    var turbulence: Float
    var attraction: Float
    var damping: Float
    var pointSize: Float
    var particleCount: UInt32
    var focus: SIMD2<Float>
    var resolution: SIMD2<Float>
    var background: SIMD4<Float>
    var colorA: SIMD4<Float>
    var colorB: SIMD4<Float>
}

private struct ParticleFlowRenderConfiguration {
    var speed: Float
    var turbulence: Float
    var attraction: Float
    var damping: Float
    var particleCount: Float
    var pointSize: Float
    var background: SIMD4<Float>
    var colorA: SIMD4<Float>
    var colorB: SIMD4<Float>

    init(_ configuration: ParticleFlowConfiguration) {
        speed = Float(configuration.speed)
        turbulence = Float(configuration.turbulence)
        attraction = Float(configuration.attraction)
        damping = Float(configuration.damping)
        particleCount = Float(configuration.particleCount)
        pointSize = Float(configuration.pointSize)
        background = configuration.background.particleLinearRGBA
        colorA = configuration.colorA.particleLinearRGBA
        colorB = configuration.colorB.particleLinearRGBA
    }

    static let `default` = ParticleFlowRenderConfiguration(.default)
}

private struct ParticleFlowGenerator {
    var state: UInt32

    init(seed: UInt32) {
        state = seed
    }

    mutating func nextUnit() -> Float {
        state = state &* 1_664_525 &+ 1_013_904_223
        return Float(state) / Float(UInt32.max)
    }

    mutating func nextSigned() -> Float {
        nextUnit() * 2 - 1
    }
}

private enum ParticleFlowRendererError: Error {
    case metalUnavailable
    case commandQueueUnavailable
    case shaderFunctionsUnavailable
    case bufferAllocationFailed
}

private extension Color {
    var particleLinearRGBA: SIMD4<Float> {
        let color = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return SIMD4(0, 0, 0, 1)
        }
        return SIMD4(
            particleLinearize(Float(red)),
            particleLinearize(Float(green)),
            particleLinearize(Float(blue)),
            Float(alpha)
        )
    }
}

private func particleLinearize(_ component: Float) -> Float {
    if component <= 0.04045 {
        return component / 12.92
    }
    return powf((component + 0.055) / 1.055, 2.4)
}
