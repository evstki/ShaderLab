#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

static float oilHash(float2 point) {
    return fract(
        sin(dot(point, float2(127.1, 311.7))) * 43758.5453
    );
}

static float oilNoise(float2 point) {
    const float2 cell = floor(point);
    const float2 local = fract(point);
    const float2 curve = local * local * (3.0 - 2.0 * local);
    const float a = oilHash(cell);
    const float b = oilHash(cell + float2(1.0, 0.0));
    const float c = oilHash(cell + float2(0.0, 1.0));
    const float d = oilHash(cell + float2(1.0, 1.0));
    return mix(mix(a, b, curve.x), mix(c, d, curve.x), curve.y);
}

static float oilFBM(float2 point) {
    float value = 0.0;
    float amplitude = 0.52;
    for (int octave = 0; octave < 4; ++octave) {
        value += oilNoise(point) * amplitude;
        point = float2(
            point.x * 1.72 - point.y * 1.18,
            point.x * 1.18 + point.y * 1.72
        ) + 11.7;
        amplitude *= 0.48;
    }
    return value;
}

[[ stitchable ]]
half4 oilSlick(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    half4 colorC,
    float scale,
    float thickness,
    float distortion,
    float ripple,
    float gloss
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;
    const float2 focusDelta = point - focusPoint;
    const float focusDistance = length(focusDelta);

    float2 flowPoint = point * scale;
    const float warpA = oilFBM(
        flowPoint * 0.56 + float2(time * 0.23, -time * 0.16)
    );
    const float warpB = oilFBM(
        flowPoint * 0.72 + float2(-time * 0.18, time * 0.21) + 17.0
    );
    flowPoint += float2(warpA - 0.5, warpB - 0.5) *
        distortion * 2.4;

    const float broadFilm = oilFBM(
        flowPoint * 0.74 + float2(time * 0.08, -time * 0.11)
    );
    const float fineFilm = oilFBM(
        flowPoint * 1.45 - float2(time * 0.12, time * 0.07) + 31.0
    );
    const float touchRipple = sin(
        focusDistance * 34.0 - time * 3.8
    ) * exp(-focusDistance * 2.2) * ripple;
    const float filmThickness = thickness * (
        0.45 +
        broadFilm * 1.25 +
        fineFilm * 0.34 +
        touchRipple * 0.13
    );

    const float phase = filmThickness * 10.5 +
        broadFilm * 4.0 -
        fineFilm * 2.0;
    const float bandA = pow(0.5 + 0.5 * cos(phase), 2.0);
    const float bandB = pow(
        0.5 + 0.5 * cos(phase * 1.13 + 2.094),
        2.0
    );
    const float bandC = pow(
        0.5 + 0.5 * cos(phase * 0.91 + 4.188),
        2.0
    );
    const float bandTotal = max(bandA + bandB + bandC, 0.001);
    const float3 interferenceColor = (
        float3(colorA.rgb) * bandA +
        float3(colorB.rgb) * bandB +
        float3(colorC.rgb) * bandC
    ) / bandTotal;

    const float ribbon = pow(
        saturate(1.0 - abs(fract(filmThickness * 1.35) - 0.5) * 2.0),
        5.0
    );
    const float highlight = pow(
        saturate(
            0.5 +
            0.5 * sin(
                flowPoint.x * 0.74 -
                flowPoint.y * 0.46 +
                broadFilm * 5.0
            )
        ),
        10.0
    ) * gloss;

    float3 result = float3(background.rgb);
    result = mix(result, interferenceColor, 0.58 + ribbon * 0.26);
    result += interferenceColor * ribbon * 0.32;
    result += mix(
        float3(colorA.rgb),
        float3(1.0),
        0.72
    ) * highlight * 0.34;
    result += float3(colorB.rgb) *
        exp(-focusDistance * 5.0) *
        abs(touchRipple) *
        0.10;

    const float vignette = 1.0 - smoothstep(0.72, 1.28, length(point));
    result *= 0.72 + vignette * 0.28;
    return half4(half3(saturate(result)), 1.0h);
}
