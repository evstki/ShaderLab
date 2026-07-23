#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

float2 halftoneRotate(float2 point, float angle) {
    const float sine = sin(angle);
    const float cosine = cos(angle);
    return float2(
        cosine * point.x - sine * point.y,
        sine * point.x + cosine * point.y
    );
}

float halftoneField(float2 point, float time, float2 focus, float fieldScale) {
    point *= fieldScale;
    focus *= fieldScale;

    float density = 0.0;
    for (uint index = 0; index < 5; ++index) {
        const float item = float(index);
        const float phase = item * 1.256637;
        const float orbit = 0.27 + 0.10 * sin(time * 0.21 + phase);
        const float2 center = float2(
            cos(time * (0.19 + item * 0.025) + phase),
            sin(time * (0.23 + item * 0.021) + phase)
        ) * orbit;
        const float2 delta = point - center;
        density += exp(-dot(delta, delta) * (5.1 + item * 0.55));
    }

    const float2 focusDelta = point - focus;
    density += exp(-dot(focusDelta, focusDelta) * 8.0) * 0.92;

    const float ripple = 0.5 + 0.5 * sin(
        length(point) * 9.0 -
        time * 1.1 +
        atan2(point.y, point.x) * 2.0
    );
    return saturate(density * 0.34 + ripple * 0.13 - 0.08);
}

float halftoneDotMetric(float2 localPoint, float shape) {
    if (shape < 0.5) {
        return length(localPoint);
    }
    if (shape < 1.5) {
        return (abs(localPoint.x) + abs(localPoint.y)) * 0.72;
    }
    return max(abs(localPoint.x), abs(localPoint.y));
}

float halftoneCoverage(
    float2 pixelPosition,
    float cellSize,
    float angle,
    float amount,
    float softness,
    float shape
) {
    const float2 cellPosition =
        halftoneRotate(pixelPosition, angle) / max(cellSize, 1.0);
    const float2 localPoint = fract(cellPosition) - 0.5;
    const float metric = halftoneDotMetric(localPoint, shape);
    const float radius = mix(0.018, 0.47, sqrt(saturate(amount)));
    return 1.0 - smoothstep(
        radius - max(softness, 0.001),
        radius + max(softness, 0.001),
        metric
    );
}

[[ stitchable ]]
half4 chromaticHalftone(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    half4 colorC,
    float cellSize,
    float fieldScale,
    float contrast,
    float screenAngle,
    float chromaticSeparation,
    float dotSoftness,
    float glow,
    float dotShape
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;

    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;

    const float separation = chromaticSeparation * 0.042;
    const float2 offsetA = float2(separation, -separation * 0.45);
    const float2 offsetB = float2(-separation * 0.62, separation * 0.72);
    const float2 offsetC = float2(-separation * 0.30, -separation * 0.68);

    const float amountA = saturate(
        (halftoneField(point + offsetA, time, focusPoint, fieldScale) - 0.5) *
        contrast + 0.5
    );
    const float amountB = saturate(
        (halftoneField(point + offsetB, time + 1.7, focusPoint, fieldScale) - 0.5) *
        contrast + 0.5
    );
    const float amountC = saturate(
        (halftoneField(point + offsetC, time + 3.4, focusPoint, fieldScale) - 0.5) *
        contrast + 0.5
    );

    const float2 centeredPixel = position - safeSize * 0.5;
    const float pixelShift = cellSize * chromaticSeparation * 0.22;
    const float coverageA = halftoneCoverage(
        centeredPixel + float2(pixelShift, 0.0),
        cellSize,
        screenAngle,
        amountA,
        dotSoftness,
        dotShape
    );
    const float coverageB = halftoneCoverage(
        centeredPixel + float2(-pixelShift * 0.5, pixelShift * 0.8),
        cellSize,
        screenAngle + 1.047198,
        amountB,
        dotSoftness,
        dotShape
    );
    const float coverageC = halftoneCoverage(
        centeredPixel + float2(-pixelShift * 0.5, -pixelShift * 0.8),
        cellSize,
        screenAngle - 1.047198,
        amountC,
        dotSoftness,
        dotShape
    );

    const float coverageSum = coverageA + coverageB + coverageC;
    const float3 ink =
        float3(colorA.rgb) * coverageA +
        float3(colorB.rgb) * coverageB +
        float3(colorC.rgb) * coverageC;
    const float overlap = saturate((coverageSum - 1.0) * 0.5);

    float3 result = float3(background.rgb);
    result += ink * (0.28 + glow * 0.08);
    result += ink * ink * glow * 0.075;
    result += mix(
        float3(colorA.rgb),
        float3(colorC.rgb),
        0.5
    ) * overlap * glow * 0.05;

    const float2 vignettePoint = position / safeSize - 0.5;
    const float vignette = saturate(1.0 - dot(vignettePoint, vignettePoint) * 0.72);
    result *= 0.76 + vignette * 0.24;
    return half4(half3(saturate(result)), 1.0h);
}
