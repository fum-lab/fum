import Foundation

/// Закреплённое определение и данные, владеющие семантикой границ редактора.
public struct ПрофильГрафемFUMA: Sendable {
    public struct Ресурсы: Codable, Equatable, Sendable {
        public let граф, таблицы: Data
        public let поискUnicode: ПоискUnicodeFUMA.Ресурсы?

        public init(граф: Data, таблицы: Data, поискUnicode: ПоискUnicodeFUMA.Ресурсы? = .изПриложения()) {
            self.граф = граф
            self.таблицы = таблицы
            self.поискUnicode = поискUnicode
        }
    }

    private enum Отказ: Error {
        case отпечаток(String), размерВхода, таблицы, результатГрафа, граф(String)
    }

    private struct ОтказГрафа: Decodable { let отказ: String }

    public struct Идентичность: Codable, Equatable, Sendable {
        public let версия, sha256Таблиц, sha256Графа: String

        init(поток: Bool) {
            версия = "17.0.0"
            sha256Таблиц = "3c14158fd0bf83e5aea17982f5065461f805591cd8f3badd2948ae445595158e"
            sha256Графа = поток
                ? "abeb4f6990a11a3a5fbf714c1d9dbf1bdb292a0f050fd921f156a3f942ca7ba7"
                : "db60316c18a6bb34e11cc028a9bab684ccbfa6f699c331f358a453a0133634ef"
        }
    }

    public struct Границы: Codable, Equatable, Sendable {
        public let границы, байты: [Int]

        enum CodingKeys: String, CodingKey {
            case границы
            case байты = "границы-utf8"
        }
    }

    public let идентичность: Идентичность
    public let ресурсы: Ресурсы
    public let поток: Bool
    private let граф: ОпределениеОператора
    private let таблицы: Страницы
    private let кэш = Кэш()

    private struct Блок: Sendable {
        let конец: Int
        let состояние: Data
        let границы: Границы
    }

    private struct Расчёт: Sendable {
        let скаляры: [Int]
        let блоки: [Блок]
        let границы: Границы
    }

    private struct ПовторноИспользуемыйПрефикс {
        let расчёт: Расчёт
        let совпало: Int
        let блоков: Int

        var конец: Int { блоков > 0 ? расчёт.блоки[блоков - 1].конец : 0 }
    }

    private final class Кэш: @unchecked Sendable {
        private let замок = NSLock()
        private var записи: [Расчёт] = []

        func выполнить(_ скаляры: [Int], поток: Bool,
                       расчёт: (ПовторноИспользуемыйПрефикс?) throws -> Расчёт) throws -> Границы {
            try замок.withLock {
                if let совпадение = записи.firstIndex(where: { $0.скаляры == скаляры }) {
                    let сохранённый = записи.remove(at: совпадение)
                    записи.insert(сохранённый, at: 0)
                    return сохранённый.границы
                }
                var лучший: ПовторноИспользуемыйПрефикс?
                if поток {
                    for запись in записи {
                        let совпало = zip(скаляры, запись.скаляры).prefix { $0 == $1 }.count
                        let блоков = запись.блоки.prefix { $0.конец <= совпало && $0.конец < скаляры.count }.count
                        let кандидат = ПовторноИспользуемыйПрефикс(расчёт: запись, совпало: совпало, блоков: блоков)
                        if let лучший, (лучший.конец, лучший.совпало) >= (кандидат.конец, совпало) { continue }
                        лучший = кандидат
                    }
                }
                let новый = try расчёт(лучший)
                записи.insert(новый, at: 0)
                if записи.count > 2 { записи.removeLast() }
                return новый.границы
            }
        }
    }


    public init(ресурсы: Ресурсы, поток: Bool = true) throws {
        let идентичность = Идентичность(поток: поток)
        func проверить(_ данные: Data, _ отпечаток: String, _ имя: String) throws {
            guard данные.count <= 256 * 1024 else { throw Отказ.размерВхода }
            let sha256 = байтыSHA256(данные).map { String(format: "%02x", $0) }.joined()
            guard sha256 == отпечаток else { throw Отказ.отпечаток(имя) }
        }
        try проверить(ресурсы.граф, идентичность.sha256Графа, поток ? "поток-графем.json" : "графемы.json")
        try проверить(ресурсы.таблицы, идентичность.sha256Таблиц, "таблицы.json")
        self.идентичность = идентичность
        self.ресурсы = ресурсы
        self.поток = поток
        граф = try .разобрать(ресурсы.граф)
        таблицы = try Self.страницы(ресурсы.таблицы, версия: идентичность.версия)
    }

    public func границы(_ текст: String) throws -> Границы {
        let скаляры = текст.unicodeScalars.map { Int($0.value) }
        let границы = try кэш.выполнить(скаляры, поток: поток) { предыдущий in
            try Self.сегментировать(скаляры, граф: граф, версия: идентичность.версия,
                таблицы: таблицы, поток: поток, предыдущий: предыдущий)
        }
        guard границы.границы.count == границы.байты.count, границы.байты.first == 0,
              границы.границы.first == 0, границы.границы.last == скаляры.count,
              границы.байты.last == текст.utf8.count else { throw Отказ.результатГрафа }
        return границы
    }

    private typealias Страницы = [String: [String: [[Int]]]]

    private static func сегментировать(_ скаляры: [Int], граф: ОпределениеОператора,
        версия: String, таблицы: Страницы, поток: Bool, предыдущий: ПовторноИспользуемыйПрефикс?) throws -> Расчёт {
        let декодировщик = JSONDecoder()
        var начало = 0
        var состояние: Any = NSNull()
        var скалярные: [Int] = []
        var байтовые: [Int] = []
        var блоки: [Блок] = []
        var размерБлока = 64
        if let предыдущий {
            // При правке хвоста повторно рассчитываем меньше скаляров между сохранёнными состояниями.
            if предыдущий.совпало > 0, max(скаляры.count, предыдущий.расчёт.скаляры.count) - предыдущий.совпало <= 16 {
                размерБлока = 16
            }
            блоки = Array(предыдущий.расчёт.блоки.prefix(предыдущий.блоков))
            if let последний = блоки.last {
                начало = последний.конец
                состояние = try JSONSerialization.jsonObject(with: последний.состояние)
                скалярные = блоки.flatMap(\.границы.границы)
                байтовые = блоки.flatMap(\.границы.байты)
            }
        }
        repeat {
            let конец = поток ? min(начало + размерБлока, скаляры.count) : скаляры.count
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
                if конец < скаляры.count {
                    блоки.append(.init(конец: конец,
                        состояние: try JSONSerialization.data(withJSONObject: продолжение, options: [.sortedKeys]),
                        границы: границы))
                }
            }
            начало = конец
        } while начало < скаляры.count
        return .init(скаляры: скаляры, блоки: блоки, границы: .init(границы: скалярные, байты: байтовые))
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
