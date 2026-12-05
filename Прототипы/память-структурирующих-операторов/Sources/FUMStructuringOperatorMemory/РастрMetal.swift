#if canImport(Metal)
import CoreGraphics
import Foundation
import Metal

/// Адаптер принимает только доверенную программу шейдера.
public struct РастрMetal {
    public enum Ошибка: Int, CustomNSError {
        case устройство = 1, предел = 2, команда = 3, выполнение = 4
        public static var errorDomain: String { "FUMA.Metal" }
        public var errorCode: Int { rawValue }
    }
    public let исходник: String
    public var устройство: String { gpu.name }
    private let gpu: any MTLDevice
    private let очередь: any MTLCommandQueue
    private let конвейер: any MTLComputePipelineState

    /// Шейдер уже располагает строки маски сверху вниз, как требует источник изображения.
    public static func изображениеМаски(_ маска: [UInt8], ширина: Int, высота: Int) throws -> CGImage {
        guard (1...2048).contains(ширина), (1...2048).contains(высота), маска.count == ширина * высота
        else { throw Ошибка.предел }
        guard let буфер = CGDataProvider(data: Data(маска) as CFData),
              let изображение = CGImage(width: ширина, height: высота, bitsPerComponent: 8,
                  bitsPerPixel: 8, bytesPerRow: ширина, space: CGColorSpaceCreateDeviceGray(),
                  bitmapInfo: [], provider: буфер, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
        else { throw Ошибка.выполнение }
        return изображение
    }

    public static func покрытие(_ пути: [[[Int]]], _ ширина: Int, _ высота: Int, msl: String) throws -> [UInt8] {
        guard (1...64).contains(ширина), (1...64).contains(высота),
              пути.count <= 128 else { throw Ошибка.предел }
        var сцена = Сцена()
        for путь in пути { try сцена.добавить(путь, масштаб: 1, x: 0, y: 0) }
        let растр = try РастрMetal(msl: msl)
        return try растр.маска(сцена, ширина: ширина, высота: высота)
    }

    init(msl: String) throws {
        guard let gpu = MTLCreateSystemDefaultDevice(), let очередь = gpu.makeCommandQueue() else {
            throw Ошибка.устройство
        }

        let библиотека = try gpu.makeLibrary(source: msl, options: nil)
        guard let функция = библиотека.makeFunction(name: "coverage") else { throw Ошибка.команда }
        конвейер = try gpu.makeComputePipelineState(function: функция)
        self.gpu = gpu
        self.очередь = очередь
        исходник = msl
    }

    public struct Сцена {
        fileprivate var рёбра: [SIMD4<Float>] = []
        public init() {}
        public mutating func добавить(_ команды: [[Int]], масштаб: Double, x: Double, y: Double) throws {
            guard (3...258).contains(команды.count), команды[0].first == 0, команды[0].count == 3,
                  команды.last == [3], масштаб > 0, масштаб.isFinite,
                  рёбра.count + команды.count * 2 <= 8192 else { throw Ошибка.предел }
            func точка(_ к: [Int], _ i: Int) throws -> SIMD2<Float> {
                let a = x + Double(к[i]) * масштаб / 2, b = y + Double(к[i+1]) * масштаб / 2
                guard abs(a) <= 16384, abs(b) <= 16384 else { throw Ошибка.предел }
                return SIMD2(Float(a),Float(b))
            }
            let начало = try точка(команды[0], 1)
            var p = начало
            var новые: [SIMD4<Float>] = []
            for (i, к) in команды.dropFirst().enumerated() {
                let q, c: SIMD2<Float>
                switch к.first {
                case 1 where к.count == 3: q = try точка(к,1); c = p
                case 2 where к.count == 5: c = try точка(к,1); q = try точка(к,3)
                case 3 where i == команды.count - 2: q = начало; c = p
                default: throw Ошибка.команда
                }
                if p != q || c != p {
                    новые.append(SIMD4(p.x,p.y,q.x,q.y))
                    новые.append(SIMD4(c.x,c.y,к.first == 2 ? 1 : 0,0))
                }
                p = q
            }
            рёбра += новые
        }
    }

    public struct Кадр {
        let покрытие: any MTLBuffer
        public let ширина, высота: Int
        public var устройство: any MTLDevice { покрытие.device }

        public func прочитатьМаску() throws -> [UInt8] {
            let число = ширина * высота
            let указатель = покрытие.contents().bindMemory(to: UInt32.self, capacity: число)
            return try withExtendedLifetime(покрытие) {
                try UnsafeBufferPointer(start: указатель, count: число).map {
                    guard let уровень = UInt8(exactly: $0) else { throw Ошибка.выполнение }
                    return уровень
                }
            }
        }
    }

    public func маска(_ сцена: Сцена, ширина: Int, высота: Int) throws -> [UInt8] {
        try кадр(сцена, ширина: ширина, высота: высота).прочитатьМаску()
    }

    public func кадр(_ сцена: Сцена, ширина: Int, высота: Int) throws -> Кадр {
        guard (1...2048).contains(ширина), (1...2048).contains(высота),
              ширина * высота * (сцена.рёбра.count / 2) <= 500_000_000 else { throw Ошибка.предел }
        let n = ширина * высота
        let данные = сцена.рёбра.isEmpty ? [SIMD4<Float>.zero] : сцена.рёбра
        let вход = данные.withUnsafeBytes { gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count, options: .storageModeShared) }
        guard let вход, let выход = gpu.makeBuffer(length: n * 4, options: .storageModeShared),
              let команда = очередь.makeCommandBuffer(),
              let вычисление = команда.makeComputeCommandEncoder() else { throw Ошибка.устройство }
        let результат = выход.contents().bindMemory(to: UInt32.self, capacity: n)
        результат.initialize(repeating: UInt32.max, count: n)
        var размер = SIMD4<UInt32>(UInt32(ширина),UInt32(высота),UInt32(сцена.рёбра.count/2),0)
        вычисление.setComputePipelineState(конвейер)
        вычисление.setBuffer(вход, offset: 0, index: 0)
        вычисление.setBytes(&размер, length: 16, index: 1)
        вычисление.setBuffer(выход, offset: 0, index: 2)
        let группа = конвейер.threadExecutionWidth
        вычисление.dispatchThreadgroups(MTLSize(width: (n+группа-1)/группа, height: 1, depth: 1),
            threadsPerThreadgroup: MTLSize(width: группа, height: 1, depth: 1))
        вычисление.endEncoding()
        команда.commit()
        команда.waitUntilCompleted()
        guard команда.status == .completed else { throw Ошибка.выполнение }
        return Кадр(покрытие: выход, ширина: ширина, высота: высота)
    }
}
#endif
