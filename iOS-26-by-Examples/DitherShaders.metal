/*
 Paper Shaders Dithering Metal port.

 Adapted from @paper-design/shaders 0.0.78 (Apache-2.0).
 The original WebGL shader was changed to use Metal coordinates, native sRGB
 output, and a fixed Wave + 4x4 Bayer path for this iOS example.
 See THIRD_PARTY_NOTICES.md and Licenses/PaperShaders-LICENSE.txt.
*/

#include <metal_stdlib>

using namespace metal;

constant float2 kDitherTriangle[3] = {
    float2(-1.0, -1.0),
    float2( 3.0, -1.0),
    float2(-1.0,  3.0)
};

constant ushort kPaperBayer4x4[16] = {
     0,  8,  2, 10,
    12,  4, 14,  6,
     3, 11,  1,  9,
    15,  7, 13,  5
};

struct DitherFieldUniforms {
    // xy: resolution, z: time, w: pixel ratio
    float4 viewport;
    float4 colorBack;
    float4 colorFront;
    // x: dot size, y: scale, z: rotation degrees, w: horizontal offset
    float4 transform;
    // x: vertical offset, y/z: origin, w: fit mode
    float4 positioning;
};

struct DitherFieldVertexOut {
    float4 position [[position]];
};

vertex DitherFieldVertexOut ditherFieldVertex(uint vertexID [[vertex_id]]) {
    DitherFieldVertexOut output;
    output.position = float4(kDitherTriangle[vertexID], 0.0, 1.0);
    return output;
}

float paperBayer4x4(float2 uv) {
    const int2 position = int2(fract(uv / 4.0) * 4.0);
    const int index = position.y * 4 + position.x;
    return float(kPaperBayer4x4[index]) / 16.0;
}

fragment float4 ditherFieldFragment(
    DitherFieldVertexOut input [[stage_in]],
    constant DitherFieldUniforms& uniforms [[buffer(0)]]
) {
    const float2 resolution = max(uniforms.viewport.xy, float2(1.0));
    const float time = uniforms.viewport.z;
    const float pixelRatio = max(uniforms.viewport.w, 0.001);
    const float dotSize = max(uniforms.transform.x, 0.1);
    const float scale = max(uniforms.transform.y, 0.01);

    // WebGL's gl_FragCoord has an upward-positive Y axis. Metal's stage-in
    // position is top-down, so mirror Y before reproducing the source math.
    const float2 fragmentPosition = float2(
        input.position.x,
        resolution.y - input.position.y
    );

    const float pixelSize = dotSize * pixelRatio;
    const float2 pixelGridUV = (
        fragmentPosition - 0.5 * resolution
    ) / pixelSize;
    const float2 pixelizedFragment = (floor(pixelGridUV) + 0.5) * pixelSize;
    float2 shapeUV = pixelizedFragment / resolution;

    // The supplied Wave preset uses Paper's object sizing path with fit=none,
    // centered origin, and no explicit world size.
    const float objectBoxSize = min(resolution.x, resolution.y);
    const float2 objectWorldScale = resolution / max(objectBoxSize, 1.0);
    shapeUV *= objectWorldScale;
    shapeUV += float2(-uniforms.transform.w, uniforms.positioning.x);
    shapeUV /= scale;

    const float radians = uniforms.transform.z * M_PI_F / 180.0;
    const float cosine = cos(radians);
    const float sine = sin(radians);
    shapeUV = float2(
        cosine * shapeUV.x - sine * shapeUV.y,
        sine * shapeUV.x + cosine * shapeUV.y
    );

    const float t = 0.5 * time;
    shapeUV *= 4.0;
    const float wave = (
        cos(0.5 * shapeUV.x - 2.0 * t)
        * sin(1.5 * shapeUV.x + t)
        * (0.75 + 0.25 * cos(3.0 * t))
    );
    const float shape = 1.0 - smoothstep(-1.0, 1.0, shapeUV.y + wave);

    float dithering = paperBayer4x4(pixelGridUV) - 0.5;
    const float foregroundAmount = step(0.5, shape + dithering);
    return mix(uniforms.colorBack, uniforms.colorFront, foregroundAmount);
}
