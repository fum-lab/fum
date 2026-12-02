// @generated FUMA | fuma/packages/растр-metal/определение.json
#include <metal_stdlib>
using namespace metal;
constant int N = 4;
struct Edge { float4 ab; float4 control; };
kernel void coverage(device const Edge *edges [[buffer(0)]],
                     constant uint4 &size [[buffer(1)]],
                     device uint *out [[buffer(2)]],
                     uint id [[thread_position_in_grid]]) {
    if (id >= size.x * size.y) return;
    float2 origin(id % size.x, size.y - 1 - id / size.x);
    int winding[N*N] = {};
    for (uint k = 0; k < size.z; ++k) {
        Edge e = edges[k];
        float2 a = e.ab.xy, b = e.ab.zw, c = e.control.xy;
        float2 lo = min(min(a,b),c), hi = max(max(a,b),c);
        if (hi.x <= origin.x || hi.y <= origin.y || lo.y >= origin.y+1) continue;
        // Entirely to the right: internal upward/downward crossings cancel.
        int count = (e.control.z == 0 || lo.x >= origin.x+1) ? 1 : 32;
        float2 p = a;
        for (int step = 1; step <= count; ++step) {
            float t = float(step)/count;
            float2 q = step == count ? b : mix(mix(a,c,t),mix(c,b,t),t);
            for (int j = 0; j < N; ++j) {
                float y = origin.y + (j+0.5f)/N;
                if ((p.y > y) == (q.y > y)) continue;
                float x = p.x + (q.x-p.x)*((y-p.y)/(q.y-p.y));
                for (int i = 0; i < N; ++i) {
                    if (x > origin.x + (i+0.5f)/N)
                        winding[j*N+i] += q.y > p.y ? 1 : -1;
                }
            }
            p = q;
        }
    }
    uint covered = 0;
    for (int i = 0; i < N*N; ++i) covered += winding[i] != 0;
    out[id] = (covered * 255 + N*N/2) / (N*N);
}
