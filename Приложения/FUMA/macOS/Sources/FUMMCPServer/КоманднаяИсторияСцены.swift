#if SWIFT_PACKAGE
import Foundation
import ИсполнениеОператора

@MainActor enum КоманднаяИсторияСцены {
    static func каталог(_ путь: String) -> URL? {
        guard путь.hasPrefix("/"), !путь.utf8.contains(0), !путь.split(separator: "/").contains("..") else { return nil }
        return URL(fileURLWithPath: путь, isDirectory: true)
    }

    static func прочитать(_ параметры: [String]) -> Never {
        guard (2...3).contains(параметры.count), let каталог = каталог(параметры[1]) else {
            сообщить("Ожидаются --история-сцены, абсолютный каталог и необязательный UUID.", код: 2)
        }
        let uuid = параметры.count == 3 ? UUID(uuidString: параметры[2]) : nil
        guard параметры.count == 2 || uuid != nil else { сообщить("Неверный UUID события.", код: 2) }
        do {
            var данные = try ЖурналСобытийСцены.прочитать(каталог: каталог, событие: uuid)
            данные.append(0x0A)
            try FileHandle.standardOutput.write(contentsOf: данные)
            exit(0)
        } catch {
            сообщить("История сцены недоступна: \(error)", код: 1)
        }
    }

    static func сообщить(_ причина: String, код: Int32) -> Never {
        FileHandle.standardError.write(Data((причина + "\n").utf8))
        exit(код)
    }
}
#endif
