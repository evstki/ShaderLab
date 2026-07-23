#include <metal_stdlib>

using namespace metal;

constant float2 kReactionTriangle[3] = {
    float2(-1.0, -1.0),
    float2( 3.0, -1.0),
    float2(-1.0,  3.0)
};
constant float2 kReactionSeeds[14] = {
    float2(0.16, 0.14),
    float2(0.38, 0.10),
    float2(0.71, 0.16),
    float2(0.88, 0.28),
    float2(0.24, 0.34),
    float2(0.55, 0.31),
    float2(0.76, 0.43),
    float2(0.13, 0.56),
    float2(0.43, 0.52),
    float2(0.91, 0.63),
    float2(0.28, 0.72),
    float2(0.64, 0.75),
    float2(0.47, 0.91),
    float2(0.82, 0.88)
};

struct ReactionUniforms {
    uint2 resolution;
    float timeStep;
    float feed;
    float kill;
    float diffusionA;
    float diffusionB;
    float brushRadius;
    float4 brush;
    float4 background;
    float4 lowColor;
    float4 highColor;
    float4 accentColor;
};

struct ReactionVertexOut {
    float4 position [[position]];
};

float2 reactionRead(
    texture2d<half, access::read> texture,
    int2 coordinate,
    uint2 resolution
) {
    const int2 maximum = int2(resolution) - 1;
    return float2(texture.read(uint2(clamp(coordinate, int2(0), maximum))).rg);
}

kernel void reactionReset(
    texture2d<half, access::write> target [[texture(0)]],
    constant ReactionUniforms& uniforms [[buffer(0)]],
    uint2 id [[thread_position_in_grid]]
) {
    if (any(id >= uniforms.resolution)) {
        return;
    }

    const float2 uv = (float2(id) + 0.5) / float2(uniforms.resolution);
    const float aspect = float(uniforms.resolution.x) / float(uniforms.resolution.y);
    float seed = 0.0;
    for (uint index = 0; index < 14; ++index) {
        float2 delta = uv - kReactionSeeds[index];
        delta.x *= aspect;
        const float radius = 0.036 + float(index % 4) * 0.005;
        seed = max(
            seed,
            1.0 - smoothstep(radius, radius + 0.008, length(delta))
        );
    }

    const float chemicalB = seed;
    const float chemicalA = 1.0 - chemicalB * 0.52;
    target.write(half4(half(chemicalA), half(chemicalB), 0.0h, 1.0h), id);
}

kernel void reactionUpdate(
    texture2d<half, access::read> source [[texture(0)]],
    texture2d<half, access::write> target [[texture(1)]],
    constant ReactionUniforms& uniforms [[buffer(0)]],
    uint2 id [[thread_position_in_grid]]
) {
    if (any(id >= uniforms.resolution)) {
        return;
    }

    const int2 coordinate = int2(id);
    const float2 center = reactionRead(source, coordinate, uniforms.resolution);

    float2 laplacian = -center;
    laplacian += reactionRead(source, coordinate + int2( 1,  0), uniforms.resolution) * 0.20;
    laplacian += reactionRead(source, coordinate + int2(-1,  0), uniforms.resolution) * 0.20;
    laplacian += reactionRead(source, coordinate + int2( 0,  1), uniforms.resolution) * 0.20;
    laplacian += reactionRead(source, coordinate + int2( 0, -1), uniforms.resolution) * 0.20;
    laplacian += reactionRead(source, coordinate + int2( 1,  1), uniforms.resolution) * 0.05;
    laplacian += reactionRead(source, coordinate + int2(-1,  1), uniforms.resolution) * 0.05;
    laplacian += reactionRead(source, coordinate + int2( 1, -1), uniforms.resolution) * 0.05;
    laplacian += reactionRead(source, coordinate + int2(-1, -1), uniforms.resolution) * 0.05;

    const float reaction = center.x * center.y * center.y;
    float chemicalA = center.x + (
        uniforms.diffusionA * laplacian.x -
        reaction +
        uniforms.feed * (1.0 - center.x)
    ) * uniforms.timeStep;
    float chemicalB = center.y + (
        uniforms.diffusionB * laplacian.y +
        reaction -
        (uniforms.kill + uniforms.feed) * center.y
    ) * uniforms.timeStep;

    float2 uv = (float2(id) + 0.5) / float2(uniforms.resolution);
    float2 brushDelta = uv - uniforms.brush.xy;
    brushDelta.x *= float(uniforms.resolution.x) / float(uniforms.resolution.y);
    const float brush = (
        1.0 - smoothstep(
            uniforms.brushRadius * 0.72,
            uniforms.brushRadius,
            length(brushDelta)
        )
    ) * uniforms.brush.z;
    chemicalB = max(chemicalB, brush);
    chemicalA = min(chemicalA, 1.0 - brush * 0.48);

    target.write(
        half4(
            half(saturate(chemicalA)),
            half(saturate(chemicalB)),
            0.0h,
            1.0h
        ),
        id
    );
}

vertex ReactionVertexOut reactionVertex(uint vertexID [[vertex_id]]) {
    ReactionVertexOut output;
    output.position = float4(kReactionTriangle[vertexID], 0.0, 1.0);
    return output;
}

fragment float4 reactionFragment(
    ReactionVertexOut input [[stage_in]],
    texture2d<half, access::sample> state [[texture(0)]],
    constant ReactionUniforms& uniforms [[buffer(0)]]
) {
    constexpr sampler linearSampler(
        coord::normalized,
        address::clamp_to_edge,
        filter::linear
    );

    const float2 uv = input.position.xy / max(float2(uniforms.resolution), float2(1.0));
    const float2 pixel = 1.0 / max(float2(uniforms.resolution), float2(1.0));
    const float2 chemistry = float2(state.sample(linearSampler, uv).rg);
    const float left = float(state.sample(linearSampler, uv - float2(pixel.x, 0.0)).g);
    const float right = float(state.sample(linearSampler, uv + float2(pixel.x, 0.0)).g);
    const float up = float(state.sample(linearSampler, uv - float2(0.0, pixel.y)).g);
    const float down = float(state.sample(linearSampler, uv + float2(0.0, pixel.y)).g);

    const float amount = saturate(chemistry.y * uniforms.brush.w * 1.8);
    const float edge = saturate(length(float2(right - left, down - up)) * 6.0);
    const float body = smoothstep(0.015, 0.42, amount);
    const float peak = smoothstep(0.28, 0.86, amount);

    float3 color = mix(uniforms.background.rgb, uniforms.lowColor.rgb, body);
    color = mix(color, uniforms.highColor.rgb, peak);
    color = mix(color, uniforms.accentColor.rgb, edge * (0.35 + body * 0.65));

    const float chemicalBalance = saturate(chemistry.x - chemistry.y + 0.25);
    color *= 0.86 + chemicalBalance * 0.18;
    return float4(color, 1.0);
}
