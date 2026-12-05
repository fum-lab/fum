import Foundation

/// Вход разбиения в единицах шрифта. Отсутствие продвижения обозначает перевод строки.
public struct ЗапросРазбиенияСтрокFUMA: Codable, Equatable, Sendable {
    public let ширина: Int
    public let продвижения: [Int?]
    public var пробелы: [Bool]? = nil

    public func выполнить(_ программа: ОпределениеОператора) throws -> [Range<Int>] {
        let ответ = try ВводТекстаFUMA.выполнить(программа, self)
        return try JSONDecoder().decode([[Int]].self, from: ответ).map { границы in
            guard границы.count == 2, границы[0] >= 0, границы[0] <= границы[1],
                  границы[1] <= продвижения.count
            else { throw ОшибкаИсполнения("разложить-строки", "Неверные границы строки") }
            return границы[0]..<границы[1]
        }
    }
}
