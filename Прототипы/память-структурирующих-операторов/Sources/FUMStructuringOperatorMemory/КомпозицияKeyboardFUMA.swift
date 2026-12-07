import Foundation

struct СловарьKeyboard: Decodable {
    let версия: String
    let строки: [Строка]
    struct Строка: Decodable {
        let знак: String
        let компоненты: [String]
        init(from decoder: any Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            знак = try поля.decode(String.self)
            компоненты = try поля.decode([String].self)
        }
    }
}

/// Вычисляет замену предыдущей графемы по закреплённому словарю Keyboard.
public struct КомпозицияKeyboardFUMA: Sendable {
    public struct Замена: Equatable, Sendable {
        public let знак: String
        public let альтернатива: String?
    }

    private struct Запрос: Encodable {
        let основа, удерживается: [String]
        let направление: String
        let знаки: [String: String]
    }

    private struct Решение: Decodable {
        let вид: String
        let знак, альтернатива: String?
    }

    private let граф: ОпределениеОператора
    private let нормализатор: ПоискUnicodeFUMA
    private let компоненты: [Data: [String]]
    private let варианты: [String: [String: String]]
    private let диакритика: [String: [String: String]]

    public init(определение: Data, графемы: ПрофильГрафемFUMA) throws {
        guard let данные = try ПоискUnicodeFUMA.проверенныеРесурсы(графемы).словарьKeyboard else {
            throw ОшибкаИсполнения("keyboard", "Нет закреплённого словаря Keyboard")
        }
        let словарь = try JSONDecoder().decode(СловарьKeyboard.self, from: данные)
        let строки = словарь.строки.filter { !$0.компоненты.isEmpty && $0.компоненты != ["combined"] }
        граф = try .разобрать(определение)
        нормализатор = try .init(графемы: графемы)
        компоненты = Dictionary(uniqueKeysWithValues: строки.map { (Data($0.знак.utf8), $0.компоненты) })
        var варианты: [String: [String: String]] = [:]
        var диакритика: [String: [String: String]] = [:]
        for строка in строки {
            let ключ = строка.компоненты.joined(separator: ",")
            if let первый = строка.компоненты.first {
                варианты[первый, default: [:]][ключ] = строка.знак
            }
            if let последний = строка.компоненты.last, ["combining", "above", "below"].contains(последний) {
                диакритика[последний, default: [:]][ключ] = строка.знак
            }
        }
        self.варианты = варианты
        self.диакритика = диакритика
    }

    public func составить(предыдущая: String, основа: String, направление: String) throws -> Замена? {
        guard let позиция = ["←": "combining", "↖": "above", "↙": "below"][направление],
              let удерживается = компоненты[Data(основа.utf8)]?
                .filter({ !["latin", "greek", "cyrillic"].contains($0) }),
              !удерживается.isEmpty else { return nil }
        let предыдущие = компоненты[Data(предыдущая.utf8)] ?? []
        var знаки = предыдущие.first.flatMap { варианты[$0] } ?? [:]
        знаки.merge(диакритика[позиция] ?? [:], uniquingKeysWith: { прежний, _ in прежний })
        let запрос = Запрос(основа: предыдущие, удерживается: удерживается, направление: направление, знаки: знаки)
        let ответ = try JSONDecoder().decode(Решение.self, from: ВводТекстаFUMA.выполнить(граф, запрос))
        guard let знак = ответ.знак else { return nil }
        if ответ.вид == "диакритика" {
            return try .init(знак: нормализатор.нормализоватьNFC(предыдущая + знак), альтернатива: nil)
        }
        guard !предыдущие.isEmpty else { return nil }
        return .init(знак: знак, альтернатива: ответ.альтернатива)
    }
}
