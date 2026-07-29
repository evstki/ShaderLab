import SwiftUI

/// Resolved, parse-once configuration for the rotate family (`sm` / `md`).
/// Built when props/theme change; the per-frame closure only varies the beam
/// angle and hue-shift matrix.
struct RotateBeamConfig {
    let size: BeamSize
    let variant: BeamColorVariant
    let theme: String
    let staticColors: Bool
    let duration: Double
    let borderRadius: Double?
    let brightness: Double?
    let saturation: Double?
    let hueRange: Double
    let strength: Double

    let spec = BeamSpec.shared

    var isDark: Bool { theme == "dark" }

    var themeConfig: BeamSpec.ThemeColors {
        spec.sizeThemePresets[size.rawValue]![theme]!
    }

    var sizeConfig: BeamSpec.SizeConfig {
        spec.sizePresets[size.rawValue]!
    }

    var radius: Double { borderRadius ?? sizeConfig.borderRadius }
    var borderWidth: Double { sizeConfig.borderWidth }
    var monoMul: Double { variant == .mono ? spec.defaults.monoOpacityMultiplier : 1 }
    var finalBrightness: Double { brightness ?? themeConfig.brightness ?? spec.defaults.brightnessFallback }
    var finalSaturation: Double { saturation ?? themeConfig.saturation }

    // ── Blob arrays (8 floats per blob: rx, ry, cxFrac, cyFrac, r, g, b, a) ──

    private func blobFloats(_ blobs: [BeamSpec.GradientBlob], sizeScale: Double = 1, alphaOverride: Double? = nil) -> [Float] {
        blobs.flatMap { blob -> [Float] in
            guard let color = BeamRGBA(css: blob.color) else { return [] }
            let pos = parsePercentPair(blob.pos)
            let radii = parsePixelPair(blob.size)
            // Web derivation rounds the scaled sizes to whole px.
            let rx = sizeScale == 1 ? radii.width : (radii.width * sizeScale).rounded()
            let ry = sizeScale == 1 ? radii.height : (radii.height * sizeScale).rounded()
            return [
                Float(rx), Float(ry),
                Float(pos.x), Float(pos.y),
                Float(color.r), Float(color.g), Float(color.b),
                Float(alphaOverride ?? color.a),
            ]
        }
    }

    /// Encodes two copies of every authored blob as rounded-perimeter spans.
    /// Record layout remains eight floats:
    /// [halfLengthPx, 0, pathFraction, hueSeed, r, g, b, alpha].
    private func perimeterBlobFloats(
        _ blobs: [BeamSpec.GradientBlob],
        viewport: CGSize,
        sizeScale: Double,
        alphaOverride: Double? = nil
    ) -> [Float] {
        let outputCount = blobs.count * 2

        return blobs.enumerated().flatMap { index, blob -> [Float] in
            guard let color = BeamRGBA(css: blob.color) else { return [] }

            let position = parsePercentPair(blob.pos)
            let radii = parsePixelPair(blob.size)
            let projection = perimeterProjection(
                of: position,
                in: viewport,
                radius: radius
            )
            let tangentRadius: Double = projection.isCorner
                ? max(radii.width, radii.height)
                : projection.isHorizontal ? radii.width : radii.height
            let halfLength = (tangentRadius * sizeScale).rounded()

            return (0..<2).flatMap { copy -> [Float] in
                let outputIndex = index * 2 + copy
                let offset = Double(copy) / Double(outputCount)
                let pathFraction = (projection.fraction + offset)
                    .truncatingRemainder(dividingBy: 1)
                let hueSeed = Double(outputIndex) / Double(outputCount)

                return [
                    Float(halfLength), 0,
                    Float(pathFraction), Float(hueSeed),
                    Float(color.r), Float(color.g), Float(color.b),
                    Float(alphaOverride ?? color.a),
                ]
            }
        }
    }

