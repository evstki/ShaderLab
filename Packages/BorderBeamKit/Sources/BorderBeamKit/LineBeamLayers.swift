import SwiftUI

/// Resolved configuration for the `line` family.
struct LineBeamConfig {
    let layout: BeamLineLayout
    let variant: BeamColorVariant
    let theme: String
    let staticColors: Bool
    let duration: Double
    let borderRadius: Double?
    let brightness: Double?
    let saturation: Double?
    let hueRange: Double // already capped at 13 by BorderBeam
    let strength: Double

    let spec = BeamSpec.shared

    var isDark: Bool { theme == "dark" }
    var themeConfig: BeamSpec.ThemeColors { spec.sizeThemePresets["line"]![theme]! }
    var sizeConfig: BeamSpec.SizeConfig { spec.sizePresets["line"]! }
    var radius: Double { borderRadius ?? sizeConfig.borderRadius }
    var finalBrightness: Double { brightness ?? themeConfig.brightness ?? spec.defaults.brightnessFallback }
    var finalSaturation: Double { saturation ?? themeConfig.saturation }
}

/// The three `line` layers: inner glow (z1), stroke band (z2), bloom (z3).
struct LineBeamLayers: View {
    let config: LineBeamConfig
    let fade: BeamFade

    @Environment(\.beamFrozenTime) private var frozenTime

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = frozenTime ?? timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                layers(
                    at: t, size: geo.size,
                    fade: frozenTime != nil ? 1 : fade.value(at: timeline.date)
                )
            }
        }
    }

    @ViewBuilder
    private func layers(at t: Double, size: CGSize, fade: Double) -> some View {
        let spec = config.spec
        let v = BeamAnimation.lineFrameValues(spec.line.keyframes, at: t, duration: config.duration)
        let hue = config.staticColors
            ? 0
            : -config.hueRange + 2 * config.hueRange * PulseDriver.pingPong(t / spec.defaults.rotateHueShiftPeriod)
        let bloomRange = config.hueRange + spec.defaults.lineBloomHueRangeBonus
        let bloomHue = config.staticColors
            ? 0
            : -bloomRange + 2 * bloomRange * PulseDriver.pingPong(t / spec.defaults.lineBloomHueShiftPeriod)
        // Web parity: with staticColors the line layers carry no filter (the
        // brightness/saturate live only in the hue-shift keyframes); mono's
        // bloom keeps just its 6px blur, applied below.
        let identity: [Float] = [1, 0, 0, 0, 1, 0, 0, 0, 1]
        let cm = config.staticColors ? identity : BeamColorMatrix.composed(
            hueDegrees: hue, brightness: config.finalBrightness, saturation: config.finalSaturation
        )
        let bloomCM = config.staticColors ? identity : BeamColorMatrix.composed(
            hueDegrees: bloomHue, brightness: config.finalBrightness, saturation: config.finalSaturation
        )

        // Web parity: the animated bloom filter includes blur(8px); mono with
        // static colors gets base blur(6px); other static variants none.
        let bloomBlur: Double = config.staticColors
            ? (config.variant == .mono ? spec.line.monoBloomExtraBlurPx : 0)
            : spec.line.bloomBlurPx

        if config.layout == .perimeter {
            perimeterLayers(
                size: size,
                values: v,
                fade: fade,
                matrix: cm,
                bloomMatrix: bloomCM,
                bloomBlur: bloomBlur
            )
        } else {
            let width = size.width
            let height = size.height
            let beamX = v.x * width
            let base = fade * v.edge * config.strength
            let mask = spec.line.beamMaskEllipse
            let bloomMask = spec.line.bloomMaskEllipse
            let radial: [Float] = [
                Float(beamX), Float(height),
                Float(mask.w * v.w), Float(mask.h * v.h),
                Float(mask.softStop[0] / 100), Float(mask.softStop[1]), 1,
            ]
            let bloomRadial: [Float] = [
                Float(beamX), Float(height),
                Float(bloomMask.w * v.w), Float(bloomMask.h * v.h),
                Float(bloomMask.softStop[0] / 100), Float(bloomMask.softStop[1]), 1,
            ]

            ZStack {
                shaderLayer(
                    size: size, geomKind: 1, edgeMaskPx: spec.rotate.innerEdgeMaskPx,
                    radial: radial, blobs: innerBlobs(v: v, bx: beamX, height: height),
                    matrix: cm, opacity: base * config.themeConfig.innerOpacity
                )
                shaderLayer(
                    size: size, geomKind: 0, edgeMaskPx: 0,
                    radial: radial, blobs: strokeBlobs(v: v, bx: beamX, height: height),
                    matrix: cm, opacity: base * config.themeConfig.strokeOpacity
                )
                let bloom = shaderLayer(
                    size: size, geomKind: 1, edgeMaskPx: 0,
                    radial: bloomRadial,
                    blobs: bloomBlobs(
                        v: v,
                        bx: beamX,
                        width: width,
                        height: height
                    ),
                    matrix: bloomCM, opacity: base * config.themeConfig.bloomOpacity
                )
                if bloomBlur > 0 {
                    bloom.blur(radius: bloomBlur)
                } else {
                    bloom
                }
            }
        }
    }

    @ViewBuilder
    private func perimeterLayers(
        size: CGSize,
        values: BeamAnimation.LineFrameValues,
        fade: Double,
        matrix: [Float],
        bloomMatrix: [Float],
        bloomBlur: Double
    ) -> some View {
        let base = fade * config.strength
        let perimeter = roundedPerimeter(for: size)
        let widthScale = perimeterWidthScale(for: perimeter)
        let head = wrappedFraction(values.x)

        ZStack {
            perimeterShaderLayer(
                size: size,
                geomKind: 1,
                edgeMaskPx: config.spec.rotate.innerEdgeMaskPx,
                blobs: perimeterInnerBlobs(
                    values: values,
                    head: head,
                    perimeter: perimeter,
                    widthScale: widthScale
                ),
                matrix: matrix,
                opacity: base * config.themeConfig.innerOpacity
            )

            perimeterShaderLayer(
                size: size,
                geomKind: 0,
                edgeMaskPx: 0,
                blobs: perimeterStrokeBlobs(
                    values: values,
                    head: head,
                    perimeter: perimeter,
                    widthScale: widthScale
                ),
                matrix: matrix,
                opacity: base * config.themeConfig.strokeOpacity
            )

            let bloom = perimeterShaderLayer(
                size: size,
                geomKind: 1,
                edgeMaskPx: 0,
                blobs: perimeterBloomBlobs(
                    values: values,
                    head: head,
                    perimeter: perimeter,
                    widthScale: widthScale
                ),
                matrix: bloomMatrix,
                opacity: base * config.themeConfig.bloomOpacity
            )

            if bloomBlur > 0 {
                bloom.blur(radius: bloomBlur)
            } else {
                bloom
            }
        }
    }

    // ── Blob construction (mirrors border-beam-native LineBeam.tsx) ──

    private func strokeBlobs(v: BeamAnimation.LineFrameValues, bx: Double, height: Double) -> [Float] {
        let spec = config.spec
        var blobs: [Float] = []
        // White traveling highlight first (on top).
        if let wh = spec.line.whiteHighlight[config.theme] {
            let c = (wh.onBlack ?? false) ? 0.0 : 1.0
            let stops = wh.stops.map {
                BeamSpec.BloomStop(r: c * 255, g: c * 255, b: c * 255, a: $0[1], pos: $0[0] / 100)
            }
            blobs += BlobEncoder.stops(
                rx: wh.w * v.w, ry: wh.h * v.h, cx: bx, cy: height + wh.yOffset, stops: stops
            )
        }
        for e in spec.palettes.line[config.variant.rawValue]![config.theme]! {
            guard let c = BeamRGBA(css: e.color) else { continue }
            blobs += BlobEncoder.simple(
                rx: e.sizeW * v.w, ry: e.sizeH * v.h,
                cx: bx + e.offsetX, cy: height + e.offsetY, color: c
            )
        }
        return blobs
    }

    private func innerBlobs(v: BeamAnimation.LineFrameValues, bx: Double, height: Double) -> [Float] {
        var blobs: [Float] = []
        for e in config.spec.palettes.lineInner[config.variant.rawValue]! {
            guard let c = BeamRGBA(css: e.color) else { continue }
            blobs += BlobEncoder.simple(
                rx: e.sizeW * v.w, ry: e.sizeH * v.h,
                cx: bx + e.offsetX, cy: height - abs(e.offsetY), color: c
            )
        }
        return blobs
    }

    private func bloomBlobs(v: BeamAnimation.LineFrameValues, bx: Double, width: Double, height: Double) -> [Float] {
        var blobs: [Float] = []
        let grads = config.spec.line.bloomGradients[config.variant.rawValue]![config.theme]!
        for g in grads {
            let cx = g.xPct.map { $0 / 100 * width } ?? bx
            blobs += BlobEncoder.stops(
                rx: g.w.base * BeamAnimation.multValue(g.w.mult, v),
                ry: g.h.base * BeamAnimation.multValue(g.h.mult, v),
                cx: cx, cy: height + g.yOffPx, stops: g.stops
            )
        }
        return blobs
    }

    // ── Rounded-perimeter adaptation ──

    private func perimeterStrokeBlobs(
        values: BeamAnimation.LineFrameValues,
        head: Double,
        perimeter: Double,
        widthScale: Double
    ) -> [Float] {
        var blobs: [Float] = []

        if let highlight = config.spec.line.whiteHighlight[config.theme] {
            let component = (highlight.onBlack ?? false) ? 0.0 : 1.0
            let stops = highlight.stops.map {
                BeamSpec.BloomStop(
                    r: component * 255,
                    g: component * 255,
                    b: component * 255,
                    a: $0[1],
                    pos: $0[0] / 100
                )
            }
            blobs += BlobEncoder.stops(
                rx: highlight.w * values.w * widthScale,
                ry: highlight.h * values.h,
                cx: head,
                cy: -highlight.yOffset,
                stops: stops
            )
        }

        for blob in config.spec.palettes.line[config.variant.rawValue]![config.theme]! {
            guard let color = BeamRGBA(css: blob.color) else { continue }
            blobs += BlobEncoder.simple(
                rx: blob.sizeW * values.w * widthScale,
                ry: blob.sizeH * values.h,
                cx: wrappedFraction(head + blob.offsetX * widthScale / perimeter),
                cy: -blob.offsetY,
                color: color
            )
        }

        return blobs
    }

    private func perimeterInnerBlobs(
        values: BeamAnimation.LineFrameValues,
        head: Double,
        perimeter: Double,
        widthScale: Double
    ) -> [Float] {
        var blobs: [Float] = []

        for blob in config.spec.palettes.lineInner[config.variant.rawValue]! {
            guard let color = BeamRGBA(css: blob.color) else { continue }
            blobs += BlobEncoder.simple(
                rx: blob.sizeW * values.w * widthScale,
                ry: blob.sizeH * values.h,
                cx: wrappedFraction(head + blob.offsetX * widthScale / perimeter),
                cy: abs(blob.offsetY),
                color: color
            )
        }

        return blobs
    }

    private func perimeterBloomBlobs(
        values: BeamAnimation.LineFrameValues,
        head: Double,
        perimeter: Double,
        widthScale: Double
    ) -> [Float] {
        var blobs: [Float] = []
        let gradients = config.spec.line.bloomGradients[config.variant.rawValue]![config.theme]!
        let visibleSpan = config.spec.line.bloomMaskEllipse.w * values.w * 2 * widthScale

        for gradient in gradients {
            let center = gradient.xPct.map {
                wrappedFraction(head + ($0 / 100 - 0.5) * visibleSpan / perimeter)
            } ?? head
            blobs += BlobEncoder.stops(
                rx: gradient.w.base
                    * BeamAnimation.multValue(gradient.w.mult, values)
                    * widthScale,
                ry: gradient.h.base * BeamAnimation.multValue(gradient.h.mult, values),
                cx: center,
                cy: -gradient.yOffPx,
                stops: gradient.stops
            )
        }

        return blobs
    }

    /// Expands the compact web line cluster into a continuous perimeter ring.
    /// The source cluster is roughly 150 points wide. Ten times is the lower
    /// bound requested by the demo; larger screens scale further so the ring
    /// stays closed instead of reopening at the point opposite the beam head.
    private func perimeterWidthScale(for perimeter: Double) -> Double {
        max(10, perimeter / 150)
    }

    private func roundedPerimeter(for size: CGSize) -> Double {
        let width = Double(size.width)
        let height = Double(size.height)
        let radius = min(max(config.radius, 0), min(width, height) / 2)
        return max(
            2 * (width + height - 4 * radius) + 2 * .pi * radius,
            1
        )
    }

    private func wrappedFraction(_ value: Double) -> Double {
        let remainder = value.truncatingRemainder(dividingBy: 1)
        return remainder >= 0 ? remainder : remainder + 1
    }

    private func perimeterShaderLayer(
        size: CGSize,
        geomKind: Double,
        edgeMaskPx: Double,
        blobs: [Float],
        matrix: [Float],
        opacity: Double
    ) -> some View {
        let shader = ShaderLibrary.bundle(.module).beamPerimeterLineLayer(
            .float2(size),
            .float(config.radius),
            .float(config.sizeConfig.borderWidth),
            .float(geomKind),
            .float(edgeMaskPx),
            .floatArray(blobs),
            .floatArray(matrix),
            .float(opacity)
        )
        return Rectangle()
            .fill(Color.white)
            .colorEffect(shader)
    }

    private func shaderLayer(
        size: CGSize,
        geomKind: Double,
        edgeMaskPx: Double,
        radial: [Float],
        blobs: [Float],
        matrix: [Float],
        opacity: Double
    ) -> some View {
        let shader = ShaderLibrary.bundle(.module).beamBlobLayer(
            .float2(0, 0),
            .float2(size),
            .float(config.radius),
            .float(config.sizeConfig.borderWidth),
            .float(geomKind),
            .float(edgeMaskPx),
            .floatArray(radial),
            .floatArray(blobs),
            .floatArray(matrix),
            .float(opacity)
        )
        return Rectangle().fill(Color.white).colorEffect(shader)
    }
}
