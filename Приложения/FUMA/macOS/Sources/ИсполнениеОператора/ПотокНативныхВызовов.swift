// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
#if os(Linux)
import Glibc
#else
import Darwin
#endif

/// Одна строка JSON задаёт один вызов. Ответ выдаётся до чтения следующего запроса.
public enum ПотокНативныхВызовов {
    public static let флаг = "--поток-нативных-вызовов"
    public static let перевод = "--перевести-вызовы-в-swift"
    static let пределСтроки = 4096

    private struct Ответ: Encodable {
        let id: String?
        let процесс = getpid()
        var результат: String?
        var ошибка: String?
        var сбой: ПамятьAPI.Сбой?
    }

    @MainActor private static func вызвать(_ запрос: ЗапросПотокаAPI, память: inout ПамятьAPI) async -> Ответ {
        do {
            let выполнить: @MainActor (String, [String: String], inout ПамятьAPI) async throws -> String = КаталогAPI.общий.вызвать
            let результат = try await выполнить(запрос.операция, запрос.аргументы, &память)
            return Ответ(id: запрос.id, результат: результат)
        } catch let причина as ПамятьAPI.Сбой {
            return Ответ(id: запрос.id, ошибка: "ошибка-api", сбой: причина)
        } catch let отказ as КаталогAPI.Отказ {
            return Ответ(id: запрос.id, ошибка: отказ.rawValue)
        } catch let отказ as ОтказТипаСодержимого {
            return Ответ(id: запрос.id, ошибка: отказ.rawValue)
        } catch {
            return Ответ(id: запрос.id, ошибка: "ошибка-вызова")
        }
    }

    @MainActor public static func обслужить(
        аргументы: [String], вход: FileHandle = .standardInput, выход: FileHandle = .standardOutput
    ) async throws {
        let события = аргументы.last == "--события"
        let режим = события ? Array(аргументы.dropLast()) : аргументы
        let раздельно = режим == [перевод, "--файлы"]
        let трансляция = раздельно || режим == [перевод]
        guard трансляция || режим == [флаг] else { throw ОшибкаКомандногоИсполнения.аргументы }
        var память = ПамятьAPI()
        var операции: [String] = []
        var блоки: [Int: Int] = [:]
        let декодировщик = JSONDecoder()
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        func отправить(_ ответ: Ответ) throws {
            var данные = try кодировщик.encode(ответ)
            данные.append(10)
            try выход.write(contentsOf: данные)
        }

        func разобрать(_ строка: Data) throws -> СтрокаПотокаAPI? {
            guard события else {
                return (try? декодировщик.decode(ЗапросПотокаAPI.self, from: строка)).map(СтрокаПотокаAPI.вызов)
            }
            do {
                return try декодировщик.decode(СтрокаПотокаAPI.self, from: строка)
            } catch {
                // Опознанный конверт события сохраняет строгую проверку всего блока.
                if let объект = try? JSONSerialization.jsonObject(with: строка) as? [String: Any],
                   объект.keys.contains("событие") {
                    throw error
                }
                return nil
            }
        }

        func обработать(_ строка: Data) async throws {
            let разобранная = try разобрать(строка)
            if case .событие(let пакет) = разобранная {
                let каталог = КаталогAPI.общий
                let событие = try СобытиеПотокаAPI(пакет) { ключ in
                    let имя = try каталог.ключВызова(ключ)
                    guard каталог.синхронныйВызов(имя) else { throw КаталогAPI.Отказ.имя }
                    return имя
                }
                if трансляция {
                    guard операции.count <= 65_536 - событие.числоШагов else { throw КаталогAPI.Отказ.аргументы }
                    блоки[операции.count] = событие.числоШагов
                    операции.append(contentsOf: пакет.вызовы.map(\.операция))
                } else {
                    var памятьСобытия = память
                    var ответы: [String] = []
                    for индекс in 0..<событие.числоШагов {
                        let запрос = try событие.запрос(индекс, ответы: ответы)
                        let ответ = await вызвать(запрос, память: &памятьСобытия)
                        try отправить(ответ)
                        guard let значение = ответ.результат else { break }
                        ответы.append(значение)
                    }
                }
                return
            }
            if строка.count > пределСтроки {
                guard !трансляция else { throw КаталогAPI.Отказ.аргументы }
                try отправить(Ответ(id: nil, ошибка: "превышен-размер"))
                return
            }
            guard case .вызов(let запрос) = разобранная, !запрос.id.isEmpty else {
                guard !трансляция else { throw КаталогAPI.Отказ.аргументы }
                try отправить(Ответ(id: nil, ошибка: "неверный-запрос"))
                return
            }
            if трансляция {
                guard операции.count < 65_536 else { throw КаталогAPI.Отказ.аргументы }
                операции.append(запрос.операция)
            } else {
                try отправить(await вызвать(запрос, память: &память))
            }
        }

        let предел = события ? ПакетСобытияAPI.пределСтроки : пределСтроки
        var буфер = [UInt8](repeating: 0, count: пределСтроки)
        var строка = Data()
        var переполнение = false
        while true {
            let принято = буфер.withUnsafeMutableBytes { read(вход.fileDescriptor, $0.baseAddress, $0.count) }
            if принято < 0 {
                if errno == EINTR { continue }
                throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
            }
            if принято == 0 {
                if трансляция {
                    guard !переполнение, строка.isEmpty else { throw КаталогAPI.Отказ.аргументы }
                    if раздельно {
                        let файлы = try КаталогAPI.общий.исходники(операции, раздельно: true, блоки: блоки)
                        let кодировщик = JSONEncoder()
                        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
                        try выход.write(contentsOf: кодировщик.encode(файлы))
                    } else {
                        let код = try КаталогAPI.общий.перевести(операции, блоки: блоки)
                        try выход.write(contentsOf: Data(код.utf8))
                    }
                    return
                }
                if переполнение || !строка.isEmpty {
                    try отправить(Ответ(id: nil, ошибка: переполнение ? "превышен-размер" : "незавершённый-запрос"))
                }
                return
            }
            for байт in буфер.prefix(принято) {
                if байт == 10 {
                    if переполнение {
                        guard !трансляция else { throw КаталогAPI.Отказ.аргументы }
                        try отправить(Ответ(id: nil, ошибка: "превышен-размер"))
                    } else {
                        try await обработать(строка)
                    }
                    строка.removeAll(keepingCapacity: true)
                    переполнение = false
                } else if строка.count < предел {
                    строка.append(байт)
                } else {
                    переполнение = true
                }
            }
        }
    }
}

