import Foundation

public struct РасположениеСтрокиFUMA: Codable, Equatable, Sendable {
    public enum Ошибка: Error { case невернаяВыборка }

    public struct ПолосаСтроки: Codable, Equatable, Sendable {
        public let начало: Int
        public let границыГрафем: [Int]
        public let полоса: Range<Int>
        public var зеркально: Bool? = nil
        public var соСпуском: Bool? = nil

        static func снижение(_ шаг: Int) -> Double { Double(шаг) / 24 }

        func спуск(_ шаг: Int) -> Double {
            guard соСпуском == true else { return 0 }
            return Self.снижение(шаг)
        }

        func сдвигУказателя(_ x: Int) -> Int {
            guard соСпуском == true else { return 0 }
            let индекс = границыГрафем.firstIndex { зеркально == true ? $0 < x : $0 > x } ?? границыГрафем.count
            return Int(спуск(max(0, индекс - 1)).rounded())
        }
    }

    public struct ПроекцияUTF8: Codable, Equatable, Sendable {
        public let профиль: ПрофильГрафемFUMA.Идентичность
        public let границы: [Int]

        public init(профиль: ПрофильГрафемFUMA.Идентичность, границы: [Int]) {
            self.профиль = профиль
            self.границы = границы
        }

        public func выборка(_ диапазон: Range<Int>) throws -> Range<Int> {
            guard границы.indices.contains(диапазон.lowerBound), границы.indices.contains(диапазон.upperBound),
                  границы[диапазон.lowerBound] >= 0,
                  границы[диапазон.lowerBound] <= границы[диапазон.upperBound]
            else { throw Ошибка.невернаяВыборка }
            return границы[диапазон.lowerBound]..<границы[диапазон.upperBound]
        }
    }

    public init(границыГрафем: [Int], полоса: Range<Int>, строки: [ПолосаСтроки]? = nil,
                запрошеннаяПерваяСтрока: Int? = nil, проекцияUTF8: ПроекцияUTF8? = nil) {
        self.строки = строки
        self.проекцияUTF8 = проекцияUTF8
        self.запрошеннаяПерваяСтрока = запрошеннаяПерваяСтрока
        self.границыГрафем = границыГрафем
        self.полоса = полоса
    }

    public let границыГрафем: [Int]
    public let полоса: Range<Int>
    public let строки: [ПолосаСтроки]?
    public let проекцияUTF8: ПроекцияUTF8?
    public let запрошеннаяПерваяСтрока: Int?

    public func выборка(x: Int, y: Int, программа: ОпределениеОператора) throws -> Range<Int>? {
        if let строки {
            guard let строка = строки.first(where: {
                let (точка, сбой) = y.subtractingReportingOverflow($0.сдвигУказателя(x))
                return !сбой && $0.полоса.contains(точка)
            }) else { return nil }
            let y = y - строка.сдвигУказателя(x)
            let локальное = Self(границыГрафем: строка.границыГрафем, полоса: строка.полоса)
            guard let графемы = try локальное.выборкаСтроки(x: x, y: y,
                зеркально: строка.зеркально == true, программа: программа) else { return nil }
            let (начало, переполнениеНачала) = строка.начало.addingReportingOverflow(графемы.lowerBound)
            let (конец, переполнениеКонца) = строка.начало.addingReportingOverflow(графемы.upperBound)
            guard строка.начало >= 0, !переполнениеНачала, !переполнениеКонца
            else { throw Ошибка.невернаяВыборка }
            return начало..<конец
        }
        return try выборкаСтроки(x: x, y: y, зеркально: false, программа: программа)
    }

