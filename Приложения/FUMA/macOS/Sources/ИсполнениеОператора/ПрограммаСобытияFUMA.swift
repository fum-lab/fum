import Foundation

/// Обработчик принимает JSON-значение события и вызывает операции общего каталога.
public struct ШагСобытияFUMA: Codable, Sendable, Equatable {
    let операция: String
    let аргументы: [String: String]

    public init(операция: String, аргументы: [String: String]) {
        self.операция = операция
        self.аргументы = аргументы
    }
}

@MainActor struct ПрограммаСобытияFUMA {
    enum Аргумент {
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

    private struct Шаг {
        let исходник: ШагСобытияFUMA
        let аргументы: [String: Аргумент]
    }

    private let шаги: [Шаг]
    var описание: [ШагСобытияFUMA] { шаги.map(\.исходник) }

    init(_ исходник: [ШагСобытияFUMA], каталог: КаталогAPI, разрешены: Set<String>, поля: Set<String>) throws {
        guard (1...16).contains(исходник.count),
              try JSONEncoder().encode(исходник).count <= 16_384
        else { throw ПамятьAPI.Отказ.аргументы }
        шаги = try исходник.enumerated().map { индекс, шаг in
            let ключ = try каталог.ключВызова(шаг.операция)
            guard разрешены.contains(ключ), каталог.синхронныйВызов(ключ) else { throw КаталогAPI.Отказ.имя }
            let аргументы = try шаг.аргументы.mapValues { try Аргумент($0, предыдущих: индекс, поля: поля) }
            return Шаг(исходник: ШагСобытияFUMA(операция: ключ, аргументы: шаг.аргументы), аргументы: аргументы)
        }
    }

    static func кодОшибки(_ ошибка: any Error) -> String {
        switch ошибка {
        case let отказ as ПамятьAPI.Отказ: отказ.rawValue
        case let сбой as ПамятьAPI.Сбой: сбой.домен + "/" + String(сбой.код)
        default: "ошибка-вызова"
        }
    }

    func выполнить(_ вход: [String: String], каталог: КаталогAPI, память: ПамятьAPI,
                   приОтвете: (String) -> Void) async throws {
        // Имена результатов живут до конца события. Ссылки на объекты сцены
        // указывают на те же объекты, которыми управляет обычный вызов MCP.
        var состояние = память
        var результаты: [String] = []
        for шаг in шаги {
            let аргументы = try шаг.аргументы.mapValues { поле in
                try поле.подставить(поля: вход) { результаты[$0] }
            }
            let результат = try await каталог.вызвать(шаг.исходник.операция, аргументы: аргументы, память: &состояние)
            результаты.append(результат)
            приОтвете(результат)
        }
    }
}