    /// Stroke-layer blobs (::after color gradients).
    func strokeBlobs(in viewport: CGSize) -> [Float] {
        let scale = adaptiveBlobScale(for: viewport)

        switch size {
        case .sm:
            return blobFloats(spec.palettes.small[variant.rawValue]!.border)
        default:
            if usesPerimeterBlobs(for: viewport) {
                return perimeterBlobFloats(
                    spec.palettes.border[variant.rawValue]!.border,
                    viewport: viewport,
                    sizeScale: scale
                )
            }
            return blobFloats(
                spec.palettes.border[variant.rawValue]!.border,
                sizeScale: scale
            )
        }
    }

    /// Inner-layer blobs (::before). `sm` has a dedicated palette; `md` derives
    /// from the border palette (size × 0.9, alpha 0.45 / 0.225 for mono).
    func innerBlobs(in viewport: CGSize) -> [Float] {
        switch size {
        case .sm:
            return blobFloats(spec.palettes.small[variant.rawValue]!.inner)
        default:
            let d = spec.rotate.innerGradientDerivation
            let alpha = variant == .mono ? d.monoAlpha : d.alpha
            if usesPerimeterBlobs(for: viewport) {
                return perimeterBlobFloats(
                    spec.palettes.border[variant.rawValue]!.border,
                    viewport: viewport,
                    sizeScale: d.sizeScale * adaptiveBlobScale(for: viewport),
                    alphaOverride: alpha
                )
            }
            return blobFloats(
                spec.palettes.border[variant.rawValue]!.border,
                sizeScale: d.sizeScale * adaptiveBlobScale(for: viewport),
                alphaOverride: alpha
            )
        }
    }

    /// The source palette is authored for the package demo's 348 × 122 card.
    /// Scale fixed-pixel blob radii with perimeter growth so larger surfaces
    /// retain the same proportion of colored edge instead of sparse hotspots.
    func adaptiveBlobScale(for viewport: CGSize) -> Double {
        guard size == .md else { return 1 }

        let referencePerimeter = 2 * (348.0 + 122.0)
        let viewportPerimeter = 2 * (viewport.width + viewport.height)
        return min(max(viewportPerimeter / referencePerimeter, 1), 3)
    }

    /// Large surfaces get a second, opposite beam head so the longer path
    /// doesn't create prolonged dark intervals between color passes.
    func adaptiveBeamCount(for viewport: CGSize) -> Int {
        adaptiveBlobScale(for: viewport) >= 2 ? 2 : 1
    }

    func usesPerimeterBlobs(for viewport: CGSize) -> Bool {
        size == .md && adaptiveBlobScale(for: viewport) >= 2
    }

    private func perimeterProjection(
        of normalizedPosition: CGPoint,
        in viewport: CGSize,
        radius: Double
    ) -> (fraction: Double, isHorizontal: Bool, isCorner: Bool) {
        let width = Double(viewport.width)
        let height = Double(viewport.height)
        let r = min(max(radius, 0), min(width, height) / 2)
        let x = Double(normalizedPosition.x) * width
        let y = Double(normalizedPosition.y) * height
        let horizontal = max(width - 2 * r, 0)
        let vertical = max(height - 2 * r, 0)
        let arc = .pi * r / 2
        let perimeter = max(2 * (horizontal + vertical) + 4 * arc, 1)
        let topEnd = horizontal
        let topRightEnd = topEnd + arc
        let rightEnd = topRightEnd + vertical
        let bottomRightEnd = rightEnd + arc
        let bottomEnd = bottomRightEnd + horizontal
        let bottomLeftEnd = bottomEnd + arc
        let leftEnd = bottomLeftEnd + vertical

        let distance: Double
        let isHorizontal: Bool
        let isCorner: Bool

        if x > width - r, y < r {
            let angle = min(
                max(atan2(y - r, x - (width - r)), -.pi / 2),
                0
            )
            distance = topEnd + (angle + .pi / 2) * r
            isHorizontal = false
            isCorner = true
        } else if x > width - r, y > height - r {
            let angle = min(
                max(atan2(y - (height - r), x - (width - r)), 0),
                .pi / 2
            )
            distance = rightEnd + angle * r
            isHorizontal = false
            isCorner = true
        } else if x < r, y > height - r {
            let angle = min(
                max(atan2(y - (height - r), x - r), .pi / 2),
                .pi
            )
            distance = bottomEnd + (angle - .pi / 2) * r
            isHorizontal = false
            isCorner = true
        } else if x < r, y < r {
            var angle = atan2(y - r, x - r)
            if angle < 0 { angle += 2 * .pi }
            angle = min(max(angle, .pi), 3 * .pi / 2)
            distance = leftEnd + (angle - .pi) * r
            isHorizontal = false
            isCorner = true
        } else {
            let distances = [
                abs(y),
                abs(width - x),
                abs(height - y),
                abs(x),
            ]
            let edge = distances.enumerated().min { $0.element < $1.element }?.offset ?? 0

            switch edge {
            case 1:
                distance = topRightEnd + min(max(y - r, 0), vertical)
                isHorizontal = false
            case 2:
                distance = bottomRightEnd + min(max(width - r - x, 0), horizontal)
                isHorizontal = true
            case 3:
                distance = bottomLeftEnd + min(max(height - r - y, 0), vertical)
                isHorizontal = false
            default:
                distance = min(max(x - r, 0), horizontal)
                isHorizontal = true
            }
            isCorner = false
        }

        return (
            (distance / perimeter).truncatingRemainder(dividingBy: 1),
            isHorizontal,
            isCorner
        )
    }

