#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

float2 glassRotate(float2 point, float angle) {
    const float sine = sin(angle);
    const float cosine = cos(angle);
    return float2(
        cosine * point.x - sine * point.y,
        sine * point.x + cosine * point.y
    );
}

float glassOrbitDistance(
    float3 point,
    float time,
    float ringRadius,
    float tubeRadius,
    float distortion
) {
    point.xz = glassRotate(point.xz, time * 0.42);
    point.xy = glassRotate(point.xy, 0.48 + sin(time * 0.31) * 0.24);

    const float ripple = distortion * (
        sin(point.x * 5.0 + time * 1.1) *
        sin(point.y * 4.0 - time * 0.8) *
        sin(point.z * 5.0 + time * 0.6)
    );
    const float2 torus = float2(length(point.xz) - ringRadius, point.y);
    return length(torus) - tubeRadius + ripple;
}

float3 glassOrbitNormal(
    float3 point,
    float time,
    float ringRadius,
    float tubeRadius,
    float distortion
) {
    const float epsilon = 0.002;
    const float2 offset = float2(epsilon, 0.0);
    return normalize(float3(
        glassOrbitDistance(point + offset.xyy, time, ringRadius, tubeRadius, distortion) -
            glassOrbitDistance(point - offset.xyy, time, ringRadius, tubeRadius, distortion),
        glassOrbitDistance(point + offset.yxy, time, ringRadius, tubeRadius, distortion) -
            glassOrbitDistance(point - offset.yxy, time, ringRadius, tubeRadius, distortion),
        glassOrbitDistance(point + offset.yyx, time, ringRadius, tubeRadius, distortion) -
            glassOrbitDistance(point - offset.yyx, time, ringRadius, tubeRadius, distortion)
    ));
}

float glassOrbitHash(float2 point) {
    float3 p = fract(float3(point.xyx) * 0.1031);
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

[[ stitchable ]]
half4 glassOrbit(
    float2 position,
    float2 size,
    float time,
    half4 background,
    half4 glassColor,
    half4 highlightColor,
    float ringRadius,
    float tubeRadius,
    float distortion,
    float glow
) {
    const float2 safeSize = max(size, float2(1.0));
    float2 point = position / safeSize * 2.0 - 1.0;
    point.x *= safeSize.x / safeSize.y;

    const float vignette = saturate(1.0 - dot(point, point) * 0.34);
    float3 color = float3(background.rgb) * (0.68 + vignette * 0.32);

    const float2 starCell = floor(position / 24.0);
    const float starSeed = glassOrbitHash(starCell);
    const float2 starPoint = fract(position / 24.0) - 0.5;
    const float star = step(0.975, starSeed) *
        smoothstep(0.075, 0.0, length(starPoint)) *
        (0.45 + 0.55 * sin(time * (0.5 + starSeed) + starSeed * 19.0));
    color += float3(highlightColor.rgb) * star * 0.34;

    const float3 rayOrigin = float3(0.0, 0.0, 3.25);
    const float3 rayDirection = normalize(float3(point.x, -point.y, -1.9));
    float travel = 0.0;
    float nearest = 10.0;
    bool hit = false;

    for (uint index = 0; index < 56; ++index) {
        const float3 samplePoint = rayOrigin + rayDirection * travel;
        const float distance = glassOrbitDistance(
            samplePoint,
            time,
            ringRadius,
            tubeRadius,
            distortion
        );
        nearest = min(nearest, abs(distance));
        if (abs(distance) < 0.0015) {
            hit = true;
            break;
        }
        travel += max(abs(distance) * 0.72, 0.006);
        if (travel > 7.0) {
            break;
        }
    }

    const float aura = exp(-nearest * 18.0) * glow * 0.16;
    color += float3(glassColor.rgb) * aura;

    if (hit) {
        const float3 surface = rayOrigin + rayDirection * travel;
        const float3 normal = glassOrbitNormal(
            surface,
            time,
            ringRadius,
            tubeRadius,
            distortion
        );
        const float3 viewDirection = -rayDirection;
        const float fresnel = pow(1.0 - saturate(dot(normal, viewDirection)), 3.2);
        const float3 lightDirection = normalize(float3(-0.45, 0.72, 0.55));
        const float diffuse = saturate(dot(normal, lightDirection));
        const float specular = pow(
            saturate(dot(reflect(-lightDirection, normal), viewDirection)),
            52.0
        );
        const float internalBand = 0.5 + 0.5 * sin(
            surface.x * 8.0 +
            surface.y * 5.0 -
            surface.z * 7.0 +
            time * 1.4
        );

        float3 surfaceColor = mix(
            float3(glassColor.rgb) * (0.24 + diffuse * 0.42),
            float3(highlightColor.rgb),
            fresnel
        );
        surfaceColor += float3(glassColor.rgb) * internalBand * 0.22;
        surfaceColor += float3(highlightColor.rgb) * specular * 1.4;
        color = mix(color, surfaceColor, 0.72 + fresnel * 0.28);
    }

    return half4(half3(color), 1.0h);
}
