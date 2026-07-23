#include <metal_stdlib>

using namespace metal;

struct ParticleFlowUniforms {
    float time;
    float deltaTime;
    float speed;
    float turbulence;
    float attraction;
    float damping;
    float pointSize;
    uint particleCount;
    float2 focus;
    float2 resolution;
    float4 background;
    float4 colorA;
    float4 colorB;
};

struct ParticleFlowVertexOut {
    float4 position [[position]];
    float pointSize [[point_size]];
    float3 color;
};

kernel void particleFlowUpdate(
    device const float4* source [[buffer(0)]],
    device float4* target [[buffer(1)]],
    constant ParticleFlowUniforms& uniforms [[buffer(2)]],
    uint id [[thread_position_in_grid]]
) {
    if (id >= uniforms.particleCount) {
        return;
    }

    float2 position = source[id].xy;
    float2 velocity = source[id].zw;
    const float phase = uniforms.time * 0.42;

    float2 flow = float2(
        sin(position.y * 3.7 + phase) +
            0.55 * cos((position.x + position.y) * 5.1 - phase * 0.7),
        -sin(position.x * 3.3 - phase * 0.9) +
            0.55 * cos((position.x - position.y) * 4.6 + phase)
    );
    flow = normalize(flow + 0.0001);

    const float2 focusDelta = uniforms.focus - position;
    const float focusDistance = length(focusDelta);
    const float2 focusDirection = focusDelta / max(focusDistance, 0.02);
    const float2 orbitalDirection = float2(-focusDirection.y, focusDirection.x);
    const float focusEnvelope = exp(-focusDistance * 1.4);
    const float2 focusForce = (
        focusDirection * 0.54 +
        orbitalDirection * 0.82
    ) * uniforms.attraction * focusEnvelope;

    const float2 force = flow * uniforms.turbulence + focusForce;
    velocity = velocity * uniforms.damping + force * 0.018;
    const float maximumSpeed = 0.028 + uniforms.turbulence * 0.018;
    const float velocityLength = length(velocity);
    if (velocityLength > maximumSpeed) {
        velocity *= maximumSpeed / velocityLength;
    }
    position += velocity * uniforms.deltaTime * uniforms.speed * 42.0;

    if (position.x > 1.05) position.x = -1.05;
    if (position.x < -1.05) position.x = 1.05;
    if (position.y > 1.05) position.y = -1.05;
    if (position.y < -1.05) position.y = 1.05;

    target[id] = float4(position, velocity);
}

vertex ParticleFlowVertexOut particleFlowVertex(
    device const float4* particles [[buffer(0)]],
    constant ParticleFlowUniforms& uniforms [[buffer(1)]],
    uint id [[vertex_id]]
) {
    const float4 particle = particles[id];
    const float velocity = length(particle.zw);
    const float identity = fract(sin(float(id) * 12.9898) * 43758.5453);

    ParticleFlowVertexOut output;
    output.position = float4(particle.xy, 0.0, 1.0);
    output.pointSize = uniforms.pointSize * (
        0.72 + identity * 0.56 + saturate(velocity * 18.0) * 0.35
    );
    output.color = mix(
        uniforms.colorA.rgb,
        uniforms.colorB.rgb,
        saturate(identity * 0.68 + velocity * 8.0)
    );
    return output;
}

fragment float4 particleFlowFragment(
    ParticleFlowVertexOut input [[stage_in]],
    float2 pointCoordinate [[point_coord]]
) {
    const float distance = length(pointCoordinate - 0.5);
    const float alpha = 1.0 - smoothstep(0.12, 0.5, distance);
    const float core = 1.0 - smoothstep(0.0, 0.18, distance);
    return float4(input.color * (0.48 + core * 0.92), alpha * 0.72);
}
