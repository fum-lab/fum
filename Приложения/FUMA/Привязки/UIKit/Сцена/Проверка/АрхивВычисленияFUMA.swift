import Foundation
import FUMStructuringOperatorMemory
import КонтейнерНаблюдений

enum АрхивВычисленияFUMA {
    enum Режим: String { case запись, повтор, отказ }
    enum Отказ: Error { case запись, несовпадение }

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
            записей: граница.записей, хэшЦепочки: граница.хэшЦепочки, результат: результат)
        let путь = документы.appending(path: "runtime-archive-\(режим.rawValue).json")
        try каноническиеДанные(отчёт).write(to: путь, options: .atomic)
    }
}
