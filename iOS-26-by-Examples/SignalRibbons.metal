#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

[[ stitchable ]]
half4 signalRibbons(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    float ribbonCount,
    float frequency,
    float amplitude,
    float thickness,
    float bloom
) {
    const float2 safeSize = max(size, float2(1.0));
    float2 point = position / safeSize * 2.0 - 1.0;
    const float aspect = safeSize.x / safeSize.y;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;

    const float radial = length(point);
    float3 result = float3(background.rgb) * (1.0 - radial * 0.12);

    const float gridX = pow(0.5 + 0.5 * cos(point.x * 18.0), 18.0);
    const float gridY = pow(0.5 + 0.5 * cos(point.y * 18.0), 18.0);
    result += mix(float3(colorA.rgb), float3(colorB.rgb), 0.5) *
        (gridX + gridY) * 0.012;

    const float attractionDistance = length(point - focusPoint);
    const float attraction = exp(-attractionDistance * 2.6);

    for (uint index = 0; index < 8; ++index) {
        const float active = step(float(index) + 0.5, ribbonCount);
        const float count = max(ribbonCount, 2.0);
        const float identity = float(index) / max(count - 1.0, 1.0);
        const float centeredIdentity = identity * 2.0 - 1.0;
        const float phase = centeredIdentity * 2.4;

        const float baseWave =
            sin(point.y * frequency + time * 1.15 + phase) +
            0.34 * sin(point.y * frequency * 2.15 - time * 0.72 - phase * 1.7);
        float curveX = centeredIdentity * 0.48 + amplitude * baseWave;
        curveX += (focusPoint.x - curveX) * attraction * 0.42;

        const float distance = abs(point.x - curveX);
        const float core = 1.0 - smoothstep(thickness, thickness * 2.25, distance);
        const float halo = exp(-distance / max(thickness * 5.5, 0.001)) * bloom;
        const float packet = 0.62 + 0.38 * sin(
            point.y * 8.0 -
            time * (1.6 + identity * 0.8) +
            phase * 2.0
        );
        const float3 ribbonColor = mix(
            float3(colorA.rgb),
            float3(colorB.rgb),
            saturate(identity * 0.75 + packet * 0.25)
        );

        result += ribbonColor * active * (core * (0.72 + packet * 0.48) + halo * 0.16);
    }

    const float focusRing = exp(-abs(attractionDistance - 0.105) * 90.0) * 0.22;
    result += float3(colorB.rgb) * focusRing;

    return half4(half3(result), 1.0h);
}
