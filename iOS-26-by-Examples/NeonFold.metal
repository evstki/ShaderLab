#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

[[ stitchable ]]
half4 neonFold(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    float layers,
    float folds,
    float lineWidth,
    float rotation,
    float pulse,
    float bloom
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;
    point -= focusPoint * 0.42;

    const float radialDistance = length(point);
    const int foldCount = clamp(int(round(folds)), 3, 12);
    const int layerCount = clamp(int(round(layers)), 4, 12);
    const float sector = 6.28318531 / float(foldCount);
    const float angle = atan2(point.y, point.x) +
        time * rotation * 0.18 +
        log(radialDistance + 0.12) * rotation * 0.34;
    const float localAngle =
        fract(angle / sector + 0.5) * sector - sector * 0.5;
    const float polygonBoundary = cos(3.14159265 / float(foldCount)) /
        max(cos(localAngle), 0.08);
    const float polygonRadius = radialDistance /
        max(polygonBoundary, 0.08);

    float3 result = float3(background.rgb);
    for (int index = 0; index < 12; ++index) {
        if (index >= layerCount) {
            continue;
        }
        const float layer = float(index) / float(layerCount);
        const float depth = fract(
            layer + time * 0.12 + 0.08
        );
        const float targetRadius = mix(
            0.035,
            1.48,
            pow(depth, 1.62)
        );
        const float distanceToFrame = abs(
            polygonRadius - targetRadius
        );
        const float width = lineWidth * (0.48 + depth * 0.92);
        const float core = smoothstep(
            width,
            0.0,
            distanceToFrame
        );
        const float halo = exp(
            -distanceToFrame / max(width * 5.2, 0.001)
        );
        const float travelPulse = 0.62 + 0.38 * sin(
            depth * 18.0 -
            time * 3.5 +
            float(index) * 0.7
        ) * pulse;
        const float3 layerColor = mix(
            float3(colorB.rgb),
            float3(colorA.rgb),
            depth
        );
        result += layerColor *
            (core * 0.72 + halo * bloom * 0.22) *
            travelPulse;
    }

    const float boundaryDistance =
        abs(abs(localAngle) - sector * 0.5) *
        max(radialDistance, 0.08);
    const float rail = exp(
        -boundaryDistance / max(lineWidth * 2.8, 0.002)
    ) * smoothstep(0.03, 0.22, radialDistance);
    const float railPulse = 0.55 + 0.45 * sin(
        radialDistance * 24.0 - time * 4.2
    );
    result += mix(
        float3(colorA.rgb),
        float3(colorB.rgb),
        railPulse
    ) * rail * (0.16 + bloom * 0.25);

    const float center = exp(-radialDistance * 10.0);
    result += mix(
        float3(colorB.rgb),
        float3(colorA.rgb),
        0.5 + 0.5 * sin(time * 2.0)
    ) * center * (0.35 + pulse * 0.35);
    const float vignette = 1.0 - smoothstep(0.82, 1.36, radialDistance);
    result *= 0.60 + vignette * 0.40;
    return half4(half3(saturate(result)), 1.0h);
}
