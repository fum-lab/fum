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
