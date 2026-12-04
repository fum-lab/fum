#if canImport(Metal)
import Foundation
import Metal

/// Прямоугольник маски в текстуре предъявления и обратное отображение пикселя.
public struct ГеометрияПредъявленияFUMA: Sendable {
    private let исходник, начало, размер: SIMD2<Int>

    init(исходник: SIMD2<Int>, текстура: SIMD2<Int>) {
        self.исходник = исходник
        if текстура.x * исходник.y <= текстура.y * исходник.x {
            размер = SIMD2(текстура.x, max(1, текстура.x * исходник.y / исходник.x))
        } else {
            размер = SIMD2(max(1, текстура.y * исходник.x / исходник.y), текстура.y)
        }
        начало = SIMD2((текстура.x - размер.x) / 2, (текстура.y - размер.y) / 2)
    }

    var прямоугольник: SIMD4<UInt32> {
        .init(UInt32(начало.x), UInt32(начало.y), UInt32(размер.x), UInt32(размер.y))
    }

    public func пиксельИсходника(x: Int, y: Int) -> (x: Int, y: Int)? {
        guard (начало.x..<(начало.x + размер.x)).contains(x),
              (начало.y..<(начало.y + размер.y)).contains(y) else { return nil }
        return ((x - начало.x) * исходник.x / размер.x, (y - начало.y) * исходник.y / размер.y)
    }
}

/// Записывает кадр с покрытием в текстуру, сохраняя верхнюю строку и пропорции.
public struct ПредъявлениеМаскиMetal {
    private struct Выпуск: Decodable {
        let профиль: String
        let функция: String
        let msl: String
    }

    private let конвейер: any MTLComputePipelineState

    public init(программа: ОпределениеОператора, устройство: any MTLDevice) throws {
        let наблюдение = try AutomationExecutor.выполнить(программа, вход: .текст(#"{"версия":2}"#))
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
                        команда: any MTLCommandBuffer, размер: РазмерПоверхностиFUMA? = nil)
        throws -> ГеометрияПредъявленияFUMA {
        let цель = SIMD2(размер?.ширина ?? текстура.width, размер?.высота ?? текстура.height)
        guard текстура.textureType == .type2D, текстура.pixelFormat == .bgra8Unorm,
              (1...16_384).contains(текстура.width), (1...16_384).contains(текстура.height),
              цель == SIMD2(текстура.width, текстура.height),
              кадр.устройство.registryID == конвейер.device.registryID,
              текстура.device.registryID == конвейер.device.registryID,
              команда.device.registryID == конвейер.device.registryID
        else { throw РастрMetal.Ошибка.команда }
        guard let вычисление = команда.makeComputeCommandEncoder() else { throw РастрMetal.Ошибка.устройство }
        вычисление.setComputePipelineState(конвейер)
        вычисление.setBuffer(кадр.покрытие, offset: 0, index: 0)
        var размер = SIMD2(UInt32(кадр.ширина), UInt32(кадр.высота))
        вычисление.setBytes(&размер, length: MemoryLayout<SIMD2<UInt32>>.stride, index: 1)
        let геометрия = ГеометрияПредъявленияFUMA(исходник: SIMD2(кадр.ширина, кадр.высота),
            текстура: цель)
        var прямоугольник = геометрия.прямоугольник
        вычисление.setBytes(&прямоугольник, length: MemoryLayout<SIMD4<UInt32>>.stride, index: 2)
        вычисление.setTexture(текстура, index: 0)
        let ширина = конвейер.threadExecutionWidth
        let высота = конвейер.maxTotalThreadsPerThreadgroup / ширина
        вычисление.dispatchThreads(MTLSize(width: текстура.width, height: текстура.height, depth: 1),
            threadsPerThreadgroup: MTLSize(width: ширина, height: высота, depth: 1))
        вычисление.endEncoding()
        return геометрия
    }
}
#endif