import Foundation
#if canImport(UniformTypeIdentifiers)
import UniformTypeIdentifiers
#endif

enum ОтказТипаСодержимого: String, Error {
    case тип = "тип-неизвестен"
    case платформа = "операция-недоступна"
}

func определитьТипСодержимого(_ аргументы: [String: String]) throws -> String {
    guard аргументы.count == 1, let расширение = аргументы["расширение"],
          !расширение.isEmpty, расширение.utf8.count <= 255,
          !расширение.hasPrefix("."), !расширение.contains("/"),
          расширение.rangeOfCharacter(from: .whitespacesAndNewlines.union(.controlCharacters)) == nil
    else { throw ПамятьAPI.Отказ.аргументы }
    #if canImport(UniformTypeIdentifiers)
    guard let тип = UTType(filenameExtension: расширение)?.preferredMIMEType else {
        throw ОтказТипаСодержимого.тип
    }
    return тип
    #else
    throw ОтказТипаСодержимого.платформа
    #endif
}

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

let текстТипаСодержимогоAPI = "import Foundation\n#if canImport(UniformTypeIdentifiers)\nimport UniformTypeIdentifiers\n#endif\n\nenum ОтказТипаСодержимого: String, Error {\n    case тип = \"тип-неизвестен\"\n    case платформа = \"операция-недоступна\"\n}\n\nfunc определитьТипСодержимого(_ аргументы: [String: String]) throws -> String {\n    guard аргументы.count == 1, let расширение = аргументы[\"расширение\"],\n          !расширение.isEmpty, расширение.utf8.count <= 255,\n          !расширение.hasPrefix(\".\"), !расширение.contains(\"/\"),\n          расширение.rangeOfCharacter(from: .whitespacesAndNewlines.union(.controlCharacters)) == nil\n    else { throw ПамятьAPI.Отказ.аргументы }\n    #if canImport(UniformTypeIdentifiers)\n    guard let тип = UTType(filenameExtension: расширение)?.preferredMIMEType else {\n        throw ОтказТипаСодержимого.тип\n    }\n    return тип\n    #else\n    throw ОтказТипаСодержимого.платформа\n    #endif\n}\n"
let текстАргументовСобытияAPI = "import Foundation\n\nenum АргументСобытия {\n    case строка(String)\n    case поле(String)\n    case результат(Int)\n\n    init(_ строка: String, предыдущих: Int, поля: Set<String>) throws {\n        if строка == \"$значение\" || строка.hasPrefix(\"$событие:\") {\n            let имя = строка == \"$значение\" ? \"значение\" : String(строка.dropFirst(\"$событие:\".count))\n            guard поля.contains(имя) else { throw ПамятьAPI.Отказ.аргументы }\n            self = .поле(имя)\n        } else if строка.hasPrefix(\"$результат:\") {\n            guard let номер = Int(строка.dropFirst(\"$результат:\".count)),\n                  номер > 0, номер <= предыдущих\n            else { throw ПамятьAPI.Отказ.аргументы }\n            self = .результат(номер - 1)\n        } else {\n            self = .строка(строка)\n        }\n    }\n\n    func подставить(поля: [String: String], ответ: (Int) throws -> String) throws -> String {\n        switch self {\n        case .строка(let текст):\n            return текст\n        case .поле(let имя):\n            guard let текст = поля[имя] else { throw ПамятьAPI.Отказ.аргументы }\n            return текст\n        case .результат(let индекс):\n            return try ответ(индекс)\n        }\n    }\n}\n\nstruct ЗапросПотокаAPI: Codable {\n    let id: String\n    let операция: String\n    let аргументы: [String: String]\n}\n\nstruct ПакетСобытияAPI: Codable {\n    static let пределСтроки = 24_576\n\n    let поля: [String: String]\n    let вызовы: [ЗапросПотокаAPI]\n}\n\nenum СтрокаПотокаAPI: Codable {\n    case вызов(ЗапросПотокаAPI)\n    case событие(ПакетСобытияAPI)\n\n    private enum Ключ: String, CodingKey { case событие }\n\n    init(from decoder: any Decoder) throws {\n        let конверт = try decoder.container(keyedBy: Ключ.self)\n        if конверт.contains(.событие) {\n            self = .событие(try конверт.decode(ПакетСобытияAPI.self, forKey: .событие))\n        } else {\n            self = .вызов(try ЗапросПотокаAPI(from: decoder))\n        }\n    }\n}\n\nextension СтрокаПотокаAPI {\n    func encode(to encoder: any Encoder) throws {\n        switch self {\n        case .вызов(let запрос):\n            try запрос.encode(to: encoder)\n        case .событие(let пакет):\n            var конверт = encoder.container(keyedBy: Ключ.self)\n            try конверт.encode(пакет, forKey: .событие)\n        }\n    }\n}\n\nstruct СобытиеПотокаAPI {\n    private struct Шаг {\n        let id: String\n        let операция: String\n        let аргументы: [String: АргументСобытия]\n    }\n\n    private let поля: [String: String]\n    private let шаги: [Шаг]\n    var операции: [String] { шаги.map(\\.операция) }\n    var числоШагов: Int { шаги.count }\n\n    init(_ пакет: ПакетСобытияAPI, разрешить: (String) throws -> String) throws {\n        let вызовы = пакет.вызовы\n        guard (1...16).contains(вызовы.count), Set(вызовы.map(\\.id)).count == вызовы.count,\n              вызовы.allSatisfy({ (1...128).contains($0.id.utf8.count) })\n        else { throw ПамятьAPI.Отказ.аргументы }\n        поля = пакет.поля\n        let имена = Set(пакет.поля.keys)\n        шаги = try вызовы.enumerated().map { индекс, вызов in\n            let операция = try разрешить(вызов.операция)\n            let аргументы = try вызов.аргументы.mapValues {\n                try АргументСобытия($0, предыдущих: индекс, поля: имена)\n            }\n            return Шаг(id: вызов.id, операция: операция, аргументы: аргументы)\n        }\n    }\n\n    func запрос(_ индекс: Int, ответы: [String]) throws -> ЗапросПотокаAPI {\n        guard шаги.indices.contains(индекс), ответы.count == индекс else { throw ПамятьAPI.Отказ.аргументы }\n        let шаг = шаги[индекс]\n        let аргументы = try шаг.аргументы.mapValues { значение in\n            try значение.подставить(поля: поля) { ответы[$0] }\n        }\n        return ЗапросПотокаAPI(id: шаг.id, операция: шаг.операция, аргументы: аргументы)\n    }\n}\n"