    // ── Conic stop arrays ([pos 0…1, alpha] pairs, flattened) ──

    private func flattenStops(_ stops: [[Double]]) -> [Float] {
        stops.flatMap { [Float($0[0] / 100), Float($0[1])] }
    }

    var whiteGradientStops: [Float] { flattenStops(spec.rotate.whiteGradientStops[theme]!) }
    var bloomGradientStops: [Float] { flattenStops(spec.rotate.bloomGradientStops[theme]!) }
    var beamMaskStops: [Float] { flattenStops(spec.rotate.beamMaskStops) }
    var smallMaskStops: [Float] { flattenStops(spec.rotate.smallMaskStops) }

    var innerShadowColor: BeamRGBA { BeamRGBA(css: themeConfig.innerShadow) ?? .clear }
    var innerShadowBlur: Double { size == .sm ? spec.rotate.innerShadowBlur.sm : spec.rotate.innerShadowBlur.md }

    // ── Per-frame values ──

    func beamAngle(at t: Double) -> Double {
        (t / duration).truncatingRemainder(dividingBy: 1)
    }

    /// Rotate-family hue shift: ±hueRange ping-pong over 12 s (web keyframes).
    func hueShiftDegrees(at t: Double) -> Double {
        guard !staticColors else { return 0 }
        let phase = t / spec.defaults.rotateHueShiftPeriod
        return -hueRange + 2 * hueRange * PulseDriver.pingPong(phase)
    }

    func blobHuePhase(at t: Double) -> Double {
        guard !staticColors else { return -1 }
        return (t / 8).truncatingRemainder(dividingBy: 1)
    }
}

/// The three composited layers of the rotate-family beam, driven per-frame by
/// `TimelineView`. Layer order matches the web z-indices: inner (1), stroke
/// (2), bloom (3, blurred).
struct RotateBeamLayers: View {
    let config: RotateBeamConfig
    let fade: BeamFade

