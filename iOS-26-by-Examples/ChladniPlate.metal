#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

float chladniMode(float2 point, float modeA, float modeB) {
    const float pi = 3.14159265;
    return
        sin(point.x * pi * modeA) * sin(point.y * pi * modeB) -
        sin(point.x * pi * modeB) * sin(point.y * pi * modeA);
}

float chladniHash(float2 point) {
    return fract(sin(dot(point, float2(127.1, 311.7))) * 43758.5453);
}

[[ stitchable ]]
half4 chladniPlate(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 sandColor,
    half4 glowColor,
    float modeA,
    float modeB,
    float sharpness,
    float grain,
    float vibration
) {
    const float2 safeSize = max(size, float2(1.0));
    float2 point = position / safeSize * 2.0 - 1.0;
    const float2 focusPoint = focus * 2.0 - 1.0;

    const float aspect = safeSize.x / safeSize.y;
    const float2 distancePoint = (point - focusPoint) * float2(aspect, 1.0);
    const float focusDistance = length(distancePoint);
    const float wave = sin(focusDistance * 18.0 - time * 2.4) *
        exp(-focusDistance * 1.8) * vibration * 0.035;
    point += normalize(distancePoint + 0.0001) * wave;

    const float fieldA = chladniMode(point, modeA, modeB);
    const float fieldB = chladniMode(point, modeA + 1.0, modeB + 2.0);
    const float morph = 0.5 + 0.5 * sin(time * 0.34);
    const float field = mix(fieldA, fieldB, morph * vibration * 0.72);
    const float node = exp(-abs(field) * max(sharpness, 1.0));

    const float grainValue = chladniHash(floor(position * 1.35));
    const float granular = mix(0.82, 0.45 + grainValue * 0.75, saturate(grain));
    const float sand = smoothstep(0.08, 0.72, node * granular);
    const float fineSand = smoothstep(0.42, 0.96, node) *
        smoothstep(0.18, 0.88, grainValue + grain * 0.16);

    const float plateWave = 0.5 + 0.5 * cos(field * 4.0 + time * 0.28);
    const float vignette = saturate(
        1.0 - dot(point * float2(0.62, 0.42), point * float2(0.62, 0.42))
    );

    float3 result = float3(background.rgb) * (0.72 + vignette * 0.28);
    result += float3(background.rgb) * plateWave * 0.12;
    result += float3(glowColor.rgb) * node * node * 0.20;
    result = mix(result, float3(sandColor.rgb), sand * 0.72);
    result += float3(sandColor.rgb) * fineSand * 0.28;

    const float focusRing = exp(-abs(focusDistance - 0.105) * 90.0);
    result += float3(glowColor.rgb) * focusRing * vibration * 0.20;
    return half4(half3(saturate(result)), 1.0h);
}
