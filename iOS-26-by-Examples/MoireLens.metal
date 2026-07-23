#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

[[ stitchable ]]
half4 moireLens(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    float frequency,
    float angleGap,
    float lineWidth,
    float lensRadius,
    float lensStrength,
    float drift
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;
    const float2 lensDelta = point - focusPoint;
    const float lensDistance = length(lensDelta);
    const float lensEnvelope = exp(
        -lensDistance * lensDistance /
        max(lensRadius * lensRadius, 0.001)
    );
    const float lensWave = sin(
        lensDistance * frequency * 0.82 -
        time * 1.6
    );
    const float2 lensDirection = lensDelta / max(lensDistance, 0.001);
    const float2 warpedPoint = point +
        lensDirection * lensEnvelope * lensWave * lensStrength * 0.10;

    const float baseAngle = time * 0.075;
    const float angleA = baseAngle - angleGap * 0.5;
    const float angleB = baseAngle + angleGap * 0.5;
    const float2 directionA = float2(cos(angleA), sin(angleA));
    const float2 directionB = float2(cos(angleB), sin(angleB));

    const float phaseA =
        dot(warpedPoint, directionA) * frequency * 3.14159265 +
        time * drift;
    const float phaseB =
        dot(warpedPoint, directionB) * frequency * 3.14159265 -
        time * drift +
        sin(length(warpedPoint) * frequency * 0.34 - time) * 1.15;
    const float signalA = sin(phaseA);
    const float signalB = sin(phaseB);
    const float screenA = smoothstep(
        1.0 - lineWidth,
        1.0,
        abs(signalA)
    );
    const float screenB = smoothstep(
        1.0 - lineWidth,
        1.0,
        abs(signalB)
    );
    const float interference = 0.5 + 0.5 * cos(phaseA - phaseB);
    const float beat = pow(interference, 3.0);

    const float radial = length(point);
    float3 result = float3(background.rgb) * (0.92 - radial * 0.13);
    result += float3(colorA.rgb) * screenA * (0.42 + beat * 0.20);
    result += float3(colorB.rgb) * screenB * (0.42 + (1.0 - beat) * 0.20);
    result += mix(
        float3(colorA.rgb),
        float3(colorB.rgb),
        interference
    ) * screenA * screenB * 0.18;

    const float lensRim = exp(
        -abs(lensDistance - lensRadius * 0.82) * 55.0
    );
    result += mix(
        float3(colorB.rgb),
        float3(colorA.rgb),
        interference
    ) * lensRim * lensStrength * 0.18;
    return half4(half3(saturate(result)), 1.0h);
}
