import Foundation
import МодельГлифа

/// Связывает байтовые ряды двух определений экспорта простого глифа.
public struct ЭкспортГлифаSFNT: Sendable {
    private let заголовок: ОпределениеОператора
    private let точки: ОпределениеОператора

    public init(заголовок: ОпределениеОператора, точки: ОпределениеОператора) {
        self.заголовок = заголовок
        self.точки = точки
    }

    private struct ВходЗаголовка: Encodable {
        let точки: [ТочкаГлифа]
        let длиныКонтуров: [Int]
        let границы: [String: Int32]
    }

    private struct РядыЗаголовка: Decodable {
        let заголовок: [UInt8]
        let концы: [[UInt8]]
        let длинаИнструкций: [UInt8]
    }

    public func байты(_ модель: КонтурыГлифа) throws -> [UInt8] {
        let контуры = модель.контуры
        let всеТочки = контуры.flatMap(\.точки)
        let икс = всеТочки.map(\.икс), игрек = всеТочки.map(\.игрек)
        let вход = ВходЗаголовка(точки: всеТочки, длиныКонтуров: контуры.map { $0.точки.count },
            границы: ["иксMin": икс.min() ?? 0, "игрекMin": игрек.min() ?? 0,
                      "иксMax": икс.max() ?? 0, "игрекMax": игрек.max() ?? 0])
        let начало: РядыЗаголовка = try выполнить(заголовок, вход)
        let ряды: [[UInt8]] = try выполнить(точки, всеТочки)
        let записи = ряды.dropFirst()
        guard ряды.first?.isEmpty == true, записи.count == всеТочки.count,
              записи.allSatisfy({ $0.count == 5 }) else {
            throw ОшибкаИсполнения("экспорт-glyf", "Неверные байтовые ряды точек")
        }
        var байты = начало.заголовок
        байты.append(contentsOf: начало.концы.joined())
        байты.append(contentsOf: начало.длинаИнструкций)
        байты.append(contentsOf: записи.map { $0[0] })
        байты.append(contentsOf: записи.flatMap { $0[1...2] })
        байты.append(contentsOf: записи.flatMap { $0[3...4] })
        return байты
    }

    /// Модели передаются в порядке номеров глифов, начиная с нулевого.
    public func таблицы(_ модели: [КонтурыГлифа], смещения: ОпределениеОператора)
        throws -> (glyf: [UInt8], loca: [UInt8])
    {
        guard (1...65535).contains(модели.count) else {
            throw ОшибкаИсполнения("экспорт-glyf", "Недопустимое число глифов")
        }
        let записи = try модели.map { try байты($0) }
        let адреса: [[UInt8]] = try выполнить(смещения, записи.map(\.count))
        guard адреса.count == записи.count + 1, адреса.allSatisfy({ $0.count == 4 }) else {
            throw ОшибкаИсполнения("экспорт-loca", "Неверные записи смещений")
        }
        return (Array(записи.joined()), Array(адреса.joined()))
    }

    private func выполнить<Вход: Encodable, Выход: Decodable>(
        _ программа: ОпределениеОператора, _ вход: Вход
    ) throws -> Выход {
        let текст = String(decoding: try каноническиеДанные(вход), as: UTF8.self)
        let результат = try AutomationExecutor.выполнить(программа, вход: .текст(текст)).результат
        guard case .текст(let ответ) = результат else {
            throw ОшибкаИсполнения("экспорт-glyf", "Граф не вернул JSON")
        }
        return try JSONDecoder().decode(Выход.self, from: Data(ответ.utf8))
    }
}
