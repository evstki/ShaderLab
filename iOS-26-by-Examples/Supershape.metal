#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

static float superformula(
    float angle,
    float symmetry,
    float n1,
    float n2,
    float n3
) {
    const float first = pow(
        abs(cos(symmetry * angle * 0.25)),
        max(n2, 0.02)
    );
    const float second = pow(
        abs(sin(symmetry * angle * 0.25)),
        max(n3, 0.02)
    );
    return clamp(
        pow(max(first + second, 0.0001), -1.0 / max(n1, 0.02)),
        0.10,
        4.0
    );
}

[[ stitchable ]]
half4 supershape(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    half4 colorC,
    float symmetry,
    float n1,
    float n2,
    float n3,
    float layers,
    float lineWidth,
    float twist,
    float radius
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= aspect;

    float2 focusPoint = focus * 2.0 - 1.0;
    focusPoint.x *= aspect;
    point -= focusPoint * 0.34;

    const float radialDistance = length(point);
    const float polarAngle = atan2(point.y, point.x);
    const int layerCount = clamp(int(round(layers)), 2, 8);
    float3 result = float3(background.rgb) *
        (0.86 - radialDistance * 0.16);

    for (int index = 0; index < 8; ++index) {
        if (index >= layerCount) {
            continue;
        }
        const float layer = float(index + 1) / float(layerCount + 1);
        const float direction = (index % 2 == 0) ? 1.0 : -1.0;
        const float animatedAngle =
            polarAngle +
            direction * time * (0.10 + layer * 0.12) +
            twist * (1.0 - layer) * 1.7;
        const float shapeRadius = superformula(
            animatedAngle,
            symmetry,
            n1,
            n2,
            n3
        );
        const float normalization = 0.55 + 0.45 / max(shapeRadius, 0.1);
        const float pulse = 1.0 + 0.055 * sin(
            time * 2.0 +
            float(index) * 1.3 +
            polarAngle * symmetry
        );
        const float targetRadius =
            radius * layer * shapeRadius * normalization * pulse;
        const float distanceToContour = abs(radialDistance - targetRadius);
        const float width = lineWidth * (0.72 + layer * 0.55);
        const float core = smoothstep(width, 0.0, distanceToContour);
        const float halo = exp(
            -distanceToContour / max(width * 5.5, 0.001)
        );

        float3 layerColor;
        if (layer < 0.5) {
            layerColor = mix(
                float3(colorA.rgb),
                float3(colorB.rgb),
                layer * 2.0
            );
        } else {
            layerColor = mix(
                float3(colorB.rgb),
                float3(colorC.rgb),
                (layer - 0.5) * 2.0
            );
        }
        result += layerColor * (core * 0.88 + halo * 0.22);
    }

    const float centerGlow = exp(-radialDistance * 7.0) *
        (0.5 + 0.5 * sin(time * 2.4));
    result += float3(colorA.rgb) * centerGlow * 0.24;
    const float vignette = 1.0 - smoothstep(0.78, 1.28, radialDistance);
    result *= 0.66 + vignette * 0.34;
    return half4(half3(saturate(result)), 1.0h);
}
