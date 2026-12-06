import CryptoKit
import Foundation
import FUMStructuringOperatorMemory
import ИсторияВерсий

/// Адресная проверка сегментации редактора. История имеет отдельный профиль.
enum ОграниченныйЛистUnicode {
    enum Команда: String {
        case создать = "--создать-ограниченный-лист-unicode"
        case прочитать = "--прочитать-ограниченный-лист-unicode"
    }

    private enum Отказ: Error {
        case аргументы, размерВхода, отпечаток(String), таблицы, результатГрафа, граф(String)
        case выборка, профиль
    }

    private struct Профиль: Codable, Equatable {
        let версия, sha256Таблиц, sha256Графа: String

        static let принятый = Self(версия: "17.0.0",
            sha256Таблиц: "3c14158fd0bf83e5aea17982f5065461f805591cd8f3badd2948ae445595158e",
            sha256Графа: "db60316c18a6bb34e11cc028a9bab684ccbfa6f699c331f358a453a0133634ef")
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

    private static let профильИстории = "ограниченный-лист-unicode.1"

    static func выполнить(_ команда: Команда, аргументы: [String]) throws -> Data {
        guard аргументы.count == (команда == .создать ? 3 : 2),
              аргументы.allSatisfy({ $0.hasPrefix("/") }) else { throw Отказ.аргументы }
        let корень = URL(filePath: аргументы[0], directoryHint: .isDirectory)
        let каталог = URL(filePath: аргументы[1], directoryHint: .isDirectory)
        let пакеты = корень.appending(path: "fuma/packages")
        let история = try ОпределениеОператора.разобрать(
            прочитать(пакеты.appending(path: "история-версий/переход.json"), предел: 65_536))
        let unicode = пакеты.appending(path: "правила-unicode")
        let профиль = Профиль.принятый
        let граф = try ОпределениеОператора.разобрать(проверить(
            unicode.appending(path: "графемы.json"), sha256: профиль.sha256Графа))
        let таблицы = try проверить(unicode.appending(path: "таблицы.json"), sha256: профиль.sha256Таблиц)

        func вычислить(_ вход: Вход) throws -> Снимок {
            let скаляры = вход.текст.unicodeScalars.map { Int($0.value) }
            let запрос = try JSONSerialization.data(withJSONObject: [
                "версия": профиль.версия, "скаляры": скаляры,
                "страницы": try страницы(таблицы, версия: профиль.версия, скаляры: скаляры),
            ], options: [.sortedKeys])
            let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: запрос, as: UTF8.self)))
            guard case .текст(let json) = ответ.результат else { throw Отказ.результатГрафа }
            let данные = Data(json.utf8)
            let декодировщик = JSONDecoder()
            if let отказ = try? декодировщик.decode(ОтказГрафа.self, from: данные) {
                throw Отказ.граф(отказ.отказ)
            }
            let границы = try декодировщик.decode(Границы.self, from: данные)
            guard границы.границы.count == границы.байты.count, границы.байты.first == 0,
                  границы.байты.last == вход.текст.utf8.count else { throw Отказ.результатГрафа }
            guard 0 <= вход.начало, вход.начало <= вход.конец,
                  границы.байты.indices.contains(вход.конец) else { throw Отказ.выборка }
            return .init(профиль: профиль, состояние: вход, границы: границы,
                началоБайт: границы.байты[вход.начало], конецБайт: границы.байты[вход.конец])
        }

        let снимок: Снимок
        switch команда {
        case .создать:
            let байты = try прочитать(URL(filePath: аргументы[2]), предел: 4096)
            снимок = try вычислить(JSONDecoder().decode(Вход.self, from: байты))
            // Создание каталога атомарно отклоняет уже существующую историю.
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
            _ = try ХранилищеВерсийFUMA(программа: история, основание: снимок,
                профиль: профильИстории, каталог: каталог)
        case .прочитать:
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

    // Числа классов совпадают с контрактом классы-графем.mjs принятого графа.
    private static func страницы(_ данные: Data, версия: String, скаляры: [Int]) throws -> [String: [String: [[Int]]]] {
        guard let выпуск = try JSONSerialization.jsonObject(with: данные) as? [String: Any],
              выпуск["ucd"] as? String == версия, let интервалы = выпуск["ranges"] as? [String: [[Any]]]
        else { throw Отказ.таблицы }
        let классы = [
            "GCB": ["Other", "CR", "LF", "Control", "L", "V", "LV", "LVT", "T", "Extend", "ZWJ",
                    "SpacingMark", "Prepend", "Regional_Indicator"],
            "InCB": ["None", "Consonant", "Extend", "Linker"],
        ]
        let номера = Set(скаляры.map { $0 / 256 })
        var страницы = Dictionary(uniqueKeysWithValues: номера.map { (String($0), ["GCB": [[Int]](), "InCB": [], "ExtPict": []]) })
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
                for страница in номера where (от / 256...до / 256).contains(страница) {
                    страницы[String(страница), default: [:]][имя, default: []].append([от, до, значение])
                }
            }
        }
        return страницы
    }
}
