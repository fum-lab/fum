import Foundation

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
