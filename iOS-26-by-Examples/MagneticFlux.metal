#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

float2 magneticPoleField(float2 point, float2 pole, float charge) {
    const float2 delta = point - pole;
    const float distanceSquared = max(dot(delta, delta), 0.003);
    return charge * delta / (distanceSquared * sqrt(distanceSquared));
}

float magneticPotential(float2 point, float2 pole, float charge) {
    return charge / sqrt(max(dot(point - pole, point - pole), 0.008));
}

float2 magneticRotate(float2 point, float angle) {
    const float sine = sin(angle);
    const float cosine = cos(angle);
    return float2(
        cosine * point.x - sine * point.y,
        sine * point.x + cosine * point.y
    );
}

[[ stitchable ]]
half4 magneticFlux(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 northColor,
    half4 southColor,
    float cellSize,
    float glyphLength,
    float thickness,
    float fieldStrength,
    float orbitRadius,
    float contourGlow
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;

    const float2 northPole = focusPoint;
    const float2 southPole = float2(
        cos(time * 0.71),
        sin(time * 0.57)
    ) * orbitRadius;
    const float2 guidePole = float2(
        cos(time * 0.31 + 2.2),
        sin(time * 0.43 + 2.2)
    ) * orbitRadius * 0.72;

    float2 field =
        magneticPoleField(point, northPole, 1.0) +
        magneticPoleField(point, southPole, -1.0) +
        magneticPoleField(point, guidePole, 0.42);
    field *= fieldStrength;

    const float fieldMagnitude = length(field);
    const float fieldAngle = atan2(field.y, field.x);
    const float potential =
        magneticPotential(point, northPole, 1.0) +
        magneticPotential(point, southPole, -1.0) +
        magneticPotential(point, guidePole, 0.42);

    const float2 cellPoint = fract(position / max(cellSize, 1.0)) - 0.5;
    const float2 alignedPoint = magneticRotate(cellPoint, -fieldAngle);
    const float body =
        (1.0 - smoothstep(
            thickness,
            thickness + 0.035,
            abs(alignedPoint.y)
        )) *
        (1.0 - smoothstep(
            glyphLength,
            glyphLength + 0.055,
            abs(alignedPoint.x)
        ));
    const float arrowA = 1.0 - smoothstep(
        thickness,
        thickness + 0.035,
        abs(alignedPoint.y - (glyphLength - alignedPoint.x) * 0.48)
    );
    const float arrowB = 1.0 - smoothstep(
        thickness,
        thickness + 0.035,
        abs(alignedPoint.y + (glyphLength - alignedPoint.x) * 0.48)
    );
    const float arrowMask = smoothstep(glyphLength * 0.30, glyphLength, alignedPoint.x);
    const float glyph = saturate(body + (arrowA + arrowB) * arrowMask);

    const float orientation = 0.5 + 0.5 * sin(fieldAngle);
    const float3 glyphColor = mix(
        float3(southColor.rgb),
        float3(northColor.rgb),
        orientation
    );
    const float energy = saturate(log2(1.0 + fieldMagnitude) * 0.34);
    const float contour = pow(
        0.5 + 0.5 * cos(potential * 2.4 - time * 0.34),
        22.0
    );

    const float radial = length(point);
    float3 result = float3(background.rgb) * (0.88 - radial * 0.12);
    result += mix(
        float3(southColor.rgb),
        float3(northColor.rgb),
        saturate(potential * 0.12 + 0.5)
    ) * contour * contourGlow * 0.13;
    result += glyphColor * glyph * (0.30 + energy * 0.82);

    const float northGlow = exp(-length(point - northPole) * 15.0);
    const float southGlow = exp(-length(point - southPole) * 15.0);
    result += float3(northColor.rgb) * northGlow * 0.45;
    result += float3(southColor.rgb) * southGlow * 0.45;
    return half4(half3(saturate(result)), 1.0h);
}
