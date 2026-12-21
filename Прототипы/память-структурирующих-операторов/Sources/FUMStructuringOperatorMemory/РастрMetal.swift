#if canImport(Metal)
import CoreGraphics
import Foundation
import Metal
import МодельГлифа
import os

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

    private struct КлючПлитки: Hashable {
        let ширина, высота: Int
        let битыРёбер: [SIMD4<UInt32>]
    }

    // Буфер публикуется только после завершения команды Metal и затем используется только для чтения.
    private struct ЗавершённаяПлитка: @unchecked Sendable { let буфер: any MTLBuffer }

    // Храним только плитки последнего успешно завершённого кадра этого конвейера.
    private typealias Плитки = OSAllocatedUnfairLock<[КлючПлитки: ЗавершённаяПлитка]>
    private let плиткиПредыдущегоКадра = Плитки(initialState: [:])
    // Вспомогательная маска каретки не вытесняет плитки текста.
    private let плиткиМетки = Плитки(initialState: [:])

    private static let пределШирины = 2048
    private static let пределВысоты = 16_384
    private static let пределПлощади = 8_388_608

    static func допустимРазмерМаски(ширина: Int, высота: Int) -> Bool {
        (1...пределШирины).contains(ширина) && (1...пределВысоты).contains(высота)
            && ширина * высота <= пределПлощади
    }

    static func ограничитьМаску(_ размер: SIMD2<Int>) -> SIMD2<Int> {
        guard !допустимРазмерМаски(ширина: размер.x, высота: размер.y) else { return размер }
        let масштаб = min(Double(пределШирины) / Double(размер.x),
                          Double(пределВысоты) / Double(размер.y),
                          sqrt(Double(пределПлощади) / (Double(размер.x) * Double(размер.y))))
        let ширина = min(пределШирины, max(1, Int(Double(размер.x) * масштаб)))
        let высота = min(пределВысоты, пределПлощади / ширина, max(1, Int(Double(размер.y) * масштаб)))
        return .init(ширина, высота)
    }

    /// Шейдер уже располагает строки маски сверху вниз, как требует источник изображения.
    public static func изображениеМаски(_ маска: [UInt8], ширина: Int, высота: Int) throws -> CGImage {
        guard Self.допустимРазмерМаски(ширина: ширина, высота: высота), маска.count == ширина * высота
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

    public struct Сцена: Sendable {
        fileprivate struct Контур: Sendable {
            let рёбра: Range<Int>
            let минимум, максимум: SIMD2<Float>
        }
        fileprivate var рёбра: [SIMD4<Float>] = []
        fileprivate var контуры: [Контур] = []
        let масштабМаски: SIMD2<Double>
        // Максимум исходных проверок лимита, включая вырожденные команды.
        private var резервРёбер = 0

        mutating func добавитьФрагмент(_ часть: Сцена) throws {
            let база = рёбра.count
            guard масштабМаски == часть.масштабМаски, база + часть.резервРёбер <= 262_144
            else { throw Ошибка.предел }
            резервРёбер = max(резервРёбер, база + часть.резервРёбер)
            рёбра.append(contentsOf: часть.рёбра)
            for контур in часть.контуры {
                let участок = (база + контур.рёбра.lowerBound)..<(база + контур.рёбра.upperBound)
                контуры.append(.init(рёбра: участок, минимум: контур.минимум, максимум: контур.максимум))
            }
        }

        public init() { масштабМаски = .init(repeating: 1) }

        init(масштабМаски: SIMD2<Double>) { self.масштабМаски = масштабМаски }
        /// Строит команды контура непосредственно из глифа выбранной редакции.
        public mutating func добавить(
            _ глиф: Глиф, программаКонтура: ОпределениеОператора, масштаб: Double, x: Double, y: Double
        ) throws {
            var сцена = self
            for контур in глиф.контурнаяМодель.контуры {
                let точки = контур.точки.map { [Int($0.икс), Int($0.игрек), $0.наКривой ? 1 : 0] }
                let команды = try КонтурыSFNT.команды(точки, программа: программаКонтура)
                try сцена.добавить(команды, масштаб: масштаб, x: x, y: y)
            }
            self = сцена
        }

        public mutating func добавить(_ команды: [[Int]], масштаб: Double, x: Double, y: Double,
                                      зеркально: Bool = false) throws {
            guard (3...258).contains(команды.count), команды[0].first == 0, команды[0].count == 3,
                  команды.last == [3], масштаб > 0, масштаб.isFinite,
                  рёбра.count + команды.count * 2 <= 262_144 else { throw Ошибка.предел }
            let масштабX = зеркально ? -масштаб : масштаб
            func точка(_ к: [Int], _ i: Int) throws -> SIMD2<Float> {
                let a = (x + Double(к[i]) * масштабX / 2) * масштабМаски.x
                let b = (y + Double(к[i+1]) * масштаб / 2) * масштабМаски.y
                guard abs(a) <= 16384, abs(b) <= 16384 else { throw Ошибка.предел }
                return SIMD2(Float(a),Float(b))
            }
            let начало = try точка(команды[0], 1)
            var p = начало
            let первыеРёбра = рёбра.count
            var принят = false
            defer {
                if !принят { рёбра.removeSubrange(первыеРёбра..<рёбра.count) }
            }
            var минимум = начало
            var максимум = начало
            for (i, к) in команды.dropFirst().enumerated() {
                let q, c: SIMD2<Float>
                switch к.first {
                case 1 where к.count == 3: q = try точка(к,1); c = p
                case 2 where к.count == 5: c = try точка(к,1); q = try точка(к,3)
                case 3 where i == команды.count - 2: q = начало; c = p
                default: throw Ошибка.команда
                }
                if p != q || c != p {
                    рёбра.append(SIMD4(p.x,p.y,q.x,q.y))
                    рёбра.append(SIMD4(c.x,c.y,к.first == 2 ? 1 : 0,0))
                    минимум = SIMD2(min(минимум.x, q.x, c.x), min(минимум.y, q.y, c.y))
                    максимум = SIMD2(max(максимум.x, q.x, c.x), max(максимум.y, q.y, c.y))
                }
                p = q
            }
            if первыеРёбра < рёбра.count {
                контуры.append(.init(рёбра: первыеРёбра..<рёбра.count, минимум: минимум, максимум: максимум))
            }
            резервРёбер = max(резервРёбер, первыеРёбра + команды.count * 2)
            принят = true
        }
    }

    public struct КонтурыТекста: Codable, Sendable {
        public let ширина, высота: Int
        public let рамка: CGRect
        /// По два вектора на ребро: концы, затем контрольная точка и признак кривой.
        public let контуры: [[SIMD4<Float>]]

        public init(ширина: Int, высота: Int, рамка: CGRect, контуры: [[SIMD4<Float>]]) {
            self.ширина = ширина
            self.высота = высота
            self.рамка = рамка
            self.контуры = контуры
        }
    }

    /// Сохраняет геометрию кадра без удержания буфера Metal.
    public struct ИсточникКонтуров: Sendable {
        fileprivate let сцена: Сцена
        fileprivate let ширина, высота: Int

        public func снимок(_ геометрия: ГеометрияПредъявленияFUMA) -> КонтурыТекста {
            let p = геометрия.прямоугольник
            return .init(ширина: ширина, высота: высота,
                         рамка: CGRect(x: Int(p.x), y: Int(p.y), width: Int(p.z), height: Int(p.w)),
                         контуры: сцена.контуры.map { Array(сцена.рёбра[$0.рёбра]) })
        }
    }

    public struct Кадр {
        let покрытие: any MTLBuffer
        public let ширина, высота: Int
        public var устройство: any MTLDevice { покрытие.device }
        fileprivate(set) var повторноИспользованоПлиток = 0
        var логическийРазмер: SIMD2<Int>?
        public fileprivate(set) var источникКонтуров: ИсточникКонтуров?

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

    struct Заливка {
        let x, y: Range<Int>
    }

    /// Участок заливки совпадает с целью удаления. Чёрные пиксели глифа сохраняются.
    func выделитьУдаление(_ заливки: [Заливка], на кадр: Кадр) {
        let пиксели = кадр.покрытие.contents().bindMemory(to: UInt32.self, capacity: кадр.ширина * кадр.высота)
        for заливка in заливки {
            let x = заливка.x.clamped(to: 0..<кадр.ширина)
            let y = заливка.y.clamped(to: 0..<кадр.высота)
            for строка in y {
                let начало = (кадр.высота - 1 - строка) * кадр.ширина
                for столбец in x {
                    let индекс = начало + столбец
                    пиксели[индекс] += ((255 - пиксели[индекс]) * 86 + 127) / 255
                }
            }
        }
    }

    func наложитьМетку(_ команды: [[Int]], х: Int, зеркально: Bool, спуск: Double = 0,
                      на кадр: Кадр, масштабМаски: SIMD2<Double> = .init(repeating: 1)) throws -> Кадр {
        var сцена = Сцена(масштабМаски: масштабМаски)
        try сцена.добавить(команды, масштаб: 1, x: Double(х), y: -спуск, зеркально: зеркально)
        guard let контур = сцена.контуры.first else { return кадр }
        let лево = max(0, Int(контур.минимум.x.rounded(.down)))
        let право = min(кадр.ширина, Int(контур.максимум.x.rounded(.up)))
        let низ = max(0, Int(контур.минимум.y.rounded(.down)))
        let верх = min(кадр.высота, Int(контур.максимум.y.rounded(.up)))
        guard лево < право, низ < верх else { return кадр }

        var участок = Сцена(масштабМаски: масштабМаски)
        try участок.добавить(команды, масштаб: 1, x: Double(х) - Double(лево) / масштабМаски.x,
                             y: -спуск - Double(низ) / масштабМаски.y, зеркально: зеркально)
        let ширинаМетки = право - лево
        let высотаМетки = верх - низ
        let маска = try self.кадр(участок, ширина: ширинаМетки, высота: высотаМетки, плитки: плиткиМетки)
        guard let буфер = gpu.makeBuffer(bytes: кадр.покрытие.contents(), length: кадр.покрытие.length,
                                         options: .storageModeShared) else { throw Ошибка.устройство }
        let фон = буфер.contents().bindMemory(to: UInt32.self, capacity: кадр.ширина * кадр.высота)
        let метка = маска.покрытие.contents().bindMemory(to: UInt32.self, capacity: ширинаМетки * высотаМетки)
        withExtendedLifetime(маска) {
            for y in 0..<высотаМетки {
                let строка = (кадр.высота - верх + y) * кадр.ширина + лево
                for x in 0..<ширинаМетки {
                    let покрытие = метка[y * ширинаМетки + x]
                    guard покрытие != 0 else { continue }
                    let индекс = строка + x
                    let подложка = фон[индекс]
                    // Метка лежит поверх глифа и серой заливки. На тёмном
                    // штрихе она светлая, на светлом фоне тёмная.
                    let цвет: UInt32 = подложка < 128 ? 255 : 0
                    фон[индекс] = (подложка * (255 - покрытие) + цвет * покрытие + 127) / 255
                }
            }
        }
        return Кадр(покрытие: буфер, ширина: кадр.ширина, высота: кадр.высота,
                    логическийРазмер: кадр.логическийРазмер, источникКонтуров: кадр.источникКонтуров)
    }

    public func кадр(_ сцена: Сцена, ширина: Int, высота: Int) throws -> Кадр {
        try кадр(сцена, ширина: ширина, высота: высота, плитки: плиткиПредыдущегоКадра)
    }

    private func кадр(_ сцена: Сцена, ширина: Int, высота: Int, плитки: Плитки) throws -> Кадр {
        guard Self.допустимРазмерМаски(ширина: ширина, высота: высота) else { throw Ошибка.предел }
        let число = ширина * высота
        let байтовПикселя = MemoryLayout<UInt32>.stride
        guard let выход = gpu.makeBuffer(length: число * байтовПикселя, options: .storageModeShared)
        else { throw Ошибка.устройство }
        выход.contents().bindMemory(to: UInt32.self, capacity: число).initialize(repeating: 0, count: число)
        var кадр = Кадр(покрытие: выход, ширина: ширина, высота: высота,
                        источникКонтуров: .init(сцена: сцена, ширина: ширина, высота: высота))
        guard !сцена.рёбра.isEmpty else { return кадр }

        // Концы рёбер и контрольные точки ограничивают кривые. За их пределами покрытие равно нулю.
        var минимум = SIMD2<Float>(repeating: .infinity)
        var максимум = SIMD2<Float>(repeating: -.infinity)
        for контур in сцена.контуры {
            минимум = SIMD2(min(минимум.x, контур.минимум.x), min(минимум.y, контур.минимум.y))
            максимум = SIMD2(max(максимум.x, контур.максимум.x), max(максимум.y, контур.максимум.y))
        }
        let слева = max(0, Int(минимум.x.rounded(.down)))
        let снизу = max(0, Int(минимум.y.rounded(.down)))
        let справа = min(ширина, Int(максимум.x.rounded(.up)))
        let сверху = min(высота, Int(максимум.y.rounded(.up)))
        guard справа > слева, сверху > снизу else { return кадр }
        guard let команда = очередь.makeCommandBuffer() else { throw Ошибка.устройство }
        typealias РеброПлитки = (ребро: SIMD4<Float>, контроль: SIMD4<Float>, низ: Float, верх: Float)
        let рёбра: [РеброПлитки] = stride(from: 0, to: сцена.рёбра.count, by: 2).map { индекс in
            let ребро = сцена.рёбра[индекс]
            let контроль = сцена.рёбра[индекс + 1]
            return (ребро, контроль, min(ребро.y, ребро.w, контроль.y), max(ребро.y, ребро.w, контроль.y))
        }
        let группа = конвейер.threadExecutionWidth
        var бюджет = 500_000_000
        let предыдущие = плитки.withLock { $0 }
        var текущие: [КлючПлитки: ЗавершённаяПлитка] = [:]
        func записатьПлитку(лево: Int, право: Int, низ: Int, верх: Int,
                            контуры: [Сцена.Контур]) throws {
            // За границей замкнутого контура его вклад в число обходов равен нулю.
            let (слева, справа, снизу, сверху) = (Float(лево), Float(право), Float(низ), Float(верх))
            var рёбраПлитки: [РеброПлитки] = []
            for контур in контуры where контур.минимум.x < справа && контур.максимум.x > слева {
                let диапазон = (контур.рёбра.lowerBound / 2)..<(контур.рёбра.upperBound / 2)
                for ребро in рёбра[диапазон] where ребро.низ < сверху && ребро.верх > снизу {
                    рёбраПлитки.append(ребро)
                }
            }
            guard !рёбраПлитки.isEmpty else { return }
            let ширинаОбласти = право - лево
            let байтовСтроки = ширинаОбласти * байтовПикселя
            let площадь = ширинаОбласти * (верх - низ)
            let стоимость = площадь * рёбраПлитки.count
            guard рёбраПлитки.count <= 4096, стоимость <= бюджет else { throw Ошибка.предел }
            бюджет -= стоимость
            let смещение = SIMD4<Float>(Float(лево), Float(низ), Float(лево), Float(низ))
            let контрольноеСмещение = SIMD4<Float>(Float(лево), Float(низ), 0, 0)
            let данные = рёбраПлитки.flatMap { [$0.ребро - смещение, $0.контроль - контрольноеСмещение] }
            let ключ = КлючПлитки(ширина: ширинаОбласти, высота: верх - низ,
                битыРёбер: данные.map { SIMD4($0.x.bitPattern, $0.y.bitPattern, $0.z.bitPattern, $0.w.bitPattern) })
            let область: any MTLBuffer
            if let готовая = предыдущие[ключ] {
                область = готовая.буфер
                кадр.повторноИспользованоПлиток += 1
            } else {
                let вход = данные.withUnsafeBytes { gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count, options: .storageModeShared) }
                guard let вход, let новаяОбласть = gpu.makeBuffer(length: площадь * байтовПикселя, options: .storageModeShared),
                      let вычисление = команда.makeComputeCommandEncoder() else { throw Ошибка.устройство }
                новаяОбласть.contents().bindMemory(to: UInt32.self, capacity: площадь).initialize(repeating: UInt32.max, count: площадь)
                var размер = SIMD4<UInt32>(UInt32(ширинаОбласти), UInt32(верх - низ), UInt32(рёбраПлитки.count), 0)
                вычисление.setComputePipelineState(конвейер)
                вычисление.setBuffer(вход, offset: 0, index: 0)
                вычисление.setBytes(&размер, length: MemoryLayout<SIMD4<UInt32>>.stride, index: 1)
                вычисление.setBuffer(новаяОбласть, offset: 0, index: 2)
                вычисление.dispatchThreadgroups(MTLSize(width: (площадь + группа - 1) / группа, height: 1, depth: 1),
                    threadsPerThreadgroup: MTLSize(width: группа, height: 1, depth: 1))
                вычисление.endEncoding()
                область = новаяОбласть
            }
            if текущие.count < 128 { текущие[ключ] = .init(буфер: область) }

            guard let копирование = команда.makeBlitCommandEncoder() else { throw Ошибка.устройство }
            for строка in 0..<(верх - низ) {
                let начало = ((высота - верх + строка) * ширина + лево) * байтовПикселя
                копирование.copy(from: область, sourceOffset: строка * байтовСтроки,
                    to: выход, destinationOffset: начало, size: байтовСтроки)
            }
            копирование.endEncoding()
        }
        for низ in stride(from: снизу, to: сверху, by: 16) {
            let верх = min(низ + 16, сверху)
            let контуры = сцена.контуры.filter { $0.минимум.y < Float(верх) && $0.максимум.y > Float(низ) }
            for лево in stride(from: слева, to: справа, by: 128) {
                try записатьПлитку(лево: лево, право: min(лево + 128, справа), низ: низ,
                    верх: верх, контуры: контуры)
            }
        }
        команда.commit()
        команда.waitUntilCompleted()
        guard команда.status == .completed else { throw Ошибка.выполнение }
        плитки.withLock { [готовые = текущие] in $0 = готовые }
        return кадр
    }
}
#endif
