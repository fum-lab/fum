#if canImport(Metal)
import Foundation
import Metal



/// Записывает кадр с покрытием в текстуру, сохраняя верхнюю строку и пропорции.
public struct ПредъявлениеМаскиMetal {
    private struct Выпуск: Decodable {
        let профиль: String
        let функция: String
        let msl: String
    }

    private let конвейер: any MTLComputePipelineState
    private let композицияСцены: Bool

    public struct СнимокТекстуры: Equatable, Sendable {
        public enum Источник: String, Sendable {
            case текстураMetal
        }

        public var источник: Источник { .текстураMetal }
        public let ширина, высота: Int
        public let bgra: Data
    }

    public struct КопияТекстуры {
        fileprivate let буфер: any MTLBuffer
        fileprivate let команда: any MTLCommandBuffer
        fileprivate let ширина, высота, шаг: Int

        public func прочитать() throws -> СнимокТекстуры {
            guard команда.status == .completed else { throw РастрMetal.Ошибка.команда }
            let строка = ширина * 4
            var данные = Data(count: строка * высота)
            данные.withUnsafeMutableBytes { приёмник in
                guard let начало = приёмник.baseAddress else { return }
                for y in 0..<высота {
                    начало.advanced(by: y * строка).copyMemory(
                        from: буфер.contents().advanced(by: y * шаг), byteCount: строка)
                }
            }
            return СнимокТекстуры(ширина: ширина, высота: высота, bgra: данные)
        }
    }

    /// Копирование следует за отрисовкой в том же командном буфере, до его commit.
    public static func снятьТекстуру(_ текстура: any MTLTexture, команда: any MTLCommandBuffer) throws -> КопияТекстуры {
        let ширина = текстура.width, высота = текстура.height
        guard команда.status == .notEnqueued, текстура.textureType == .type2D,
              текстура.pixelFormat == .bgra8Unorm, !текстура.isFramebufferOnly,
              текстура.device.registryID == команда.device.registryID,
              (1...16_384).contains(ширина), (1...16_384).contains(высота)
        else { throw РастрMetal.Ошибка.команда }
        let шаг = ((ширина * 4 + 255) / 256) * 256
        let объём = шаг * высота
        guard объём <= 64 * 1024 * 1024,
              let буфер = команда.device.makeBuffer(length: объём, options: .storageModeShared),
              let копирование = команда.makeBlitCommandEncoder()
        else { throw РастрMetal.Ошибка.устройство }
        копирование.copy(from: текстура, sourceSlice: 0, sourceLevel: 0,
            sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0), sourceSize: MTLSize(width: ширина, height: высота, depth: 1),
            to: буфер, destinationOffset: 0, destinationBytesPerRow: шаг, destinationBytesPerImage: объём)
        копирование.endEncoding()
        return КопияТекстуры(буфер: буфер, команда: команда, ширина: ширина, высота: высота, шаг: шаг)
    }

    public init(программа: ОпределениеОператора, устройство: any MTLDevice, тёмныеГлифы: Bool = false,
                композицияСцены: Bool = false) throws {
        struct Вход: Encodable {
            let версия: Int
            let тёмныеГлифы: Bool
            let композицияСцены: Bool
        }
        let вход = try каноническиеДанные(Вход(версия: 2, тёмныеГлифы: тёмныеГлифы, композицияСцены: композицияСцены))
        self.композицияСцены = композицияСцены
        let наблюдение = try AutomationExecutor.выполнить(программа, вход: .текст(String(decoding: вход, as: UTF8.self)))
        guard case .текст(let json) = наблюдение.результат else { throw РастрMetal.Ошибка.команда }
        let выпуск = try JSONDecoder().decode(Выпуск.self, from: Data(json.utf8))
        guard выпуск.профиль == "fum.предъявление-маски-metal.2" else { throw РастрMetal.Ошибка.команда }
        let библиотека = try устройство.makeLibrary(source: выпуск.msl, options: nil)
        guard let функция = библиотека.makeFunction(name: выпуск.функция) else { throw РастрMetal.Ошибка.команда }
        конвейер = try устройство.makeComputePipelineState(function: функция)
    }

    /// Вызывающий предъявляет drawable и подтверждает командный буфер после успешной записи.
    @discardableResult
    public func записать(_ кадр: РастрMetal.Кадр, в текстура: any MTLTexture,
                        команда: any MTLCommandBuffer, размер: РазмерПоверхностиFUMA? = nil,
                        слойСцены: (any MTLTexture)? = nil,
                        разделение: РазделениеПоверхностиFUMA = .нет,
                        геометрияЛиста: ГеометрияПредъявленияFUMA? = nil)
        throws -> ГеометрияПредъявленияFUMA {
        let цель = SIMD2(размер?.ширина ?? текстура.width, размер?.высота ?? текстура.height)
        guard текстура.textureType == .type2D, текстура.pixelFormat == .bgra8Unorm,
              (1...16_384).contains(текстура.width), (1...16_384).contains(текстура.height),
              цель == SIMD2(текстура.width, текстура.height),
              кадр.устройство.registryID == конвейер.device.registryID,
              текстура.device.registryID == конвейер.device.registryID,
              команда.device.registryID == конвейер.device.registryID
        else { throw РастрMetal.Ошибка.команда }
        guard композицияСцены == (слойСцены != nil) else { throw РастрMetal.Ошибка.команда }
        if let слойСцены {
            guard слойСцены !== текстура, слойСцены.textureType == .type2D,
                  слойСцены.pixelFormat == .bgra8Unorm, !слойСцены.isFramebufferOnly,
                  слойСцены.device.registryID == конвейер.device.registryID
            else { throw РастрMetal.Ошибка.команда }
        }
        let исходник = кадр.логическийРазмер ?? SIMD2(кадр.ширина, кадр.высота)
        let часть = разделение.размерТекста(цель)
        let геометрия = геометрияЛиста ?? ГеометрияПредъявленияFUMA(исходник: исходник, текстура: часть)
        guard геометрия.размерИсходника == исходник, геометрия.допустима(текстура: часть)
        else { throw РастрMetal.Ошибка.команда }
        guard let вычисление = команда.makeComputeCommandEncoder() else { throw РастрMetal.Ошибка.устройство }
        вычисление.setComputePipelineState(конвейер)
        вычисление.setBuffer(кадр.покрытие, offset: 0, index: 0)
        var размер = SIMD2(UInt32(кадр.ширина), UInt32(кадр.высота))
        вычисление.setBytes(&размер, length: MemoryLayout<SIMD2<UInt32>>.stride, index: 1)
        var прямоугольник = геометрия.прямоугольник
        вычисление.setBytes(&прямоугольник, length: MemoryLayout<SIMD4<UInt32>>.stride, index: 2)
        var холст = SIMD2<UInt32>(clamping: разделение.началоХолста(цель))
        вычисление.setBytes(&холст, length: MemoryLayout<SIMD2<UInt32>>.stride, index: 3)
        вычисление.setTexture(текстура, index: 0)
        if let слойСцены { вычисление.setTexture(слойСцены, index: 1) }
        let ширина = конвейер.threadExecutionWidth
        let высота = конвейер.maxTotalThreadsPerThreadgroup / ширина
        вычисление.dispatchThreads(MTLSize(width: текстура.width, height: текстура.height, depth: 1),
            threadsPerThreadgroup: MTLSize(width: ширина, height: высота, depth: 1))
        вычисление.endEncoding()
        return геометрия
    }
}
#endif
