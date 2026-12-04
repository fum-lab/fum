import Foundation

enum АргументСобытия {
    case строка(String)
    case поле(String)
    case результат(Int)

    init(_ строка: String, предыдущих: Int, поля: Set<String>) throws {
        if строка == "$значение" || строка.hasPrefix("$событие:") {
            let имя = строка == "$значение" ? "значение" : String(строка.dropFirst("$событие:".count))
            guard поля.contains(имя) else { throw ПамятьAPI.Отказ.аргументы }
            self = .поле(имя)
        } else if строка.hasPrefix("$результат:") {
            guard let номер = Int(строка.dropFirst("$результат:".count)),
                  номер > 0, номер <= предыдущих
            else { throw ПамятьAPI.Отказ.аргументы }
            self = .результат(номер - 1)
        } else {
            self = .строка(строка)
        }
    }

    func подставить(поля: [String: String], ответ: (Int) throws -> String) throws -> String {
        switch self {
        case .строка(let текст):
            return текст
        case .поле(let имя):
            guard let текст = поля[имя] else { throw ПамятьAPI.Отказ.аргументы }
            return текст
        case .результат(let индекс):
            return try ответ(индекс)
        }
    }
}

struct ЗапросПотокаAPI: Codable {
    let id: String
    let операция: String
    let аргументы: [String: String]
}

struct ПакетСобытияAPI: Codable {
    static let пределСтроки = 24_576

    let поля: [String: String]
    let вызовы: [ЗапросПотокаAPI]
}

enum СтрокаПотокаAPI: Codable {
    case вызов(ЗапросПотокаAPI)
    case событие(ПакетСобытияAPI)

    private enum Ключ: String, CodingKey { case событие }

    init(from decoder: any Decoder) throws {
        let конверт = try decoder.container(keyedBy: Ключ.self)
        if конверт.contains(.событие) {
            self = .событие(try конверт.decode(ПакетСобытияAPI.self, forKey: .событие))
        } else {
            self = .вызов(try ЗапросПотокаAPI(from: decoder))
        }
    }
}

extension СтрокаПотокаAPI {
    func encode(to encoder: any Encoder) throws {
        switch self {
        case .вызов(let запрос):
            try запрос.encode(to: encoder)
        case .событие(let пакет):
            var конверт = encoder.container(keyedBy: Ключ.self)
            try конверт.encode(пакет, forKey: .событие)
        }
    }
}

struct СобытиеПотокаAPI {
    private struct Шаг {
        let id: String
        let операция: String
        let аргументы: [String: АргументСобытия]
    }

    private let поля: [String: String]
    private let шаги: [Шаг]
    var операции: [String] { шаги.map(\.операция) }
    var числоШагов: Int { шаги.count }

    init(_ пакет: ПакетСобытияAPI, разрешить: (String) throws -> String) throws {
        let вызовы = пакет.вызовы
        guard (1...16).contains(вызовы.count), Set(вызовы.map(\.id)).count == вызовы.count,
              вызовы.allSatisfy({ (1...128).contains($0.id.utf8.count) })
        else { throw ПамятьAPI.Отказ.аргументы }
        поля = пакет.поля
        let имена = Set(пакет.поля.keys)
        шаги = try вызовы.enumerated().map { индекс, вызов in
            let операция = try разрешить(вызов.операция)
            let аргументы = try вызов.аргументы.mapValues {
                try АргументСобытия($0, предыдущих: индекс, поля: имена)
            }
            return Шаг(id: вызов.id, операция: операция, аргументы: аргументы)
        }
    }

    func запрос(_ индекс: Int, ответы: [String]) throws -> ЗапросПотокаAPI {
        guard шаги.indices.contains(индекс), ответы.count == индекс else { throw ПамятьAPI.Отказ.аргументы }
        let шаг = шаги[индекс]
        let аргументы = try шаг.аргументы.mapValues { значение in
            try значение.подставить(поля: поля) { ответы[$0] }
        }
        return ЗапросПотокаAPI(id: шаг.id, операция: шаг.операция, аргументы: аргументы)
    }
}
