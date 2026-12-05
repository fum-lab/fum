import Foundation

/// Границы соседних строк в том кадре, из которого принято нажатие.
public struct СтрокиКурсораFUMA: Codable, Equatable, Sendable {
    private struct Перемещение: Codable, Equatable, Sendable {
        let опора, начало, конец: Int
    }

    private let вверх, вниз: Перемещение

    public init(диапазоны: [Range<Int>], начало: Int, конец: Int) {
        func соседняя(_ позиция: Int, _ шаг: Int) -> Перемещение {
            guard let текущая = диапазоны.lastIndex(where: { $0.lowerBound <= позиция }),
                  диапазоны.indices.contains(текущая + шаг) else {
                return .init(опора: позиция, начало: позиция, конец: позиция)
            }
            let цель = диапазоны[текущая + шаг]
            return .init(опора: диапазоны[текущая].lowerBound, начало: цель.lowerBound, конец: цель.upperBound)
        }
        вверх = соседняя(начало, -1)
        вниз = соседняя(конец, 1)
    }
}

public struct СобытиеКлавишиFUMA: Codable, Equatable, Sendable {
    public enum Фаза: String, Codable, Equatable, Sendable {
        case вниз, вверх, повтор
        case потеряФокуса = "потеря-фокуса"
    }

    public let номер, клавиша: Int
    public let фаза: Фаза
    public let модификаторы: Int
    public let строкиКурсора: СтрокиКурсораFUMA?

    public init(номер: Int, клавиша: Int, фаза: Фаза, модификаторы: Int,
                строкиКурсора: СтрокиКурсораFUMA? = nil) {
        self.номер = номер
        self.клавиша = клавиша
        self.фаза = фаза
        self.модификаторы = модификаторы
        self.строкиКурсора = строкиКурсора
    }
}

public struct ТаблицаКлавишFUMA: Sendable, Equatable {
    let узел: УзелОпределения
    private let исходник: Data

    public static func == (левая: Self, правая: Self) -> Bool {
        левая.исходник == правая.исходник
    }

    public init(_ данные: Data) throws {
        var разбор = try РазборОпределения(данные)
        let узел = try разбор.разобрать()
        guard case .объект = узел else {
            throw ОшибкаИсполнения("раскладка", "Ожидался объект таблицы клавиш")
        }
        исходник = данные
        self.узел = узел
    }
}

public struct ПамятьТекстаFUMA: Codable, Equatable, Sendable {
    public let номер: Int
    public let текст: String
    public let начало, конец: Int
    public let колонкаКурсора: Int?

    public init(номер: Int, текст: String, начало: Int, конец: Int, колонкаКурсора: Int? = nil) {
        self.номер = номер
        self.текст = текст
        self.начало = начало
        self.конец = конец
        self.колонкаКурсора = колонкаКурсора
    }
}

/// Полуоткрытый диапазон байтов в предыдущем тексте и длина вставки в байтах результата.
public struct ПравкаТекстаFUMA: Codable, Equatable, Sendable {
    public let началоБайт, конецБайт, байтовВставки: Int
}

public struct ПереходТекстаFUMA: Decodable, Equatable, Sendable {
    public let память: ПамятьТекстаFUMA
    public let изменилось: Bool
    public let исход: String
    public let правка: ПравкаТекстаFUMA?
}

/// Передаёт событие двум программам FUMA и возвращает состояние потребителю.
public struct ВводТекстаFUMA {
    private struct ЗапросНазначения: Encodable {
        let событие: УзелОпределения
        let раскладка: УзелОпределения
    }

    private struct ЗапросПерехода: Encodable {
        let память: ПамятьТекстаFUMA
        let назначение: УзелОпределения
        let строкиКурсора: СтрокиКурсораFUMA?
    }

    let назначение, переход: ОпределениеОператора

    public init(назначение: ОпределениеОператора, переход: ОпределениеОператора) {
        self.назначение = назначение
        self.переход = переход
    }

    public func принять(_ событие: СобытиеКлавишиFUMA, раскладка: ТаблицаКлавишFUMA,
                        после память: ПамятьТекстаFUMA) throws -> ПереходТекстаFUMA {
        let узелСобытия = try Self.узел(каноническиеДанные(событие))
        return try применить(назначить(узелСобытия, раскладка: раскладка), после: память,
                            строкиКурсора: событие.строкиКурсора)
    }

    func назначить(_ событие: УзелОпределения, раскладка: ТаблицаКлавишFUMA,
                   правило: ПравилоВводаFUMA? = nil) throws -> УзелОпределения {
        if let действие = try правило?.переопределение(для: событие) { return действие }
        return try Self.узел(Self.выполнить(назначение, ЗапросНазначения(событие: событие, раскладка: раскладка.узел)))
    }

    func применить(_ назначение: УзелОпределения, после память: ПамятьТекстаFUMA,
                    строкиКурсора: СтрокиКурсораFUMA? = nil) throws -> ПереходТекстаFUMA {
        try Self.применить(назначение, переходом: переход, после: память, строкиКурсора: строкиКурсора)
    }

    static func применить(_ назначение: УзелОпределения, переходом переход: ОпределениеОператора,
                          после память: ПамятьТекстаFUMA, строкиКурсора: СтрокиКурсораFUMA? = nil) throws -> ПереходТекстаFUMA {
        let запрос = ЗапросПерехода(память: память, назначение: назначение, строкиКурсора: строкиКурсора)
        return try JSONDecoder().decode(ПереходТекстаFUMA.self, from: Self.выполнить(переход, запрос))
    }

    static func узел(_ данные: Data) throws -> УзелОпределения {
        var разбор = try РазборОпределения(данные, входJSON: true)
        return try разбор.разобрать()
    }

    static func выполнить(_ программа: ОпределениеОператора, _ вход: some Encodable) throws -> Data {
        let json = String(decoding: try каноническиеДанные(вход), as: UTF8.self)
        let результат = try AutomationExecutor.выполнить(программа, вход: .текст(json)).результат
        guard case .текст(let ответ) = результат else {
            throw ОшибкаИсполнения("ввод", "Ожидался ответ программы в JSON")
        }
        return Data(ответ.utf8)
    }
}
