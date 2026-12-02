import Foundation
#if os(Linux)
import Glibc
#else
import Darwin
import UniformTypeIdentifiers
#endif

/// Одна строка JSON задаёт один вызов. Ответ выдаётся до чтения следующего запроса.
public enum ПотокНативныхВызовов {
    public static let флаг = "--поток-нативных-вызовов"
    public static let перевод = "--перевести-вызовы-в-swift"
    static let пределСтроки = 4096

    private struct Запрос: Decodable {
        let id: String
        let операция: String
        let аргументы: [String: String]
    }

    private struct Ответ: Encodable {
        let id: String?
        let процесс = getpid()
        var результат: String?
        var ошибка: String?
        var сбой: ПамятьAPI.Сбой?
    }

    @MainActor private static func вызвать(_ строка: Data, память: inout ПамятьAPI) async -> Ответ {
        guard let запрос = try? JSONDecoder().decode(Запрос.self, from: строка),
              !запрос.id.isEmpty else { return Ответ(id: nil, ошибка: "неверный-запрос") }
        if запрос.операция != "тип-содержимого" {
            do {
                let выполнить: @MainActor (String, [String: String], inout ПамятьAPI) async throws -> String = КаталогAPI.общий.вызвать
                let результат = try await выполнить(запрос.операция, запрос.аргументы, &память)
                return Ответ(id: запрос.id, результат: результат)
            } catch let причина as ПамятьAPI.Сбой {
                return Ответ(id: запрос.id, ошибка: "ошибка-api", сбой: причина)
            } catch let отказ as КаталогAPI.Отказ {
                return Ответ(id: запрос.id, ошибка: отказ.rawValue)
            } catch {
                return Ответ(id: запрос.id, ошибка: "ошибка-вызова")
            }
        }
        guard запрос.аргументы.count == 1, let расширение = запрос.аргументы["расширение"],
              !расширение.isEmpty, расширение.utf8.count <= 255,
              !расширение.hasPrefix("."), !расширение.contains("/"),
              расширение.rangeOfCharacter(from: .whitespacesAndNewlines.union(.controlCharacters)) == nil
        else { return Ответ(id: запрос.id, ошибка: "неверные-аргументы") }
        #if os(Linux)
        return Ответ(id: запрос.id, ошибка: "операция-недоступна")
        #else
        guard let тип = UTType(filenameExtension: расширение)?.preferredMIMEType else {
            return Ответ(id: запрос.id, ошибка: "тип-неизвестен")
        }
        return Ответ(id: запрос.id, результат: тип)
        #endif
    }

    @MainActor public static func обслужить(
        аргументы: [String], вход: FileHandle = .standardInput, выход: FileHandle = .standardOutput
    ) async throws {
        let раздельно = аргументы == [перевод, "--файлы"]
        let трансляция = раздельно || аргументы == [перевод]
        guard трансляция || аргументы == [флаг] else { throw ОшибкаКомандногоИсполнения.аргументы }
        var память = ПамятьAPI()
        var операции: [String] = []
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        func отправить(_ ответ: Ответ) throws {
            var данные = try кодировщик.encode(ответ)
            данные.append(10)
            try выход.write(contentsOf: данные)
        }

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
                        let файлы = try КаталогAPI.общий.исходники(операции, раздельно: true)
                        let кодировщик = JSONEncoder()
                        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
                        try выход.write(contentsOf: кодировщик.encode(файлы))
                    } else {
                        let код = try КаталогAPI.общий.перевести(операции)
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
                    if трансляция {
                        guard !переполнение, операции.count < 65536,
                              let запрос = try? JSONDecoder().decode(Запрос.self, from: строка),
                              !запрос.id.isEmpty else { throw КаталогAPI.Отказ.аргументы }
                        операции.append(запрос.операция)
                    } else {
                        try отправить(переполнение ? Ответ(id: nil, ошибка: "превышен-размер") : await вызвать(строка, память: &память))
                    }
                    строка.removeAll(keepingCapacity: true)
                    переполнение = false
                } else if строка.count < пределСтроки {
                    строка.append(байт)
                } else {
                    переполнение = true
                }
            }
        }
    }
}
