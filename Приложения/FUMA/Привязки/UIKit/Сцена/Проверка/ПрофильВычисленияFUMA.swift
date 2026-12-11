import Foundation
import FUMStructuringOperatorMemory
import Metal

enum ПрофильВычисленияFUMA {
    enum Отказ: Error { case результат, металл, команда }

    static func выполнить(определение: Data, вход: [UInt8]) throws -> НаблюдениеОператора {
        try AutomationExecutor.выполнить(ОпределениеОператора.разобрать(определение), вход: .байты(вход))
    }

    static func проверить(до: Int, после: Int) throws -> [String: [Int]] {
        let определение = try РесурсыОпределений.прочитать("UTF-8-в-UTF-32LE")
        let вход = Array("Aё🙂".utf8)
        let наблюдение = try выполнить(определение: определение, вход: вход)
        guard case .байты(let выход) = наблюдение.результат,
              выход == [65, 0, 0, 0, 81, 4, 0, 0, 66, 246, 1, 0]
        else { throw Отказ.результат }
        guard let устройство = MTLCreateSystemDefaultDevice(), let очередь = устройство.makeCommandQueue()
        else { throw Отказ.металл }
        let первый = try пиксель(цвет: ЦветКнопкиСцены(редакция: до), очередь: очередь)
        let второй = try пиксель(цвет: ЦветКнопкиСцены(редакция: после), очередь: очередь)
        guard первый == [96, 48, 16, 255], второй == [64, 144, 16, 255]
        else { throw Отказ.результат }
        return ["входUTF8": вход.map(Int.init), "выходUTF32LE": выход.map(Int.init),
                "metalДоBGRA": первый.map(Int.init), "metalПослеBGRA": второй.map(Int.init)]
    }

    private static func пиксель(цвет: ЦветКнопкиСцены, очередь: any MTLCommandQueue) throws -> [UInt8] {
        let устройство = очередь.device
        let описание = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm,
            width: 1, height: 1, mipmapped: false)
        описание.usage = .renderTarget
        описание.storageMode = .private
        guard let текстура = устройство.makeTexture(descriptor: описание),
              let буфер = устройство.makeBuffer(length: 256, options: .storageModeShared),
              let команда = очередь.makeCommandBuffer()
        else { throw Отказ.металл }
        let проход = MTLRenderPassDescriptor()
        let цветовой = проход.colorAttachments[0]!
        цветовой.texture = текстура
        цветовой.loadAction = .clear
        цветовой.storeAction = .store
        цветовой.clearColor = MTLClearColor(red: Double(цвет.красный) / 255,
            green: Double(цвет.зелёный) / 255, blue: Double(цвет.синий) / 255, alpha: 1)
        guard let запись = команда.makeRenderCommandEncoder(descriptor: проход)
        else { throw Отказ.команда }
        запись.endEncoding()
        guard let чтение = команда.makeBlitCommandEncoder() else { throw Отказ.команда }
        чтение.copy(from: текстура, sourceSlice: 0, sourceLevel: 0, sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
            sourceSize: MTLSize(width: 1, height: 1, depth: 1), to: буфер, destinationOffset: 0,
            destinationBytesPerRow: 256, destinationBytesPerImage: 256)
        чтение.endEncoding()
        команда.commit()
        команда.waitUntilCompleted()
        guard команда.status == .completed else { throw Отказ.команда }
        return Array(UnsafeRawBufferPointer(start: буфер.contents(), count: 4))
    }
}
