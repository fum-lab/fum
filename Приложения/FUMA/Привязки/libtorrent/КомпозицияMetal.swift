import Metal

enum КомпозицияMetal {
    static func создать(_ gpu: MTLDevice) async throws -> MTLComputePipelineState {
        let библиотека = try await gpu.makeLibrary(source: """
        #include <metal_stdlib>
        using namespace metal;
        kernel void compose(device const uchar4 *video [[buffer(0)]], device const uchar *ink [[buffer(1)]],
                            texture2d<float, access::write> canvas [[texture(0)]], uint2 p [[thread_position_in_grid]]) {
            float3 color;
            if (p.y < 900) {
                uint i = (60 + p.y * 2 / 5) * 640 + p.x * 2 / 5;
                color = float3(video[i].zyx) / 255.0;
            } else {
                float a = float(ink[(p.y - 900) * 1600 + p.x]) / 255.0;
                color = mix(float3(0.98), float3(0.094, 0.149, 0.208), a);
            }
            canvas.write(float4(color, 1.0), p);
        }
        """, options: nil)
        guard let функция = библиотека.makeFunction(name: "compose") else { throw CocoaError(.featureUnsupported) }
        return try await gpu.makeComputePipelineState(function: функция)
    }

    static func наложить(_ код: MTLComputeCommandEncoder, _ конвейер: MTLComputePipelineState,
                          _ данные: MTLBuffer, _ маска: MTLBuffer, _ холст: MTLTexture) {
        код.setComputePipelineState(конвейер)
        код.setBuffer(данные, offset: 0, index: 0)
        код.setBuffer(маска, offset: 0, index: 1)
        код.setTexture(холст, index: 0)
        код.dispatchThreads(.init(width: 1600, height: 1140, depth: 1),
                            threadsPerThreadgroup: .init(width: 16, height: 16, depth: 1))
        код.endEncoding()
    }
}
