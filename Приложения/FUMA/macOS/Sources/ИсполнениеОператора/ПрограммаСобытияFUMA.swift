import Foundation

/// Обработчик принимает JSON-значение события и вызывает операции общего каталога.
public struct ШагСобытияFUMA: Codable, Sendable {
    let операция: String
    let аргументы: [String: String]

    public init(операция: String, аргументы: [String: String]) {
        self.операция = операция
        self.аргументы = аргументы
    }
}

@MainActor struct ПрограммаСобытияFUMA {
    private enum Аргумент {
        case строка(String)
        case значение
        case результат(Int)

        init(_ строка: String, предыдущих: Int) throws {
            if строка == "$значение" {
                self = .значение
            } else if строка.hasPrefix("$результат:") {
                guard let номер = Int(строка.dropFirst("$результат:".count)),
                      номер > 0, номер <= предыдущих
                else { throw ПамятьAPI.Отказ.аргументы }
                self = .результат(номер - 1)
            } else {
                self = .строка(строка)
            }
        }

        func подставить(значение: String, результаты: [String]) -> String {
            switch self {
            case .строка(let текст): текст
            case .значение: значение
            case .результат(let индекс): результаты[индекс]
            }
        }
    }

    private struct Шаг {
        let операция: String
        let аргументы: [String: Аргумент]
    }

    private let шаги: [Шаг]

    init(_ исходник: [ШагСобытияFUMA], каталог: КаталогAPI, разрешены: Set<String>) throws {
        guard (1...16).contains(исходник.count),
              try JSONEncoder().encode(исходник).count <= 16_384
        else { throw ПамятьAPI.Отказ.аргументы }
        шаги = try исходник.enumerated().map { индекс, шаг in
            let ключ = try каталог.ключВызова(шаг.операция)
            guard разрешены.contains(ключ), каталог.синхронныйВызов(ключ) else { throw КаталогAPI.Отказ.имя }
            let аргументы = try шаг.аргументы.mapValues { try Аргумент($0, предыдущих: индекс) }
            return Шаг(операция: ключ, аргументы: аргументы)
        }
    }

    func выполнить(_ вход: String, каталог: КаталогAPI, память: ПамятьAPI) async throws {
        // Имена результатов живут до конца события. Ссылки на объекты сцены
        // указывают на те же объекты, которыми управляет обычный вызов MCP.
        var состояние = память
        var результаты: [String] = []
        for шаг in шаги {
            let аргументы = шаг.аргументы.mapValues { $0.подставить(значение: вход, результаты: результаты) }
            let результат = try await каталог.вызвать(шаг.операция, аргументы: аргументы, память: &состояние)
            результаты.append(результат)
        }
    }
}
