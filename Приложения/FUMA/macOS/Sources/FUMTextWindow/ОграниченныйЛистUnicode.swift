import CryptoKit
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
        case аргументы, размерВхода, отпечаток(String), таблицы, результатГрафа, граф(String)
        case выборка, профиль, исчезнувшаяГраница(Int)
    }

    private struct Профиль: Codable, Equatable {
        let версия, sha256Таблиц, sha256Графа: String

        init(поток: Bool) {
            версия = "17.0.0"
            sha256Таблиц = "3c14158fd0bf83e5aea17982f5065461f805591cd8f3badd2948ae445595158e"
            sha256Графа = поток
                ? "abeb4f6990a11a3a5fbf714c1d9dbf1bdb292a0f050fd921f156a3f942ca7ba7"
                : "db60316c18a6bb34e11cc028a9bab684ccbfa6f699c331f358a453a0133634ef"
        }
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

    private struct Границы: Codable, Equatable {
        let границы, байты: [Int]

        enum CodingKeys: String, CodingKey {
            case границы
            case байты = "границы-utf8"
        }
    }

    private struct Снимок: Codable, Equatable {
        let профиль: Профиль
        let состояние: Вход
        let границы: Границы
        let началоБайт, конецБайт: Int
    }

    private struct ОтказГрафа: Decodable {
        let отказ: String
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
        let профиль = Профиль(поток: команда.поток)
        let профильИстории = команда.поток ? "потоковый-лист-unicode.1" : "ограниченный-лист-unicode.1"
        let имяГрафа = команда.поток ? "поток-графем.json" : "графемы.json"
        let граф = try ОпределениеОператора.разобрать(проверить(
            unicode.appending(path: имяГрафа), sha256: профиль.sha256Графа))
        let таблицы = try страницы(проверить(unicode.appending(path: "таблицы.json"),
            sha256: профиль.sha256Таблиц), версия: профиль.версия)
        let декодировщик = JSONDecoder()

        func вычислить(_ вход: Вход, координаты: АдресныйВход.Координаты = .графемы) throws -> Снимок {
            let скаляры = вход.текст.unicodeScalars.map { Int($0.value) }
            let границы = try сегментировать(скаляры, граф: граф, версия: профиль.версия,
                таблицы: таблицы, поток: команда.поток)
            guard границы.границы.count == границы.байты.count, границы.байты.first == 0,
                  границы.границы.first == 0, границы.границы.last == скаляры.count,
                  границы.байты.last == вход.текст.utf8.count else { throw Отказ.результатГрафа }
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
            return .init(профиль: профиль, состояние: состояние, границы: границы,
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
            guard снимок.профиль == профиль, try вычислить(снимок.состояние) == снимок else { throw Отказ.профиль }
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

    private static func проверить(_ адрес: URL, sha256: String) throws -> Data {
        let данные = try прочитать(адрес, предел: 256 * 1024)
        let отпечаток = SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
        guard отпечаток == sha256 else { throw Отказ.отпечаток(адрес.lastPathComponent) }
        return данные
    }

    private typealias Страницы = [String: [String: [[Int]]]]

    private static func сегментировать(_ скаляры: [Int], граф: ОпределениеОператора,
        версия: String, таблицы: Страницы, поток: Bool) throws -> Границы {
        let декодировщик = JSONDecoder()
        var начало = 0
        var состояние: Any = NSNull()
        var скалярные: [Int] = []
        var байтовые: [Int] = []
        repeat {
            let конец = поток ? min(начало + 64, скаляры.count) : скаляры.count
            let блок = скаляры[начало..<конец]
            let номера = Set(блок.map { String($0 / 256) })
            let пустаяСтраница = ["GCB": [[Int]](), "InCB": [], "ExtPict": []]
            let страницыБлока = Dictionary(uniqueKeysWithValues:
                номера.map { ($0, таблицы[$0] ?? пустаяСтраница) })
            var поля: [String: Any] = ["версия": версия, "скаляры": Array(блок), "страницы": страницыБлока]
            if поток {
                поля["состояние"] = состояние
                поля["конец"] = конец == скаляры.count
            }
            let запрос = try JSONSerialization.data(withJSONObject: поля, options: [.sortedKeys])
            let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: запрос, as: UTF8.self)))
            guard case .текст(let json) = ответ.результат else { throw Отказ.результатГрафа }
            let данные = Data(json.utf8)
            if let отказ = try? декодировщик.decode(ОтказГрафа.self, from: данные) {
                throw Отказ.граф(отказ.отказ)
            }
            let границы = try декодировщик.decode(Границы.self, from: данные)
            скалярные.append(contentsOf: границы.границы)
            байтовые.append(contentsOf: границы.байты)
            if поток {
                guard let поля = try JSONSerialization.jsonObject(with: данные) as? [String: Any],
                      let продолжение = поля["состояние"] as? [String: Any]
                else { throw Отказ.результатГрафа }
                состояние = продолжение
            }
            начало = конец
        } while начало < скаляры.count
        return .init(границы: скалярные, байты: байтовые)
    }

    // Числа классов совпадают с контрактом классы-графем.mjs принятого графа.
    private static func страницы(_ данные: Data, версия: String) throws -> Страницы {
        guard let выпуск = try JSONSerialization.jsonObject(with: данные) as? [String: Any],
              выпуск["ucd"] as? String == версия, let интервалы = выпуск["ranges"] as? [String: [[Any]]]
        else { throw Отказ.таблицы }
        let классы = [
            "GCB": ["Other", "CR", "LF", "Control", "L", "V", "LV", "LVT", "T", "Extend", "ZWJ",
                    "SpacingMark", "Prepend", "Regional_Indicator"],
            "InCB": ["None", "Consonant", "Extend", "Linker"],
        ]
        let пустаяСтраница = ["GCB": [[Int]](), "InCB": [], "ExtPict": []]
        var страницы: Страницы = [:]
        for имя in ["GCB", "InCB", "ExtPict"] {
            guard let таблица = интервалы[имя] else { throw Отказ.таблицы }
            for интервал in таблица {
                guard интервал.count == 3, let от = интервал[0] as? Int, let до = интервал[1] as? Int,
                      от <= до else { throw Отказ.таблицы }
                let значение: Int?
                if let имена = классы[имя], let имяКласса = интервал[2] as? String {
                    значение = имена.firstIndex(of: имяКласса)
                } else {
                    значение = имя == "ExtPict" ? интервал[2] as? Int : nil
                }
                guard let значение else { throw Отказ.таблицы }
                for страница in от / 256...до / 256 {
                    страницы[String(страница), default: пустаяСтраница][имя, default: []].append([от, до, значение])
                }
            }
        }
        return страницы
    }
}
