import Foundation
import FUMStructuringOperatorMemory
import ИсторияВерсий

/// Адресная проверка сегментации редактора. История имеет отдельный профиль.
enum ОграниченныйЛистUnicode {
    enum Команда: String {
        case создать = "--создать-ограниченный-лист-unicode"
        case прочитать = "--прочитать-ограниченный-лист-unicode"
        case создатьПоток = "--создать-потоковый-лист-unicode"
        case прочитатьПоток = "--прочитать-потоковый-лист-unicode"

        var создание: Bool { self == .создать || self == .создатьПоток }
        var поток: Bool { self == .создатьПоток || self == .прочитатьПоток }
    }

    private enum Отказ: Error {
        case аргументы, размерВхода
        case выборка, профиль, исчезнувшаяГраница(Int)
    }

    private struct АдресныйВход: Decodable {
        enum Координаты: String, Decodable { case utf8, графемы }
        let координаты: Координаты
        let состояние: Вход

        init(from decoder: Decoder) throws {
            enum Поле: String, CodingKey { case координаты }
            координаты = try decoder.container(keyedBy: Поле.self).decode(Координаты.self, forKey: .координаты)
            состояние = try Вход(from: decoder)
        }
    }

    private struct Вход: Codable, Equatable {
        let лист: UUID
        let текст: String
        let начало, конец: Int
    }

    private struct Снимок: Codable, Equatable {
        let профиль: ПрофильГрафемFUMA.Идентичность
        let состояние: Вход
        let границы: ПрофильГрафемFUMA.Границы
        let началоБайт, конецБайт: Int
    }

    static func выполнить(_ команда: Команда, аргументы: [String]) throws -> Data {
        guard аргументы.count == (команда.создание ? 3 : 2),
              аргументы.allSatisfy({ $0.hasPrefix("/") }) else { throw Отказ.аргументы }
        let корень = URL(filePath: аргументы[0], directoryHint: .isDirectory)
        let каталог = URL(filePath: аргументы[1], directoryHint: .isDirectory)
        let пакеты = корень.appending(path: "fuma/packages")
        let история = try ОпределениеОператора.разобрать(
            прочитать(пакеты.appending(path: "история-версий/переход.json"), предел: 65_536))
        let unicode = пакеты.appending(path: "правила-unicode")
        let профильИстории = команда.поток ? "потоковый-лист-unicode.1" : "ограниченный-лист-unicode.1"
        let имяГрафа = команда.поток ? "поток-графем.json" : "графемы.json"
        let профиль = try ПрофильГрафемFUMA(ресурсы: .init(
            граф: прочитать(unicode.appending(path: имяГрафа), предел: 256 * 1024),
            таблицы: прочитать(unicode.appending(path: "таблицы.json"), предел: 256 * 1024)),
            поток: команда.поток)
        let декодировщик = JSONDecoder()

        func вычислить(_ вход: Вход, координаты: АдресныйВход.Координаты = .графемы) throws -> Снимок {
            let границы = try профиль.границы(вход.текст)
            guard 0 <= вход.начало, вход.начало <= вход.конец else { throw Отказ.выборка }

            func индекс(_ позиция: Int) throws -> Int {
                if координаты == .графемы {
                    guard границы.байты.indices.contains(позиция) else { throw Отказ.выборка }
                    return позиция
                }
                guard позиция <= вход.текст.utf8.count else { throw Отказ.выборка }
                guard let индекс = границы.байты.firstIndex(of: позиция)
                else { throw Отказ.исчезнувшаяГраница(позиция) }
                return индекс
            }

            let начало = try индекс(вход.начало)
            let конец = try индекс(вход.конец)
            let состояние = Вход(лист: вход.лист, текст: вход.текст, начало: начало, конец: конец)
            return .init(профиль: профиль.идентичность, состояние: состояние, границы: границы,
                началоБайт: границы.байты[начало], конецБайт: границы.байты[конец])
        }

        let снимок: Снимок
        if команда.создание {
            let предел = команда.поток ? 65_536 : 4096
            let байты = try прочитать(URL(filePath: аргументы[2]), предел: предел)
            if команда.поток {
                let ввод = try декодировщик.decode(АдресныйВход.self, from: байты)
                снимок = try вычислить(ввод.состояние, координаты: ввод.координаты)
            } else {
                снимок = try вычислить(декодировщик.decode(Вход.self, from: байты))
            }
            // Создание каталога атомарно отклоняет уже существующую историю.
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
            _ = try ХранилищеВерсийFUMA(программа: история, основание: снимок,
                профиль: профильИстории, каталог: каталог)
        } else {
            let пустой = Вход(лист: UUID(), текст: "", начало: 0, конец: 0)
            let архив = try ХранилищеВерсийFUMA(программа: история, основание: вычислить(пустой),
                профиль: профильИстории, каталог: каталог, толькоЧтение: true)
            снимок = архив.снимок
            guard снимок.профиль == профиль.идентичность, try вычислить(снимок.состояние) == снимок else { throw Отказ.профиль }
        }
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try кодировщик.encode(снимок) + Data([10])
    }

    private static func прочитать(_ адрес: URL, предел: Int) throws -> Data {
        let файл = try FileHandle(forReadingFrom: адрес)
        defer { try? файл.close() }
        guard let данные = try файл.read(upToCount: предел + 1), данные.count <= предел
        else { throw Отказ.размерВхода }
        return данные
    }
}
