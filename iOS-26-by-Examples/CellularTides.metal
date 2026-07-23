#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

float2 cellularTidesHash(float2 point) {
    const float2 projection = float2(
        dot(point, float2(127.1, 311.7)),
        dot(point, float2(269.5, 183.3))
    );
    return fract(sin(projection) * 43758.5453);
}

[[ stitchable ]]
half4 cellularTides(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 colorA,
    half4 colorB,
    half4 edgeColor,
    float cellScale,
    float borderWidth,
    float lensStrength,
    float glow
) {
    const float2 safeSize = max(size, float2(1.0));
    const float aspect = safeSize.x / safeSize.y;
    float2 uv = position / safeSize;

    float2 lensDelta = uv - focus;
    lensDelta.x *= aspect;
    const float lensDistance = length(lensDelta);
    const float lensEnvelope = exp(-lensDistance * 4.2);
    const float lensWave = sin(lensDistance * 18.0 - time * 1.6);
    uv += normalize(lensDelta + 0.0001) *
        lensEnvelope * lensWave * lensStrength * 0.055;

    float2 point = uv;
    point.x *= aspect;
    point *= cellScale;

    const float2 cellID = floor(point);
    const float2 cellPoint = fract(point);
    float nearest = 10.0;
    float secondNearest = 10.0;
    float nearestIdentity = 0.0;
    float2 nearestVector = 0.0;

    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            const float2 neighbor = float2(x, y);
            const float2 identity = cellularTidesHash(cellID + neighbor);
            const float2 animatedCenter = 0.5 + 0.38 * sin(
                time * float2(0.82, 1.03) +
                identity * 6.2831853
            );
            const float2 delta = neighbor + animatedCenter - cellPoint;
            const float distance = dot(delta, delta);

            if (distance < nearest) {
                secondNearest = nearest;
                nearest = distance;
                nearestVector = delta;
                nearestIdentity = identity.x;
            } else if (distance < secondNearest) {
                secondNearest = distance;
            }
        }
    }

    nearest = sqrt(nearest);
    secondNearest = sqrt(secondNearest);
    const float borderDistance = secondNearest - nearest;
    const float border = 1.0 - smoothstep(
        borderWidth,
        borderWidth * 2.25,
        borderDistance
    );
    const float centerLight = 1.0 - smoothstep(0.08, 0.72, nearest);
    const float innerWave = 0.5 + 0.5 * cos(
        nearest * 19.0 -
        time * 1.4 +
        nearestIdentity * 8.0
    );
    const float directional = 0.5 + 0.5 * normalize(nearestVector + 0.0001).x;

    float3 cellColor = mix(
        float3(colorA.rgb),
        float3(colorB.rgb),
        saturate(nearestIdentity * 0.72 + directional * 0.28)
    );
    cellColor *= 0.48 + centerLight * 0.44 + innerWave * 0.14;

    float3 result = mix(
        float3(background.rgb),
        cellColor,
        0.78 + centerLight * 0.22
    );
    result = mix(result, float3(edgeColor.rgb), border * 0.76);
    result += float3(edgeColor.rgb) * border * glow * 0.18;

    const float focusRing = exp(-abs(lensDistance - 0.11) * 70.0) * lensStrength;
    result += float3(edgeColor.rgb) * focusRing * 0.20;
    return half4(half3(result), 1.0h);
}
