import Darwin
import Foundation
import FUMStructuringOperatorMemory
import КонтейнерНаблюдений

enum АрхивВычисленияFUMA {
    enum Режим: String { case запись, повтор, отказ, автономно, возврат }
    enum Отказ: Error { case запись, несовпадение, сетьДоступна }

    private struct Запись: Codable {
        let определение: Data
        let вход: Data
        let наблюдение: Data
    }

    private struct Отчёт: Encodable {
        let режим: String
        let pid: Int32
        let записей: Int
        let хэшЦепочки: String
        let результат: [UInt8]
        let сетьЗапрещена: Bool
    }

    struct ОтчётОбмена: Encodable {
        let pid: Int32
        let записей: Int
        let хэшЦепочки: String
        let исходныйРезультат: [UInt8]
        let новыйРезультат: [UInt8]
    }

    private static let имя = "ios-utf32le-v1"
    private static let имяПродолжения = "ios-utf32le-v2"
    private static let байтыUTF32LE: [UInt8] = [65, 0, 0, 0, 81, 4, 0, 0, 66, 246, 1, 0]
    private static let байтыПродолжения = байтыUTF32LE + [13, 0, 0, 0, 10, 0, 0, 0, 69, 0, 0, 0, 1, 3, 0, 0]

    static func проверить(_ режим: Режим, в документы: URL) throws {
        let каталог = документы.appending(path: "Архив-вычисления", directoryHint: .isDirectory)
        switch режим {
        case .запись:
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
            let сегмент = try Сегмент(кореньДанных: каталог, запись: true)
            let определение = try РесурсыОпределений.прочитать("UTF-8-в-UTF-32LE")
            let вход = Array("Aё🙂".utf8)
            let наблюдение = try ПрофильВычисленияFUMA.выполнить(определение: определение, вход: вход)
            let запись = Запись(определение: определение, вход: Data(вход), наблюдение: try каноническиеДанные(наблюдение))
            _ = try сегмент.добавить(.init(идентификатор: имя, тип: "вычисление-FUMA"),
                данные: каноническиеДанные(запись))
        case .повтор:
            break
        case .автономно:
            try проверитьЗапретСети()
        case .возврат:
            let возврат = документы.appending(path: "Архив-возврата", directoryHint: .isDirectory)
            let отчёт = try проверитьОбмен(возврат)
            try каноническиеДанные(отчёт).write(to: документы.appending(path: "runtime-archive-возврат.json"),
                options: .atomic)
            return
        case .отказ:
            let операции = ФайловыеОперации(запись: { _, _ in throw Отказ.запись },
                синхронизация: ФайловыеОперации.системные.синхронизация)
            let сегмент = try Сегмент(кореньДанных: каталог, запись: true, создать: false, операции: операции)
            let прежняя = try сегмент.извлечь(имя)
            do {
                _ = try сегмент.добавить(.init(идентификатор: имяПродолжения, тип: "вычисление-FUMA"),
                    данные: прежняя)
                throw Отказ.несовпадение
            } catch Отказ.запись {
                // Проверяем закрытый архив после освобождения замка писателя.
            }
        }

        let сегмент = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
        let (_, результат) = try сверить(имя, в: сегмент, ожидается: байтыUTF32LE)
        let граница = try сегмент.границаПодтверждённогоПрефикса()
        guard граница.записей == 1 else { throw Отказ.несовпадение }
        let отчёт = Отчёт(режим: режим.rawValue, pid: ProcessInfo.processInfo.processIdentifier,
            записей: граница.записей, хэшЦепочки: граница.хэшЦепочки, результат: результат,
            сетьЗапрещена: режим == .автономно)
        let путь = документы.appending(path: "runtime-archive-\(режим.rawValue).json")
        try каноническиеДанные(отчёт).write(to: путь, options: .atomic)
    }

    static func продолжитьОбмен(_ каталог: URL) throws -> ОтчётОбмена {
        do {
            let сегмент = try Сегмент(кореньДанных: каталог, запись: true, создать: false)
            guard try сегмент.границаПодтверждённогоПрефикса().записей == 1
            else { throw Отказ.несовпадение }
            let (исходная, _) = try сверить(имя, в: сегмент, ожидается: байтыUTF32LE)
            let вход = Array("Aё🙂\r\nE\u{301}".utf8)
            let наблюдение = try ПрофильВычисленияFUMA.выполнить(определение: исходная.определение, вход: вход)
            guard case .байты(let результат) = наблюдение.результат, результат == байтыПродолжения
            else { throw Отказ.несовпадение }
            do {
                _ = try ПрофильВычисленияFUMA.выполнить(определение: исходная.определение, вход: [0xED, 0xA0, 0x80])
                throw Отказ.несовпадение
            } catch is ОшибкаИсполнения {
                // Суррогат в UTF-8 отвергается до записи.
            }
            let запись = Запись(определение: исходная.определение, вход: Data(вход),
                наблюдение: try каноническиеДанные(наблюдение))
            _ = try сегмент.добавить(.init(идентификатор: имяПродолжения, тип: "вычисление-FUMA"),
                данные: каноническиеДанные(запись))
        }
        return try проверитьОбмен(каталог)
    }

    private static func проверитьОбмен(_ каталог: URL) throws -> ОтчётОбмена {
        let сегмент = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
        let (исходная, первый) = try сверить(имя, в: сегмент, ожидается: байтыUTF32LE)
        let (новая, второй) = try сверить(имяПродолжения, в: сегмент, ожидается: байтыПродолжения)
        let граница = try сегмент.границаПодтверждённогоПрефикса()
        guard граница.записей == 2, исходная.определение == новая.определение
        else { throw Отказ.несовпадение }
        return .init(pid: ProcessInfo.processInfo.processIdentifier, записей: граница.записей,
            хэшЦепочки: граница.хэшЦепочки, исходныйРезультат: первый, новыйРезультат: второй)
    }

    private static func сверить(_ идентификатор: String, в сегмент: Сегмент, ожидается: [UInt8])
        throws -> (Запись, [UInt8]) {
        let запись = try JSONDecoder().decode(Запись.self, from: сегмент.извлечь(идентификатор))
        let наблюдение = try ПрофильВычисленияFUMA.выполнить(
            определение: запись.определение, вход: Array(запись.вход))
        guard try каноническиеДанные(наблюдение) == запись.наблюдение,
              case .байты(let результат) = наблюдение.результат, результат == ожидается
        else { throw Отказ.несовпадение }
        return (запись, результат)
    }

    private static func проверитьЗапретСети() throws {
        let дескриптор = socket(AF_INET, SOCK_STREAM, 0)
        if дескриптор < 0 {
            guard errno == EPERM || errno == EACCES else { throw Отказ.сетьДоступна }
            return
        }
        defer { close(дескриптор) }
        var адрес = sockaddr_in()
        адрес.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        адрес.sin_family = sa_family_t(AF_INET)
        адрес.sin_port = UInt16(1).bigEndian
        адрес.sin_addr.s_addr = UInt32(INADDR_LOOPBACK).bigEndian
        let результат = withUnsafePointer(to: &адрес) { указатель in
            указатель.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                connect(дескриптор, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard результат == -1, errno == EPERM || errno == EACCES else { throw Отказ.сетьДоступна }
    }
}