    @Environment(\.beamFrozenTime) private var frozenTime

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = frozenTime ?? timeline.date.timeIntervalSinceReferenceDate
            layers(at: t, fade: frozenTime != nil ? 1 : fade.value(at: timeline.date))
        }
    }

    @ViewBuilder
    private func layers(at t: Double, fade: Double) -> some View {
        let angle = config.beamAngle(at: t)
        let hue = config.hueShiftDegrees(at: t)
        let blobHuePhase = config.blobHuePhase(at: t)
        // Web parity: with staticColors the CSS stroke/inner layers have NO
        // filter at all — brightness/saturate exist only inside the hue-shift
        // keyframes. Only the bloom keeps its (static) filter.
        let filterMatrix: [Float] = config.staticColors
            ? [1, 0, 0, 0, 1, 0, 0, 0, 1]
            : BeamColorMatrix.composed(
                hueDegrees: hue,
                brightness: config.finalBrightness,
                saturation: config.finalSaturation
            )
        // Bloom filter has no hue-rotate on the web (static brightness/saturate).
        let bloomMatrix = BeamColorMatrix.composed(
            hueDegrees: 0,
            brightness: config.finalBrightness,
            saturation: config.finalSaturation
        )
        let baseOpacity = fade * config.strength * config.monoMul

        GeometryReader { geo in
            let size = geo.size
            ZStack {
                // Inner glow (::before) — full rounded rect, conic window +
                // edge fade mask, inset shadow.
                shaderLayer(
                    size: size,
                    angle: angle,
                    blobHuePhase: blobHuePhase,
                    kind: 1,
                    edgeMaskPx: config.size == .md ? config.spec.rotate.innerEdgeMaskPx : 0,
                    blobs: config.innerBlobs(in: size),
                    bg: [],
                    bgIsBlack: false,
                    maskStops: config.size == .sm ? config.smallMaskStops : config.beamMaskStops,
                    matrix: filterMatrix,
                    opacity: baseOpacity * config.themeConfig.innerOpacity,
                    shadow: config.innerShadowColor,
                    shadowBlur: config.innerShadowBlur
                )

                // Stroke ring (::after) — border band, color blobs under the
                // white conic highlight, conic beam-window mask.
                shaderLayer(
                    size: size,
                    angle: angle,
                    blobHuePhase: blobHuePhase,
                    kind: 0,
                    edgeMaskPx: 0,
                    blobs: config.strokeBlobs(in: size),
                    bg: config.whiteGradientStops,
                    bgIsBlack: !config.isDark,
                    maskStops: config.beamMaskStops,
                    matrix: filterMatrix,
                    opacity: baseOpacity * config.themeConfig.strokeOpacity,
                    shadow: .clear,
                    shadowBlur: 0
                )

                // Bloom — border band with the bright conic ring pattern,
                // blurred (web: blur(8px) before brightness/saturate).
                shaderLayer(
                    size: size,
                    angle: angle,
                    blobHuePhase: blobHuePhase,
                    kind: 2,
                    edgeMaskPx: 0,
                    blobs: [],
                    bg: config.bloomGradientStops,
                    bgIsBlack: !config.isDark,
                    maskStops: [],
                    matrix: bloomMatrix,
                    opacity: baseOpacity * config.themeConfig.bloomOpacity,
                    shadow: .clear,
                    shadowBlur: 0
                )
                .blur(radius: config.spec.rotate.bloomBlurPx)
            }
        }
    }

    private func shaderLayer(
        size: CGSize,
        angle: Double,
        blobHuePhase: Double,
        kind: Double,
        edgeMaskPx: Double,
        blobs: [Float],
        bg: [Float],
        bgIsBlack: Bool,
        maskStops: [Float],
        matrix: [Float],
        opacity: Double,
        shadow: BeamRGBA,
        shadowBlur: Double
    ) -> some View {
        let shader = ShaderLibrary.bundle(.module).beamRotateLayer(
            .float2(size),
            .float(angle),
            .float(Float(config.adaptiveBeamCount(for: size))),
            .float(config.usesPerimeterBlobs(for: size) ? 1 : 0),
            .float(blobHuePhase),
            .float(config.radius),
            .float(config.borderWidth),
            .float(kind),
            .float(edgeMaskPx),
            .floatArray(blobs),
            .floatArray(bg),
            .float(bgIsBlack ? 1 : 0),
            .floatArray(maskStops),
            .floatArray(matrix),
            .float(opacity),
            .color(Color(
                red: shadow.r,
                green: shadow.g,
                blue: shadow.b,
                opacity: shadow.a
            )),
            .float(shadowBlur)
        )
        return Rectangle()
            .fill(Color.white)
            .colorEffect(shader)
    }
}
