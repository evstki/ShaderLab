#include <metal_stdlib>

using namespace metal;

constant uint kDitherMaximumTrailPoints = 12;
constant float2 kDitherTriangle[3] = {
    float2(-1.0, -1.0),
    float2( 3.0, -1.0),
    float2(-1.0,  3.0)
};
constant ushort kDitherBayer8x8[64] = {
     0, 48, 12, 60,  3, 51, 15, 63,
    32, 16, 44, 28, 35, 19, 47, 31,
     8, 56,  4, 52, 11, 59,  7, 55,
    40, 24, 36, 20, 43, 27, 39, 23,
     2, 50, 14, 62,  1, 49, 13, 61,
    34, 18, 46, 30, 33, 17, 45, 29,
    10, 58,  6, 54,  9, 57,  5, 53,
    42, 26, 38, 22, 41, 25, 37, 21
};

struct DitherFieldUniforms {
    float2 resolution;
    float time;
    uint trailCount;
    float4 field;
    float4 dither;
    float4 interaction;
    float4 background;
    float4 deepTeal;
    float4 darkCyan;
    float4 deepBlue;
    float4 mutedBlue;
    float4 accentBlue;
    float4 accentCyan;
};

struct DitherFieldVertexOut {
    float4 position [[position]];
};

vertex DitherFieldVertexOut ditherFieldVertex(uint vertexID [[vertex_id]]) {
    DitherFieldVertexOut output;
    output.position = float4(kDitherTriangle[vertexID], 0.0, 1.0);
    return output;
}

float ditherFieldHash(float2 p) {
    p = fract(p * float2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float ditherFieldFBM(float2 p) {
    float result = 0.0;
    float amplitude = 0.52;
    const float2x2 octaveTransform = float2x2(1.55, 1.18, -1.18, 1.55);

    for (uint octave = 0; octave < 3; ++octave) {
        result += amplitude * ditherFieldHash(p);
        p = octaveTransform * p + 11.7;
        amplitude *= 0.49;
    }
    return result;
}

fragment float4 ditherFieldFragment(
    DitherFieldVertexOut input [[stage_in]],
    constant DitherFieldUniforms& uniforms [[buffer(0)]],
    constant float4* trails [[buffer(1)]]
) {
    const float2 resolution = max(uniforms.resolution, float2(1.0));
    const float2 pixel = input.position.xy;
    float2 uv = pixel / resolution;

    // Metal fragment coordinates originate at the top-left. The field math
    // uses an upward-positive Y axis, while trail coordinates remain in UIKit
    // space and are flipped only when they are consumed below.
    uv.y = 1.0 - uv.y;

    const float aspect = resolution.x / resolution.y;
    float2 position = uv - 0.5;
    position.x *= aspect;

    const float2 broadFlow = float2(uniforms.time * 0.075, -uniforms.time * 0.045);
    const float broadNoise = ditherFieldFBM(position * uniforms.field.x + broadFlow);

    const float signedBroadNoise = broadNoise - 0.5;
    float2 detailPosition = position * 1.85;
    detailPosition += float2(signedBroadNoise, -signedBroadNoise) * uniforms.field.y;
    detailPosition -= broadFlow * 0.62;
    detailPosition += 4.7;
    const float detailNoise = ditherFieldFBM(detailPosition);

    // Two fBm samples keep the mobile fragment cost predictable: broadNoise
    // supplies the moving masses and detailNoise supplies their warped edge.
    const float combinedNoise = broadNoise * 0.42 + detailNoise * 0.58;

    const float boundary = uniforms.field.z + signedBroadNoise * uniforms.field.w;
    const float lowerFeather = 0.10 * uniforms.dither.x;
    const float upperFeather = 0.12 * uniforms.dither.x;
    const float upperHalfMask = smoothstep(
        boundary - lowerFeather,
        boundary + upperFeather,
        uv.y
    );
    const float density = smoothstep(0.20, 0.83, combinedNoise);

    const float cellSize = max(1.0, round(uniforms.dither.y));
    const uint2 cell = uint2(floor(pixel / cellSize));
    const uint bayerIndex = (cell.y & 7u) * 8u + (cell.x & 7u);
    const float bayer = (float(kDitherBayer8x8[bayerIndex]) + 0.5) / 64.0;
    const float coverage = saturate(
        (density - uniforms.dither.z) * uniforms.dither.w
    ) * upperHalfMask;
    const float fieldCell = step(bayer, coverage);

    const float shade = smoothstep(0.18, 0.82, combinedNoise);
    const float3 leftColor = mix(uniforms.deepTeal.rgb, uniforms.darkCyan.rgb, shade);
    const float3 rightColor = mix(uniforms.deepBlue.rgb, uniforms.mutedBlue.rgb, shade);
    const float3 fieldColor = mix(leftColor, rightColor, smoothstep(0.08, 0.92, uv.x));
    float3 color = mix(uniforms.background.rgb, fieldColor, fieldCell);

    const float cellSeed = ditherFieldHash(float2(cell) + 17.31);
    const float accentCell = step(1.0 - uniforms.interaction.x, cellSeed);
    const float accentChoice = step(0.5, ditherFieldHash(float2(cell) + 73.91));
    const float pulseSpeed = mix(0.55, 1.05, ditherFieldHash(float2(cell) + 9.47));
    const float pulsePhase = ditherFieldHash(float2(cell) + 31.73) * 6.2831853;
    const float pulse = 0.58 + 0.42 * sin(uniforms.time * pulseSpeed + pulsePhase);
    const float accentReveal = smoothstep(0.76, 0.96, combinedNoise) * upperHalfMask;
    const float3 ambientColor = mix(
        uniforms.accentBlue.rgb,
        uniforms.accentCyan.rgb,
        accentChoice
    );
    color = mix(color, ambientColor, saturate(accentCell * accentReveal * pulse));

    // Trail distance is evaluated from a Bayer-cell center, so the result is
    // a tiny cell mark instead of a soft circular glow.
    const float2 cellCenterPixel = (float2(cell) + 0.5) * cellSize;
    float2 cellCenterUV = cellCenterPixel / resolution;
    cellCenterUV.y = 1.0 - cellCenterUV.y;

    float strongestTrail = 0.0;
    float3 strongestTrailColor = uniforms.accentBlue.rgb;
    const float trailScale = uniforms.interaction.y;
    for (uint index = 0; index < min(uniforms.trailCount, kDitherMaximumTrailPoints); ++index) {
        float2 trailPosition = trails[index].xy;
        trailPosition.y = 1.0 - trailPosition.y;

        float2 delta = cellCenterUV - trailPosition;
        delta.x *= aspect;
        const float influence = (
            1.0 - smoothstep(0.0006 * trailScale, 0.0052 * trailScale, length(delta))
        ) * trails[index].z;

        if (influence > strongestTrail) {
            strongestTrail = influence;
            const float choice = step(0.5, ditherFieldHash(trailPosition * 173.0));
            strongestTrailColor = mix(
                uniforms.accentBlue.rgb,
                uniforms.accentCyan.rgb,
                choice
            );
        }
    }
    color = mix(color, strongestTrailColor, saturate(strongestTrail));

    return float4(color, 1.0);
}
