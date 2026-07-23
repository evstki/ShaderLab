#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

float2 juliaBloomRotate(float2 point, float angle) {
    const float sine = sin(angle);
    const float cosine = cos(angle);
    return float2(
        cosine * point.x - sine * point.y,
        sine * point.x + cosine * point.y
    );
}

[[ stitchable ]]
half4 juliaBloom(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    float zoom,
    float iterations,
    float rotation,
    float glow
) {
    const float2 safeSize = max(size, float2(1.0));
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= safeSize.x / safeSize.y;
    point /= max(zoom, 0.05);
    point = juliaBloomRotate(point, time * rotation);

    const float2 focusOffset = (focus - 0.5) * float2(0.34, -0.28);
    const float2 constantValue = float2(-0.745, 0.113) +
        focusOffset +
        0.018 * float2(cos(time * 0.91), sin(time * 0.73));

    float2 value = point;
    float escapeIteration = iterations;
    float magnitudeSquared = dot(value, value);
    float orbitTrap = 10.0;

    for (uint index = 0; index < 64; ++index) {
        if (float(index) >= iterations) {
            break;
        }
        const float2 nextValue = float2(
            value.x * value.x - value.y * value.y,
            2.0 * value.x * value.y
        ) + constantValue;
        value = nextValue;
        magnitudeSquared = dot(value, value);
        orbitTrap = min(orbitTrap, abs(length(value) - 0.58));

        if (magnitudeSquared > 64.0) {
            escapeIteration = float(index);
            break;
        }
    }

    const bool escaped = escapeIteration < iterations;
    const float smoothEscape = escapeIteration + 1.0 -
        log2(max(log2(max(sqrt(magnitudeSquared), 1.001)), 0.001));
    const float progress = saturate(smoothEscape / max(iterations, 1.0));
    const float bands = 0.5 + 0.5 * cos(
        smoothEscape * 0.72 +
        length(point) * 5.0 -
        time * 1.3
    );
    const float palettePosition = saturate(progress * 0.72 + bands * 0.28);

    float3 fractalColor = mix(
        float3(colorA.rgb),
        float3(colorB.rgb),
        palettePosition
    );
    fractalColor *= 0.36 + bands * 0.82;

    const float trapGlow = exp(-orbitTrap * 22.0) * glow;
    fractalColor += mix(
        float3(colorB.rgb),
        float3(colorA.rgb),
        bands
    ) * trapGlow * 0.28;

    float3 result = float3(background.rgb);
    if (escaped) {
        result = mix(result, fractalColor, 0.78 + progress * 0.22);
    } else {
        const float interiorPulse = 0.5 + 0.5 * sin(
            atan2(value.y, value.x) * 5.0 +
            time * 0.8
        );
        result += float3(colorA.rgb) * trapGlow * 0.16;
        result += float3(colorB.rgb) * interiorPulse * 0.025;
    }

    const float vignette = saturate(1.0 - dot(point, point) * 0.12);
    result *= 0.72 + vignette * 0.28;
    return half4(half3(result), 1.0h);
}
