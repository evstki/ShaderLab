#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

float2 chromeRotate(float2 point, float angle) {
    const float sine = sin(angle);
    const float cosine = cos(angle);
    return float2(
        cosine * point.x - sine * point.y,
        sine * point.x + cosine * point.y
    );
}

float chromeSmoothMinimum(float valueA, float valueB, float amount) {
    const float blend = saturate(0.5 + 0.5 * (valueB - valueA) / amount);
    return mix(valueB, valueA, blend) - amount * blend * (1.0 - blend);
}

float chromeTorus(float3 point, float2 dimensions) {
    return length(float2(length(point.xz) - dimensions.x, point.y)) -
        dimensions.y;
}

float chromeMap(float3 point, float time, float twist) {
    point.xz = chromeRotate(point.xz, time * 0.24);
    point.xz = chromeRotate(point.xz, point.y * twist + time * 0.18);

    float3 ringA = point;
    float3 ringB = point;
    float3 ringC = point;
    ringB.xy = chromeRotate(ringB.xy, 1.047198);
    ringC.xy = chromeRotate(ringC.xy, -1.047198);

    const float distanceA = chromeTorus(ringA, float2(0.64, 0.13));
    const float distanceB = chromeTorus(ringB, float2(0.58, 0.12));
    const float distanceC = chromeTorus(ringC, float2(0.58, 0.12));
    return chromeSmoothMinimum(
        chromeSmoothMinimum(distanceA, distanceB, 0.18),
        distanceC,
        0.18
    );
}

float3 chromeNormal(float3 point, float time, float twist) {
    const float epsilon = 0.0025;
    const float2 offset = float2(epsilon, 0.0);
    return normalize(float3(
        chromeMap(point + offset.xyy, time, twist) -
            chromeMap(point - offset.xyy, time, twist),
        chromeMap(point + offset.yxy, time, twist) -
            chromeMap(point - offset.yxy, time, twist),
        chromeMap(point + offset.yyx, time, twist) -
            chromeMap(point - offset.yyx, time, twist)
    ));
}

[[ stitchable ]]
half4 chromeMatter(
    float2 position,
    float2 size,
    float time,
    float2 focus,
    half4 background,
    half4 reflectionA,
    half4 reflectionB,
    float steps,
    float twist,
    float cameraDistance,
    float reflectivity,
    float rimGlow
) {
    const float2 safeSize = max(size, float2(1.0));
    float2 screenPoint = position / safeSize * 2.0 - 1.0;
    screenPoint.x *= safeSize.x / safeSize.y;
    screenPoint.y *= -1.0;

    float3 rayOrigin = float3(0.0, 0.0, cameraDistance);
    float3 rayDirection = normalize(float3(screenPoint, -1.65));
    const float yaw = (focus.x - 0.5) * 1.5 + time * 0.10;
    const float pitch = (focus.y - 0.5) * 0.9;
    rayOrigin.xz = chromeRotate(rayOrigin.xz, yaw);
    rayDirection.xz = chromeRotate(rayDirection.xz, yaw);
    rayOrigin.yz = chromeRotate(rayOrigin.yz, pitch);
    rayDirection.yz = chromeRotate(rayDirection.yz, pitch);

    float travel = 0.0;
    float hit = 0.0;
    float3 surfacePoint = rayOrigin;
    for (uint index = 0; index < 64; ++index) {
        if (float(index) >= steps) {
            break;
        }
        surfacePoint = rayOrigin + rayDirection * travel;
        const float distance = chromeMap(surfacePoint, time, twist);
        if (distance < 0.002) {
            hit = 1.0;
            break;
        }
        travel += distance * 0.82;
        if (travel > 7.0) {
            break;
        }
    }

    const float horizon = saturate(screenPoint.y * 0.35 + 0.5);
    const float radial = length(screenPoint);
    float3 result = mix(
        float3(background.rgb) * 0.55,
        float3(background.rgb) * 1.45,
        horizon
    );
    result += mix(
        float3(reflectionA.rgb),
        float3(reflectionB.rgb),
        horizon
    ) * exp(-radial * 2.8) * 0.055;

    if (hit > 0.5) {
        const float3 normal = chromeNormal(surfacePoint, time, twist);
        const float3 reflected = reflect(rayDirection, normal);
        const float environmentBand = 0.5 + 0.5 * sin(
            reflected.x * 7.0 +
            reflected.y * 5.0 +
            reflected.z * 3.0
        );
        const float3 environment = mix(
            float3(reflectionA.rgb),
            float3(reflectionB.rgb),
            environmentBand
        );
        const float fresnel = pow(
            saturate(1.0 + dot(rayDirection, normal)),
            4.0
        );
        const float3 lightDirection = normalize(float3(-0.45, 0.72, 0.55));
        const float diffuse = saturate(dot(normal, lightDirection));
        const float specular = pow(
            saturate(dot(reflect(-lightDirection, normal), -rayDirection)),
            52.0
        );

        result = environment * (0.28 + reflectivity * 0.72);
        result += float3(0.08 + diffuse * 0.22);
        result += float3(1.0) * specular * 0.85;
        result += mix(
            float3(reflectionB.rgb),
            float3(reflectionA.rgb),
            environmentBand
        ) * fresnel * rimGlow * 0.48;
        result *= 0.80 + 0.20 * exp(-travel * 0.12);
    }

    return half4(half3(saturate(result)), 1.0h);
}