    private func выборкаСтроки(x: Int, y: Int, зеркально: Bool, программа: ОпределениеОператора) throws -> Range<Int>? {
        if зеркально && (x == Int.min || границыГрафем.contains(Int.min)) { throw Ошибка.невернаяВыборка }
        struct Запрос: Encodable {
            let x, y, верх, низ: Int
            let позиции: [Int]
        }
        struct Выборка: Decodable {
            let начало, конец: Int
        }
        let вход = Запрос(x: зеркально ? -x : x, y: y, верх: полоса.lowerBound, низ: полоса.upperBound,
                          позиции: зеркально ? границыГрафем.map { -$0 } : границыГрафем)
        let ответ = try ВводТекстаFUMA.выполнить(программа, вход)
        guard let выборка = try JSONDecoder().decode(Выборка?.self, from: ответ) else { return nil }
        guard границыГрафем.indices.contains(выборка.начало), границыГрафем.indices.contains(выборка.конец),
              выборка.начало < выборка.конец ||
                (выборка.начало == выборка.конец && выборка.конец == границыГрафем.count - 1)
        else { throw Ошибка.невернаяВыборка }
        return выборка.начало..<выборка.конец
    }
}

/// Прямоугольник маски в текстуре предъявления и обратное отображение пикселя.
public struct ГеометрияПредъявленияFUMA: Codable, Equatable, Sendable {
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

    public func допустима(текстура: SIMD2<Int>) -> Bool {
        for i in 0..<2 {
            guard (1...Int(Int32.max)).contains(исходник[i]),
                  (1...Int(Int32.max)).contains(текстура[i]),
                  (1...текстура[i]).contains(размер[i]),
                  (0...(текстура[i] - размер[i])).contains(начало[i]) else { return false }
        }
        return true
    }

    public static func вписать(исходник: SIMD2<Int>, текстура: SIMD2<Int>) -> Self? {
        guard [исходник.x, исходник.y, текстура.x, текстура.y].allSatisfy({ (1...Int(Int32.max)).contains($0) })
        else { return nil }
        return Self(исходник: исходник, текстура: текстура)
    }

    /// Вписывает уже разложенный лист без увеличения его исходного масштаба.
    public static func вписатьЛист(
        исходник: SIMD2<Int>, текстура: SIMD2<Int>, программа: ОпределениеОператора
    ) throws -> Self {
        struct Прямоугольник: Decodable {
            let x, y, ширина, высота: Int
        }
        let вход = ["ширинаЛиста": исходник.x, "высотаЛиста": исходник.y,
                    "ширинаОкна": текстура.x, "высотаОкна": текстура.y]
        let данные = try каноническиеДанные(вход)
        let ответ = try AutomationExecutor.выполнить(программа, вход: .текст(String(decoding: данные, as: UTF8.self)))
        guard case .текст(let json) = ответ.результат else {
            throw ОшибкаИсполнения("вписать-лист", "Ожидается прямоугольник JSON")
        }
        let рамка = try JSONDecoder().decode(Прямоугольник.self, from: Data(json.utf8))
        let геометрия = Self(исходник: исходник, начало: .init(рамка.x, рамка.y),
                             размер: .init(рамка.ширина, рамка.высота))
        guard геометрия.допустима(текстура: текстура),
              рамка.ширина <= исходник.x, рамка.высота <= исходник.y else {
            throw ОшибкаИсполнения("вписать-лист", "Прямоугольник выходит за допустимые границы")
        }
        return геометрия
    }

    private init(исходник: SIMD2<Int>, начало: SIMD2<Int>, размер: SIMD2<Int>) {
        self.исходник = исходник
        self.начало = начало
        self.размер = размер
    }

    /// Переносит прямоугольник листа из логического окна в физическую текстуру.
    func перенести(окно: SIMD2<Int>, текстура: SIMD2<Int>) throws -> Self {
        guard допустима(текстура: окно),
              let поверхность = Self.вписать(исходник: окно, текстура: текстура) else {
            throw ОшибкаИсполнения("вписать-лист", "Недопустимый размер поверхности")
        }
        func перенестиГраницу(_ точка: SIMD2<Int>) -> SIMD2<Int> {
            .init(поверхность.начало.x + точка.x * поверхность.размер.x / окно.x,
                  поверхность.начало.y + точка.y * поверхность.размер.y / окно.y)
        }
        let от = перенестиГраницу(начало)
        let до = перенестиГраницу(.init(начало.x + размер.x, начало.y + размер.y))
        let геометрия = Self(исходник: исходник, начало: от,
                             размер: .init(max(1, до.x - от.x), max(1, до.y - от.y)))
        guard геометрия.допустима(текстура: текстура) else {
            throw ОшибкаИсполнения("вписать-лист", "Лист выходит за границы текстуры")
        }
        return геометрия
    }

