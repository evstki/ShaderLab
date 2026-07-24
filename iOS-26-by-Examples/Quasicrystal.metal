#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

[[ stitchable ]]
half4 quasicrystal(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    half4 colorC,
    float scale,
    float symmetry,
    float contrast,
    float warp,
    float vortex,
    float glow
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;
    const float2 focusDelta = point - focusPoint;
    const float focusDistance = length(focusDelta);
    const float focusAngle = atan2(focusDelta.y, focusDelta.x);
    const float envelope = exp(-focusDistance * focusDistance * 2.3);
    const float vortexAngle = vortex * envelope *
        sin(time * 0.9 + focusDistance * 7.0);
    const float cosine = cos(vortexAngle);
    const float sine = sin(vortexAngle);
    float2 warpedPoint = float2(
        cosine * focusDelta.x - sine * focusDelta.y,
        sine * focusDelta.x + cosine * focusDelta.y
    ) + focusPoint;
    warpedPoint += float2(
        sin(point.y * 3.4 + time),
        cos(point.x * 3.1 - time * 0.8)
    ) * warp * 0.055;

    const int waveCount = clamp(int(round(symmetry)), 4, 12);
    float field = 0.0;
    float secondary = 0.0;
    float energy = 0.0;

    for (int index = 0; index < 12; ++index) {
        if (index >= waveCount) {
            continue;
        }
        const float directionAngle =
            6.28318531 * float(index) / float(waveCount);
        const float2 direction = float2(
            cos(directionAngle),
            sin(directionAngle)
        );
        const float phase =
            dot(warpedPoint, direction) * scale * 3.2 +
            time * (0.32 + 0.06 * float(index % 3)) +
            sin(float(index) * 2.13) * 1.7 +
            focusAngle * vortex * 0.15;
        const float wave = cos(phase);
        field += wave;
        secondary += sin(phase * 0.618 + float(index) * 0.9);
        energy += wave * wave;
    }

    field /= float(waveCount);
    secondary /= float(waveCount);
    energy /= float(waveCount);

    const float ridges = pow(
        saturate(1.0 - abs(sin(field * 8.0 * contrast))),
        2.4
    );
    const float nodes = pow(
        saturate(1.0 - abs(secondary)),
        3.0
    );
    const float facets = smoothstep(0.22, 0.88, energy);
    const float palettePhase = 0.5 + 0.5 * sin(
        field * 7.0 +
        secondary * 4.0 +
        time * 0.34
    );
    float3 crystalColor = mix(
        float3(colorA.rgb),
        float3(colorB.rgb),
        palettePhase
    );
    crystalColor = mix(
        crystalColor,
        float3(colorC.rgb),
        nodes * 0.72 + facets * 0.16
    );

    float3 result = float3(background.rgb);
    result += crystalColor * ridges * (0.48 + glow * 0.92);
    result += mix(
        float3(colorB.rgb),
        float3(colorA.rgb),
        facets
    ) * nodes * glow * 0.36;
    result += crystalColor * facets * 0.08;

    const float focusHalo = exp(-focusDistance * 5.5) *
        (0.5 + 0.5 * sin(focusDistance * 38.0 - time * 2.0));
    result += float3(colorC.rgb) * focusHalo * vortex * 0.12;
    const float vignette = 1.0 - smoothstep(0.70, 1.30, length(point));
    result *= 0.68 + vignette * 0.32;
    return half4(half3(saturate(result)), 1.0h);
}
