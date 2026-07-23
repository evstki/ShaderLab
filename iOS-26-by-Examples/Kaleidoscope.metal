#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

[[ stitchable ]]
half4 kaleidoscope(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    half4 colorC,
    float symmetry,
    float zoom,
    float rotation,
    float detail,
    float edgeGlow
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 center = focus * 2.0 - 1.0;
    center.x *= aspect;
    point -= center * 0.42;
    point *= zoom;

    const float pi = 3.14159265;
    const float segment = 2.0 * pi / max(symmetry, 2.0);
    const float radius = length(point);
    const float sourceAngle = atan2(point.y, point.x) + time * rotation;
    const float foldedAngle = abs(
        fmod(sourceAngle + segment * 0.5, segment) - segment * 0.5
    );
    const float2 foldedPoint = float2(
        cos(foldedAngle),
        sin(foldedAngle)
    ) * radius;

    const float waveA = sin(
        foldedPoint.x * detail * 1.35 +
        sin(foldedPoint.y * detail * 0.72 - time) * 2.2
    );
    const float waveB = cos(
        foldedPoint.y * detail * 1.18 -
        cos(foldedPoint.x * detail * 0.58 + time * 0.7) * 2.4
    );
    const float petals = 0.5 + 0.5 * cos(
        foldedAngle * symmetry * 2.0 +
        radius * detail * 1.6 -
        time * 1.15
    );
    const float rings = 0.5 + 0.5 * sin(
        radius * detail * 2.1 -
        time * 0.82 +
        waveA * 1.4
    );

    const float palettePosition = saturate(
        0.5 + 0.26 * waveA + 0.24 * waveB
    );
    float3 palette = mix(
        float3(colorA.rgb),
        float3(colorB.rgb),
        smoothstep(0.0, 0.58, palettePosition)
    );
    palette = mix(
        palette,
        float3(colorC.rgb),
        smoothstep(0.48, 1.0, palettePosition) * petals
    );

    const float seamDistance = abs(
        foldedAngle - segment * 0.5
    ) * max(radius, 0.05);
    const float seam = exp(-seamDistance * detail * 7.0);
    const float pattern = saturate(
        0.16 + rings * 0.46 + petals * 0.30 + waveB * 0.12
    );
    const float vignette = exp(-radius * 0.62);

    float3 result = mix(
        float3(background.rgb),
        palette,
        pattern * (0.62 + vignette * 0.38)
    );
    result += palette * seam * edgeGlow * 0.34;
    result += float3(colorC.rgb) *
        pow(saturate(1.0 - abs(waveA * waveB)), 10.0) *
        edgeGlow * 0.12;
    result *= 0.70 + vignette * 0.30;
    return half4(half3(saturate(result)), 1.0h);
}
