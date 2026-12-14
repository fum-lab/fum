import AVFoundation
import Metal

// Проверочный профиль ролика CC0. Вход BGRA 1280×720, выход 640×480 с полями.
@main
enum ИмпортКадров {
    enum Отказ: Error { case параметры, дорожка, геометрия, металл, длительность }

    static func ожидать(_ команда: any MTLCommandBuffer) { команда.waitUntilCompleted() }

    static func main() async throws {
        let пути = CommandLine.arguments
        guard пути.count == 3 else { throw Отказ.параметры }
        let ресурс = AVURLAsset(url: URL(fileURLWithPath: пути[1]))
        guard let видео = try await ресурс.loadTracks(withMediaType: .video).first else { throw Отказ.дорожка }
        let чтение = try AVAssetReader(asset: ресурс)
        let поток = AVAssetReaderTrackOutput(track: видео, outputSettings: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ])
        guard чтение.canAdd(поток) else { throw Отказ.дорожка }
        let источник = чтение.outputProvider(for: поток)
        try чтение.start()
        guard let gpu = MTLCreateSystemDefaultDevice(), let очередь = gpu.makeCommandQueue(),
              let вход = gpu.makeBuffer(length: 1280 * 720 * 4, options: .storageModeShared),
              let выход = gpu.makeBuffer(length: 640 * 480 * 4, options: .storageModeShared)
        else { throw Отказ.металл }
        let библиотека = try await gpu.makeLibrary(source: """
        #include <metal_stdlib>
        using namespace metal;
        kernel void frame(device const uchar4 *src [[buffer(0)]], device uchar4 *dst [[buffer(1)]],
                          uint2 p [[thread_position_in_grid]]) {
            uint i = p.y * 640 + p.x;
            if (p.y < 60 || p.y >= 420) { dst[i] = uchar4(0,0,0,255); return; }
            uint j = (p.y - 60) * 2560 + p.x * 2;
            uint4 sum = uint4(src[j]) + uint4(src[j+1]) + uint4(src[j+1280]) + uint4(src[j+1281]);
            dst[i] = uchar4((sum + 2u) / 4u);
        }
        """, options: nil)
        guard let функция = библиотека.makeFunction(name: "frame") else { throw Отказ.металл }
        let конвейер = try await gpu.makeComputePipelineState(function: функция)
        var кадры = Data()
        var номер = 0
        var время = 0.0
        while let образец = try await источник.next() {
            guard номер < 12, abs(образец.presentationTimeStamp.seconds - Double(номер) / 12) < 0.001
            else { throw Отказ.длительность }
            try образец.withUnsafeSampleBuffer { буфер in
                guard let кадр = буфер.imageBuffer, CVPixelBufferGetWidth(кадр) == 1280,
                      CVPixelBufferGetHeight(кадр) == 720,
                      CVPixelBufferGetPixelFormatType(кадр) == kCVPixelFormatType_32BGRA,
                      CVPixelBufferLockBaseAddress(кадр, .readOnly) == kCVReturnSuccess else { throw Отказ.геометрия }
                defer { CVPixelBufferUnlockBaseAddress(кадр, .readOnly) }
                guard let начало = CVPixelBufferGetBaseAddress(кадр) else { throw Отказ.геометрия }
                for y in 0..<720 {
                    вход.contents().advanced(by: y * 5120).copyMemory(
                        from: начало.advanced(by: y * CVPixelBufferGetBytesPerRow(кадр)), byteCount: 5120)
                }
            }
            guard let команда = очередь.makeCommandBuffer(), let код = команда.makeComputeCommandEncoder()
            else { throw Отказ.металл }
            код.setComputePipelineState(конвейер)
            код.setBuffer(вход, offset: 0, index: 0)
            код.setBuffer(выход, offset: 0, index: 1)
            код.dispatchThreads(.init(width: 640, height: 480, depth: 1),
                                threadsPerThreadgroup: .init(width: 16, height: 16, depth: 1))
            код.endEncoding()
            команда.commit()
            ожидать(команда)
            guard команда.status == .completed, команда.gpuStartTime > 0,
                  команда.gpuEndTime > команда.gpuStartTime else { throw Отказ.металл }
            время += команда.gpuEndTime - команда.gpuStartTime
            кадры.append(выход.contents().assumingMemoryBound(to: UInt8.self), count: выход.length)
            номер += 1
        }
        guard чтение.status == .completed, номер == 12 else { throw Отказ.длительность }
        try кадры.write(to: URL(fileURLWithPath: пути[2]), options: .withoutOverwriting)
        print("Metal", gpu.name, номер, кадры.count, время)
    }
}
