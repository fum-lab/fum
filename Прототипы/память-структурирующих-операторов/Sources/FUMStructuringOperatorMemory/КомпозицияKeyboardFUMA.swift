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
    private let одиночные: [String: String]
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
        одиночные = Dictionary(uniqueKeysWithValues: строки.compactMap { строка in
            guard строка.компоненты.count == 1, let ключ = строка.компоненты.first else { return nil }
            return (ключ, строка.знак)
        })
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
        let ответ = try выполнить(запрос)
        guard let знак = ответ.знак else { return nil }
        if ответ.вид == "диакритика" {
            return try .init(знак: нормализатор.нормализоватьNFC(предыдущая + знак), альтернатива: nil)
        }
        guard !предыдущие.isEmpty else { return nil }
        return .init(знак: знак, альтернатива: ответ.альтернатива)
    }

    public func вариант(основы основа: String, направление: String) throws -> String? {
        guard let удерживается = компоненты[Data(основа.utf8)], let первый = удерживается.first else { return nil }
        var знаки = варианты[первый] ?? [:]
        знаки.merge(одиночные, uniquingKeysWith: { прежний, _ in прежний })
        let ответ = try выполнить(.init(основа: [], удерживается: удерживается, направление: направление, знаки: знаки))
        return ответ.вид == "вариант" ? ответ.знак : nil
    }

    private func выполнить(_ запрос: Запрос) throws -> Решение {
        try JSONDecoder().decode(Решение.self, from: ВводТекстаFUMA.выполнить(граф, запрос))
    }
}

/// Состояние удержания двух клавиш между физическими событиями.
public struct МаршрутKeyboardFUMA {
    private struct Состояние: Codable {
        let основа: Int?
        let преобразование: Bool
    }

    private struct Запрос: Encodable {
        let событие: СобытиеКлавишиFUMA
        let состояние: Состояние
        let введённаяОснова: Int?
        let последнееНаправление: String?

        enum CodingKeys: String, CodingKey {
            case событие, состояние
            case введённаяОснова = "введённая-основа"
            case последнееНаправление = "последнее-направление"
        }
    }

    private struct Ответ: Decodable {
        let состояние: Состояние
        let маршрут: String
        let направление: String?
    }

    public enum Действие: Equatable {
        case редактор
        case keyboard(String?)
    }

    private let граф: ОпределениеОператора
    private var состояние = Состояние(основа: nil, преобразование: false)
    private var последнееНаправление: String?

    public init(граф: ОпределениеОператора) {
        self.граф = граф
    }

    public var клавишаОсновы: Int? { состояние.основа }

    public mutating func сбросить() {
        состояние = .init(основа: nil, преобразование: false)
        последнееНаправление = nil
    }

    public mutating func подтверждено(_ направление: String) {
        if состояние.преобразование, направление != "повтор" {
            последнееНаправление = направление
        }
    }

    @discardableResult
    public mutating func принять(_ событие: СобытиеКлавишиFUMA, введенаОснова: Bool = false) throws -> Действие {
        let запрос = Запрос(событие: событие, состояние: состояние,
            введённаяОснова: введенаОснова ? событие.клавиша : nil,
            последнееНаправление: последнееНаправление)
        let ответ = try JSONDecoder().decode(Ответ.self, from: ВводТекстаFUMA.выполнить(граф, запрос))
        состояние = ответ.состояние
        if !состояние.преобразование { последнееНаправление = nil }
        switch ответ.маршрут {
        case "Keyboard": return .keyboard(ответ.направление)
        case "редактор": return .редактор
        default: throw ОшибкаИсполнения("keyboard", "Неизвестный маршрут физической клавиши")
        }
    }
}
