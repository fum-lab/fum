import Metal
import os

// VirtIO не ждёт свободного drawable. Подтверждение отменяет ещё не отправленный кадр.
final class ОчередьЧерновика: Sendable {
    private let поколение = OSAllocatedUnfairLock(initialState: UInt64(0))

    func подтвердить() {
        поколение.withLock { $0 &+= 1 }
    }

    func передать(_ кадр: @escaping @MainActor @Sendable (() -> Bool) -> Void) {
        let номер = поколение.withLock { $0 &+= 1; return $0 }
        DispatchQueue.main.async { [поколение] in
            let актуален = { поколение.withLock { $0 == номер } }
            if актуален() { кадр(актуален) }
        }
    }
}

enum КомпозицияMetal {
    static func создать(_ gpu: MTLDevice) async throws -> MTLComputePipelineState {
        let библиотека = try await gpu.makeLibrary(source: """
        #include <metal_stdlib>
        using namespace metal;
        kernel void compose(device const uchar4 *video [[buffer(0)]], device const uchar *ink [[buffer(1)]],
                            device const uchar *saved [[buffer(3)]], constant uint &preview [[buffer(4)]],
                            constant uint &reply [[buffer(2)]], texture2d<float, access::write> canvas [[texture(0)]], uint2 p [[thread_position_in_grid]]) {
            float3 color;
            float2 size = float2(canvas.get_width(), canvas.get_height());
            float2 q = (float2(p) + 0.5f) * (float2(1600, 1140) / size);
            if (q.y < 900 && reply != 0) {
                device const uchar *mask = reinterpret_cast<device const uchar *>(video);
                float a = q.y >= 70 && q.y < 830 ? float(mask[(uint(q.y)-70)*1600 + min(uint(q.x),1599u)]) / 255.0 : 0.0;
                color = mix(float3(0.98), float3(0.094, 0.149, 0.208), a);
            } else if (q.y < 900) {
                uint2 v = uint2(q) * 2 / 5;
                uint i = (60 + v.y) * 640 + v.x;
                color = float3(video[i].zyx) / 255.0;
            } else {
                float2 t = clamp(q - float2(0.5f, 900.5f), float2(0), float2(1599, 239));
                uint2 lo = uint2(t), hi = min(lo + 1u, uint2(1599, 239));
                float2 f = fract(t);
                uint r = lo.y * 1600, s = hi.y * 1600;
                float a = mix(mix(float(ink[r + lo.x]), float(ink[r + hi.x]), f.x),
                              mix(float(ink[s + lo.x]), float(ink[s + hi.x]), f.x), f.y) / 255.0;
                float pending = 0;
                if (preview) {
                    uint4 pos = uint4(r + lo.x, r + hi.x, s + lo.x, s + hi.x);
                    float4 delta;
                    for (uint j = 0; j < 4; ++j)
                        delta[j] = max(0.0f, float(ink[pos[j]]) - float(saved[pos[j]]));
                    pending = mix(mix(delta.x, delta.y, f.x), mix(delta.z, delta.w, f.x), f.y) / 255.0f;
                }
                color = float3(0.98) * (1.0f - a) + float3(0.094, 0.149, 0.208) * (a - pending)
                      + float3(0.53) * pending;
            }
            canvas.write(float4(color, 1.0), p);
        }
        """, options: nil)
        guard let функция = библиотека.makeFunction(name: "compose") else { throw CocoaError(.featureUnsupported) }
        return try await gpu.makeComputePipelineState(function: функция)
    }

    static func наложить(_ код: MTLComputeCommandEncoder, _ конвейер: MTLComputePipelineState,
                          _ данные: MTLBuffer, _ маска: MTLBuffer, _ холст: MTLTexture, ответ: Bool = false,
                          сохранено: MTLBuffer? = nil) {
        код.setComputePipelineState(конвейер)
        код.setBuffer(данные, offset: 0, index: 0)
        код.setBuffer(маска, offset: 0, index: 1)
        var режим: UInt32 = ответ ? 1 : 0
        код.setBytes(&режим, length: 4, index: 2)
        код.setBuffer(сохранено ?? маска, offset: 0, index: 3)
        var проба: UInt32 = сохранено == nil ? 0 : 1
        код.setBytes(&проба, length: 4, index: 4)
        код.setTexture(холст, index: 0)
        код.dispatchThreads(.init(width: холст.width, height: холст.height, depth: 1),
                            threadsPerThreadgroup: .init(width: 16, height: 16, depth: 1))
        код.endEncoding()
    }
}
