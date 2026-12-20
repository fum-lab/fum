import Foundation
import Metal

@main struct ПроверкаКадраQEMU {
    static func main() async throws {
        let кадр = Data("P6\n2 1\n255\n".utf8) + Data([10, 0, 0, 0, 255, 255])
        precondition(КадрQEMU(кадр)?.размер == SIMD2<UInt32>(2, 1))
        precondition(КадрQEMU(кадр)?.цвет.first == 10)
        for плохой in [кадр.dropLast(), кадр + Data([0]), Data("P6\n0 1\n255\n".utf8),
                       Data("P6\n4294967295 4294967295\n255\n".utf8)] {
            precondition(КадрQEMU(плохой) == nil)
        }
        let gpu = MTLCreateSystemDefaultDevice()!
        let pipeline = try await КомпозицияMetal.создать(gpu)
        precondition(ЭкранQEMU("local.ppm") == nil)
        let файл = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: файл) }
        var источник = ЭкранQEMU(файл.path)!
        precondition(источник.прочитать(gpu) == nil)
        try кадр.write(to: файл, options: .atomic)
        let первый = источник.прочитать(gpu)!
        precondition(первый.1 == .init(2, 1))
        try кадр.dropLast().write(to: файл, options: .atomic)
        precondition(источник.прочитать(gpu)?.0 === первый.0)
        try (Data("P6\n1 2\n255\n".utf8) + кадр.suffix(6)).write(to: файл, options: .atomic)
        precondition(источник.прочитать(gpu)?.1 == .init(1, 2))
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 16, height: 12, mipmapped: false)
        descriptor.usage = .shaderWrite
        descriptor.storageMode = .shared
        let texture = gpu.makeTexture(descriptor: descriptor)!
        let command = gpu.makeCommandQueue()!.makeCommandBuffer()!
        let rgb: [UInt8] = [255, 0, 0, 0, 255, 0]
        let video = gpu.makeBuffer(bytes: rgb, length: rgb.count)!
        let ink = gpu.makeBuffer(length: 1600 * 240)!
        КомпозицияMetal.наложить(command.makeComputeCommandEncoder()!, pipeline, video, ink, texture, размер: .init(2, 1))
        command.commit()
        await command.completed()
        precondition(command.status == .completed)
        var pixels = [UInt8](repeating: 0, count: 16 * 12 * 4)
        texture.getBytes(&pixels, bytesPerRow: 64, from: MTLRegionMake2D(0, 0, 16, 12), mipmapLevel: 0)
        precondition(pixels[4 * 64] == 255 && pixels[4 * 64 + 61] == 255 && pixels[11 * 64] > 240)
        // Без внешнего источника сохраняется прежний формат BGRA с обрезкой.
        let старый = gpu.makeBuffer(length: 640 * 480 * 4)!
        let байты = старый.contents().assumingMemoryBound(to: UInt8.self)
        for i in 0..<(640 * 480) { байты[i * 4] = 255 }
        let повтор = gpu.makeCommandQueue()!.makeCommandBuffer()!
        КомпозицияMetal.наложить(повтор.makeComputeCommandEncoder()!, pipeline, старый, ink, texture)
        повтор.commit()
        await повтор.completed()
        precondition(повтор.status == .completed)
        texture.getBytes(&pixels, bytesPerRow: 64, from: MTLRegionMake2D(0, 0, 16, 12), mipmapLevel: 0)
        precondition(pixels[2] == 255 && pixels[0] == 0 && pixels[11 * 64] > 240)
        for путь in CommandLine.arguments.dropFirst() {
            var экран = ЭкранQEMU(путь)!
            precondition(экран.прочитать(gpu) != nil)
            let данные = try Data(contentsOf: URL(fileURLWithPath: путь))
            print(КадрQEMU(данные)!.размер)
        }
    }
}
