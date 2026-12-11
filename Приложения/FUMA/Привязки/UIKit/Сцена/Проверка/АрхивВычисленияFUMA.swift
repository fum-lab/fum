import Darwin
import Foundation
import FUMStructuringOperatorMemory
import КонтейнерНаблюдений

enum АрхивВычисленияFUMA {
    enum Режим: String { case запись, повтор, отказ, автономно }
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

    private static let имя = "ios-utf32le-v1"
    private static let байтыUTF32LE: [UInt8] = [65, 0, 0, 0, 81, 4, 0, 0, 66, 246, 1, 0]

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
        case .отказ:
            let операции = ФайловыеОперации(запись: { _, _ in throw Отказ.запись },
                синхронизация: ФайловыеОперации.системные.синхронизация)
            let сегмент = try Сегмент(кореньДанных: каталог, запись: true, создать: false, операции: операции)
            let прежняя = try сегмент.извлечь(имя)
            do {
                _ = try сегмент.добавить(.init(идентификатор: "ios-utf32le-v2", тип: "вычисление-FUMA"),
                    данные: прежняя)
                throw Отказ.несовпадение
            } catch Отказ.запись {
                // Проверяем закрытый архив после освобождения замка писателя.
            }
        }

        let сегмент = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
        let запись = try JSONDecoder().decode(Запись.self, from: сегмент.извлечь(имя))
        let наблюдение = try ПрофильВычисленияFUMA.выполнить(определение: запись.определение, вход: Array(запись.вход))
        let граница = try сегмент.границаПодтверждённогоПрефикса()
        guard try каноническиеДанные(наблюдение) == запись.наблюдение,
              case .байты(let результат) = наблюдение.результат,
              результат == байтыUTF32LE, граница.записей == 1
        else { throw Отказ.несовпадение }
        let отчёт = Отчёт(режим: режим.rawValue, pid: ProcessInfo.processInfo.processIdentifier,
            записей: граница.записей, хэшЦепочки: граница.хэшЦепочки, результат: результат,
            сетьЗапрещена: режим == .автономно)
        let путь = документы.appending(path: "runtime-archive-\(режим.rawValue).json")
        try каноническиеДанные(отчёт).write(to: путь, options: .atomic)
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