    public var размерИсходника: SIMD2<Int> { исходник }

    var прямоугольник: SIMD4<UInt32> {
        .init(UInt32(начало.x), UInt32(начало.y), UInt32(размер.x), UInt32(размер.y))
    }

    public func пиксельИсходника(x: Int, y: Int) -> (x: Int, y: Int)? {
        guard допустима(текстура: .init(repeating: Int(Int32.max))),
              (начало.x..<(начало.x + размер.x)).contains(x),
              (начало.y..<(начало.y + размер.y)).contains(y) else { return nil }
        return ((x - начало.x) * исходник.x / размер.x, (y - начало.y) * исходник.y / размер.y)
    }
}

public struct ТочкаУказателяFUMA: Codable, Equatable, Sendable {
    public let x, y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

/// Координаты трёх углов поверхности в той же системе, что и исходное событие.
public struct ПоверхностьУказателяFUMA: Codable, Equatable, Sendable {
    public let начало, справа, снизу: ТочкаУказателяFUMA
    public let ширина, высота: Int

    public init(начало: ТочкаУказателяFUMA, справа: ТочкаУказателяFUMA, снизу: ТочкаУказателяFUMA,
                ширина: Int, высота: Int) {
        self.начало = начало
        self.справа = справа
        self.снизу = снизу
        self.ширина = ширина
        self.высота = высота
    }

    /// Приводит указание к целочисленному пикселю с началом в левом верхнем углу.
    public func пиксель(в точке: ТочкаУказателяFUMA) -> SIMD2<Int>? {
        guard (1...16_384).contains(ширина), (1...16_384).contains(высота) else { return nil }
        let dx = SIMD2(справа.x - начало.x, справа.y - начало.y)
        let dy = SIMD2(снизу.x - начало.x, снизу.y - начало.y)
        let d = SIMD2(точке.x - начало.x, точке.y - начало.y)
        let определитель = dx.x * dy.y - dx.y * dy.x
        guard определитель.isFinite, определитель != 0 else { return nil }
        let x = (d.x * dy.y - d.y * dy.x) / определитель
        let y = (dx.x * d.y - dx.y * d.x) / определитель
        guard (0..<1).contains(x), (0..<1).contains(y) else { return nil }
        let пиксель = SIMD2(Int(x * Double(ширина)), Int(y * Double(высота)))
        guard пиксель.x < ширина, пиксель.y < высота else { return nil }
        return пиксель
    }
}

/// Снимок оконного события AppKit до перевода координат и выбора цели.
public struct СобытиеУказателяAppKitFUMA: Codable, Equatable, Sendable {
    public enum ПредставлениеCoreGraphics: Codable, Equatable, Sendable {
        case данные(Data)
        case недоступно
        case превышенПредел
    }

    public let точкаВОкне: ТочкаУказателяFUMA
    public let тип: UInt64
    public let подтип, номер, окно, кнопка, щелчки: Int
    public let модификаторы: UInt64
    public let времяОтЗапуска, давление: Double
    public let coreGraphics: ПредставлениеCoreGraphics

    public init(точкаВОкне: ТочкаУказателяFUMA, тип: UInt64, подтип: Int, номер: Int, окно: Int, кнопка: Int,
                щелчки: Int, модификаторы: UInt64, времяОтЗапуска: Double, давление: Double,
                coreGraphics: ПредставлениеCoreGraphics) {
        self.точкаВОкне = точкаВОкне
        self.тип = тип
        self.подтип = подтип
        self.номер = номер
        self.окно = окно
        self.кнопка = кнопка
        self.щелчки = щелчки
        self.модификаторы = модификаторы
        self.времяОтЗапуска = времяОтЗапуска
        self.давление = давление
        self.coreGraphics = coreGraphics
    }
}
