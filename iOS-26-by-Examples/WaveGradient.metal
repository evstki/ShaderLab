#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

[[ stitchable ]]
half4 waveGradient(
    float2 position,
    float2 size,
    float time,
    half4 topLeading,
    half4 topTrailing,
    half4 bottomLeading,
    half4 bottomTrailing,
    float strength,
    float softness
) {
    const float2 safeSize = max(size, float2(1.0));
    const float2 point = position / safeSize * 2.0 - 1.0;

    float2 warpedPoint = point;
    warpedPoint.x += strength * (
        0.28 * sin(point.y * 2.15 + time * 0.48) +
        0.09 * sin(point.y * 5.10 - time * 0.31)
    );
    warpedPoint.y += strength * (
        0.14 * sin(point.x * 1.85 - time * 0.37) +
        0.045 * cos(point.x * 4.40 + time * 0.26)
    );

    const float motionAmount = 0.07 * strength;
    const float2 topLeadingCenter = float2(-0.72, -0.78) +
        motionAmount * float2(sin(time * 0.29), cos(time * 0.23));
    const float2 topTrailingCenter = float2(0.70, -0.62) +
        motionAmount * float2(cos(time * 0.25), sin(time * 0.31));
    const float2 bottomLeadingCenter = float2(-0.60, 0.75) +
        motionAmount * float2(cos(time * 0.21), -sin(time * 0.27));
    const float2 bottomTrailingCenter = float2(0.68, 0.72) +
        motionAmount * float2(-sin(time * 0.24), cos(time * 0.28));

    const float falloff = mix(6.2, 1.55, saturate(softness));
    const float minimumWeight = 0.004;

    const float2 topLeadingDelta = warpedPoint - topLeadingCenter;
    const float2 topTrailingDelta = warpedPoint - topTrailingCenter;
    const float2 bottomLeadingDelta = warpedPoint - bottomLeadingCenter;
    const float2 bottomTrailingDelta = warpedPoint - bottomTrailingCenter;

    const float topLeadingWeight = exp2(-dot(topLeadingDelta, topLeadingDelta) * falloff) + minimumWeight;
    const float topTrailingWeight = exp2(-dot(topTrailingDelta, topTrailingDelta) * falloff) + minimumWeight;
    const float bottomLeadingWeight = exp2(-dot(bottomLeadingDelta, bottomLeadingDelta) * falloff) + minimumWeight;
    const float bottomTrailingWeight = exp2(-dot(bottomTrailingDelta, bottomTrailingDelta) * falloff) + minimumWeight;
    const float totalWeight = topLeadingWeight + topTrailingWeight + bottomLeadingWeight + bottomTrailingWeight;

    half3 color = (
        topLeading.rgb * half(topLeadingWeight) +
        topTrailing.rgb * half(topTrailingWeight) +
        bottomLeading.rgb * half(bottomLeadingWeight) +
        bottomTrailing.rgb * half(bottomTrailingWeight)
    ) / half(totalWeight);

    const float ribbonCenter =
        0.38 * sin(point.y * 1.70 + time * 0.43) +
        0.13 * sin(point.y * 4.35 - time * 0.22);
    const float ribbonDistance = abs(point.x - ribbonCenter);
    const float ribbonWidth = mix(0.10, 0.28, saturate(softness));
    const float ribbon = 1.0 - smoothstep(ribbonWidth, ribbonWidth + 0.42, ribbonDistance);
    const half3 paletteCenter =
        (topLeading.rgb + topTrailing.rgb + bottomLeading.rgb + bottomTrailing.rgb) * half(0.25);
    const half3 ribbonColor = mix(paletteCenter, half3(1.0h), half(0.48));

    color = mix(color, ribbonColor, half(ribbon * 0.38));
    return half4(color, 1.0h);
}
