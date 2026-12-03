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
            try вывести(ЖурналСобытийСцены.прочитать(каталог: каталог, событие: uuid), код: 0)
        } catch {
            сообщить("История сцены недоступна: \(error)", код: 1)
        }
    }

    static func сверить(_ параметры: [String]) async -> Never {
        guard параметры.count == 3, let каталог = каталог(параметры[1]), let uuid = UUID(uuidString: параметры[2])
        else { сообщить("Ожидаются --сверить-событие-сцены, абсолютный каталог и UUID.", код: 2) }
        do {
            let результат = try await ЖурналСобытийСцены.сверить(каталог: каталог, событие: uuid)
            try вывести(результат.данные, код: результат.код)
        } catch {
            сообщить("Сверка события недоступна: \(error)", код: 1)
        }
    }

    static func снимок(_ параметры: [String]) -> Never {
        guard параметры.count == 3, let каталог = каталог(параметры[1]), let uuid = UUID(uuidString: параметры[2])
        else { сообщить("Ожидаются --снимок-кадра-сцены, абсолютный каталог и UUID.", код: 2) }
        do {
            try вывести(ЖурналСобытийСцены.снимокКадра(каталог: каталог, событие: uuid), код: 0)
        } catch {
            сообщить("Снимок кадра недоступен: \(error)", код: 1)
        }
    }

    static func версииКадров(_ параметры: [String]) -> Never {
        guard параметры.count == 3, let каталог = каталог(параметры[1]), let серия = UUID(uuidString: параметры[2])
        else { сообщить("Ожидаются --версии-кадра-сцены, абсолютный каталог и UUID серии.", код: 2) }
        do {
            try вывести(ЖурналСобытийСцены.версииКадров(каталог: каталог, серия: серия), код: 0)
        } catch {
            сообщить("Версии кадра недоступны: \(error)", код: 1)
        }
    }

    static func обработчик(_ параметры: [String]) -> Never {
        guard (3...4).contains(параметры.count), let каталог = каталог(параметры[1]),
              параметры[2].hasPrefix("@"), (2...129).contains(параметры[2].utf8.count)
        else { сообщить("Ожидаются --обработчики-сцены, абсолютный каталог, @элемент и необязательный UUID.", код: 2) }
        let версия = параметры.count == 4 ? UUID(uuidString: параметры[3]) : nil
        guard параметры.count == 3 || версия != nil else { сообщить("Неверный UUID редакции.", код: 2) }
        do {
            try вывести(ЖурналСобытийСцены.историяОбработчика(каталог: каталог,
                элемент: String(параметры[2].dropFirst()), версия: версия), код: 0)
        } catch {
            сообщить("История обработчика недоступна: \(error)", код: 1)
        }
    }

    private static func вывести(_ данные: Data, код: Int32) throws -> Never {
        var строка = данные
        строка.append(0x0A)
        try FileHandle.standardOutput.write(contentsOf: строка)
        exit(код)
    }

    static func сообщить(_ причина: String, код: Int32) -> Never {
        FileHandle.standardError.write(Data((причина + "\n").utf8))
        exit(код)
    }
}
#endif
