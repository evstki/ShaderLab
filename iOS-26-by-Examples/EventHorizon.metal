#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

static float eventHash(float2 point) {
    point = fract(point * float2(123.34, 456.21));
    point += dot(point, point + 45.32);
    return fract(point.x * point.y);
}

static float eventStars(float2 point, float density, float seed) {
    const float2 gridPoint = point * density;
    const float2 cell = floor(gridPoint);
    float2 local = fract(gridPoint) - 0.5;
    const float random = eventHash(cell + seed * 17.0);
    const float2 offset = float2(
        eventHash(cell + seed * 31.0),
        eventHash(cell + seed * 53.0)
    ) - 0.5;
    local -= offset * 0.58;
    const float radius = mix(0.035, 0.11, random);
    const float star = smoothstep(radius, 0.0, length(local));
    return star * smoothstep(0.91, 1.0, random);
}

static float2 eventRotate(float2 point, float angle) {
    const float cosine = cos(angle);
    const float sine = sin(angle);
    return float2(
        cosine * point.x - sine * point.y,
        sine * point.x + cosine * point.y
    );
}

[[ stitchable ]]
half4 eventHorizon(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 hotColor,
    half4 coolColor,
    float gravity,
    float horizonRadius,
    float diskRadius,
    float diskTilt,
    float starDensity,
    float flare
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;
    point -= focusPoint * 0.38;

    const float radius = length(point);
    const float angle = atan2(point.y, point.x);
    const float bend = gravity * horizonRadius * horizonRadius /
        max(radius * radius, 0.012);
    const float lensedAngle = angle + bend * 0.78;
    const float lensedRadius = radius + bend * 0.075;
    const float2 lensedPoint =
        float2(cos(lensedAngle), sin(lensedAngle)) * lensedRadius;

    float stars = eventStars(lensedPoint + time * 0.003, starDensity, 1.0);
    stars += eventStars(
        lensedPoint * 1.73 - time * 0.002,
        starDensity * 0.58,
        4.0
    ) * 0.62;
    const float lensMagnification = 1.0 + exp(
        -abs(radius - horizonRadius * 1.42) * 38.0
    ) * gravity * 1.4;
    stars *= lensMagnification;

    float3 result = float3(background.rgb);
    result += mix(
        float3(coolColor.rgb),
        float3(1.0),
        0.72
    ) * stars;

    float2 diskPoint = eventRotate(point, -0.18);
    diskPoint.y /= max(sin(diskTilt), 0.12);
    const float diskDistance = length(diskPoint);
    const float innerRadius = horizonRadius * 1.34;
    const float diskBand =
        smoothstep(innerRadius, innerRadius + 0.05, diskDistance) *
        (1.0 - smoothstep(diskRadius - 0.09, diskRadius, diskDistance));
    const float diskAngle = atan2(diskPoint.y, diskPoint.x);
    const float rings = 0.58 + 0.42 * sin(
        diskDistance * 118.0 -
        time * 5.0 +
        diskAngle * 2.0
    );
    const float turbulence = 0.72 + 0.28 * sin(
        diskDistance * 47.0 +
        diskAngle * 8.0 +
        time * 2.7
    );
    const float doppler = smoothstep(
        -diskRadius,
        diskRadius,
        diskPoint.x
    );
    const float radialHeat = pow(
        saturate(1.0 - (diskDistance - innerRadius) /
            max(diskRadius - innerRadius, 0.01)),
        0.42
    );
    const float3 diskColor = mix(
        float3(coolColor.rgb),
        float3(hotColor.rgb),
        doppler
    );
    const float rearSide = mix(0.54, 1.0, step(0.0, diskPoint.y));
    result += diskColor *
        diskBand *
        (0.45 + rings * 0.55) *
        turbulence *
        radialHeat *
        rearSide *
        (0.85 + flare);

    const float photonRing = exp(
        -abs(radius - horizonRadius * 1.20) * 92.0
    );
    result += mix(
        float3(hotColor.rgb),
        float3(1.0),
        0.68
    ) * photonRing * (0.35 + flare * 0.72);

    const float blackHole = smoothstep(
        horizonRadius,
        horizonRadius + 0.008,
        radius
    );
    result *= blackHole;

    const float outerGlow = exp(
        -abs(radius - horizonRadius * 1.65) * 15.0
    );
    result += float3(coolColor.rgb) * outerGlow * gravity * 0.055;
    const float vignette = 1.0 - smoothstep(0.75, 1.32, length(point));
    result *= 0.60 + vignette * 0.40;
    return half4(half3(saturate(result)), 1.0h);
}
