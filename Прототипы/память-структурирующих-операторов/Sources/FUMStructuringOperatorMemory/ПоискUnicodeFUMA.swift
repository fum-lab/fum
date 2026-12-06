import CryptoKit
import Foundation

/// Поиск сравнивает NFC-ключи целых графем. Адрес относится к исходному UTF-8.
public struct ПоискUnicodeFUMA: Sendable {
    public struct Ресурсы: Codable, Equatable, Sendable {
        public let раскрытия, нормализация: Data
        public let схема: String

        public init(раскрытия: Data, нормализация: Data) {
            схема = "поиск-nfc-расширенные-графемы.1"
            self.раскрытия = раскрытия
            self.нормализация = нормализация
        }

        public static func изПриложения() -> Self? {
            guard let каталог = Bundle.main.resourceURL?
                .appendingPathComponent("fuma/packages/правила-unicode"),
                  let раскрытия = try? Data(contentsOf: каталог.appendingPathComponent("раскрытия.json")),
                  let нормализация = try? Data(contentsOf: каталог.appendingPathComponent("поток-нормализации.json"))
            else { return nil }
            return .init(раскрытия: раскрытия, нормализация: нормализация)
        }
    }

    public struct Совпадение: Codable, Equatable, Sendable {
        public let графемы, байты: Range<Int>
    }

    private struct Разложение: Decodable, Sendable {
        let код: Int
        let метка: String?
        let цели: [Int]

        init(from decoder: any Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            код = try поля.decode(Int.self)
            метка = try поля.decodeNil() ? nil : поля.decode(String.self)
            цели = try поля.decode([Int].self)
        }
    }

    private struct Выпуск: Decodable {
        let ucd: String
        let decomposition: [Разложение]
        let composition: [[Int]]
        let ranges: Интервалы
        struct Интервалы: Decodable { let CCC: [[Int]] }
    }

    private struct СтрокаРаскрытия: Encodable {
        let код: Int
        let метка: String?
        let цели: [Int]
        let раскрытия: [String: [[Int]]]

        func encode(to encoder: any Encoder) throws {
            var поля = encoder.container(keyedBy: CodingKeys.self)
            try поля.encode(код, forKey: .код)
            try поля.encode(метка, forKey: .метка)
            try поля.encode(цели, forKey: .цели)
            try поля.encode(раскрытия, forKey: .раскрытия)
        }

        private enum CodingKeys: String, CodingKey { case код, метка, цели, раскрытия }
    }

    private struct ЗапросРаскрытия: Encodable { let строки: [СтрокаРаскрытия] }
    private struct ОтветРаскрытия: Decodable { let формы: [[Int]] }

    private let графемы: ПрофильГрафемFUMA
    private let раскрытия, нормализация: ОпределениеОператора
    private let разложения: [Int: Разложение]
    private let страницы: [String: [[Int]]]
    private let пары: [Int: [String: Int]]

    static func проверенныеРесурсы(_ графемы: ПрофильГрафемFUMA) throws -> Ресурсы {
        guard let ресурсы = графемы.ресурсы.поискUnicode,
              ресурсы.схема == "поиск-nfc-расширенные-графемы.1" else {
            throw ОшибкаИсполнения("профиль-поиска", "Нет закреплённых ресурсов NFC для профиля графем")
        }
        let отпечатки: [(Data, String)] = [
            (ресурсы.раскрытия, "6b601d2fae0ffe56ab308d3bf53385aaeb5cc7a7230498120491828462ee4e22"),
            (ресурсы.нормализация, "b8dc12b0bfb119b965ad494e33c2528dfbc45304b7d26fad7161e105f69beca1"),
        ]
        for (данные, ожидаемый) in отпечатки {
            let отпечаток = SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
            guard отпечаток == ожидаемый else {
                throw ОшибкаИсполнения("профиль-поиска", "Отпечаток определения NFC не совпал")
            }
        }
        return ресурсы
    }

    public init(графемы: ПрофильГрафемFUMA) throws {
        let ресурсы = try Self.проверенныеРесурсы(графемы)
        self.графемы = графемы
        раскрытия = try .разобрать(ресурсы.раскрытия)
        нормализация = try .разобрать(ресурсы.нормализация)
        let выпуск = try JSONDecoder().decode(Выпуск.self, from: графемы.ресурсы.таблицы)
        guard выпуск.ucd == графемы.идентичность.версия else {
            throw ОшибкаИсполнения("профиль-поиска", "Версия таблиц NFC не совпала")
        }
        разложения = Dictionary(uniqueKeysWithValues: выпуск.decomposition.map { ($0.код, $0) })
        var страницы: [String: [[Int]]] = [:]
        for интервал in выпуск.ranges.CCC {
            for номер in интервал[0] / 256...интервал[1] / 256 {
                страницы[String(номер), default: []].append(интервал)
            }
        }
        self.страницы = страницы
        var пары: [Int: [String: Int]] = [:]
        for пара in выпуск.composition {
            пары[пара[1], default: [:]]["\(пара[0])/\(пара[1])"] = пара[2]
        }
        self.пары = пары
    }

    public func числоГрафем(_ текст: String) throws -> Int {
        try графемы.границы(текст).байты.count - 1
    }

    public func найти(в текст: String, шаблон: String, от позиция: Int,
                     направление: Int) throws -> Совпадение? {
        let границы = try графемы.границы(текст)
        let длина = границы.границы.count - 1
        guard (0...длина).contains(позиция), направление == 1 || направление == -1 else {
            throw ОшибкаИсполнения("диапазон-JSON", "Позиция или направление поиска вне диапазона")
        }
        guard !шаблон.isEmpty, направление == 1 ? позиция < длина : позиция > 0 else { return nil }
        var кэш: [[Int]: [Int]] = [:]
        var раскрыто: [Int: [[Int]]] = [:]
        func ключ(_ скаляры: [Int]) throws -> [Int] {
            if let результат = кэш[скаляры] { return результат }
            let результат = try нормализовать(скаляры, раскрыто: &раскрыто)
            кэш[скаляры] = результат
            return результат
        }
        let знакиШаблона = шаблон.unicodeScalars.map { Int($0.value) }
        let разрезы = try графемы.границы(шаблон).границы
        let образец = try (1..<разрезы.count).map { конец in
            try ключ(Array(знакиШаблона[разрезы[конец - 1]..<разрезы[конец]]))
        }
        guard !образец.isEmpty, образец.count <= длина else { return nil }

        var префиксы = Array(repeating: 0, count: образец.count)
        func продлить(_ длина: Int, ключ: [Int]) -> Int {
            var совпало = длина
            while совпало > 0 && ключ != образец[совпало] { совпало = префиксы[совпало - 1] }
            return ключ == образец[совпало] ? совпало + 1 : совпало
        }
        for i in 1..<образец.count {
            префиксы[i] = продлить(префиксы[i - 1], ключ: образец[i])
        }

        let скаляры = текст.unicodeScalars.map { Int($0.value) }
        var совпало = 0
        var ближайшее: Int?
        let от = направление == 1 ? позиция + 1 : 0
        let до = направление == 1 ? длина : min(длина, позиция + образец.count - 1)
        guard от < до else { return nil }
        for i in от..<до {
            let знак = try ключ(Array(скаляры[границы.границы[i]..<границы.границы[i + 1]]))
            совпало = продлить(совпало, ключ: знак)
            if совпало == образец.count {
                ближайшее = i + 1 - совпало
                if направление == 1 { break }
                совпало = префиксы[совпало - 1]
            }
        }
        guard let начало = ближайшее else { return nil }
        let конец = начало + образец.count
        return .init(графемы: начало..<конец, байты: границы.байты[начало]..<границы.байты[конец])
    }

    private func раскрыть(_ код: Int, кэш: inout [Int: [[Int]]]) throws {
        guard кэш[код] == nil, let строка = разложения[код] else { return }
        for цель in строка.цели { try раскрыть(цель, кэш: &кэш) }
        var зависимости: [String: [[Int]]] = [:]
        for цель in строка.цели { зависимости[String(цель)] = кэш[цель] }
        let ответ = try ВводТекстаFUMA.выполнить(раскрытия, ЗапросРаскрытия(строки: [
            .init(код: код, метка: строка.метка, цели: строка.цели, раскрытия: зависимости),
        ]))
        guard let формы = try JSONDecoder().decode([ОтветРаскрытия].self, from: ответ).first?.формы,
              формы.count == 2 else { throw сбойНормализации() }
        кэш[код] = формы
    }

    private func нормализовать(_ скаляры: [Int], раскрыто: inout [Int: [[Int]]]) throws -> [Int] {
        // Без канонического раскрытия одиночный скаляр тождественен. Хангыль раскрывается алгоритмически.
        if скаляры.count == 1, let код = скаляры.first, !(0xac00...0xd7a3).contains(код),
           разложения[код] == nil || разложения[код]?.метка != nil { return скаляры }
        var состояние: Any = NSNull()
        var открытые: [Int] = []
        var результат: [Int] = []
        func шаг(_ блок: ArraySlice<Int>, конец: Bool) throws {
            var точки = Set(блок)
            точки.insert(0x1100)
            var отображения: [String: [[Int]]] = [:]
            for код in Set(блок) {
                try раскрыть(код, кэш: &раскрыто)
                if let формы = раскрыто[код] {
                    отображения[String(код)] = формы
                    точки.formUnion(формы[0])
                }
            }
            let ccc = Dictionary(uniqueKeysWithValues: Set(точки.map { String($0 / 256) })
                .map { ($0, страницы[$0] ?? []) })
            var композиции: [String: Int] = [:]
            for код in точки.union(открытые) {
                if let строки = пары[код] { композиции.merge(строки, uniquingKeysWith: { прежнее, _ in прежнее }) }
            }
            let запрос: [String: Any] = [
                "версия": графемы.идентичность.версия, "форма": "NFC", "скаляры": Array(блок),
                "конец": конец, "состояние": состояние, "раскрытия": отображения, "ccc": ccc, "пары": композиции,
            ]
            let данные = try JSONSerialization.data(withJSONObject: запрос, options: [.sortedKeys])
            let ответ = try AutomationExecutor.выполнить(нормализация, вход: .текст(String(decoding: данные, as: UTF8.self)))
            guard case .текст(let json) = ответ.результат,
                  let поля = try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any],
                  let продолжение = поля["состояние"] as? [String: Any],
                  let знаки = продолжение["знаки"] as? [[Int]], let выход = поля["выход"] as? String
            else { throw сбойНормализации() }
            состояние = продолжение
            открытые = знаки.map { $0[1] }
            for число in выход.split(separator: ",") {
                guard let скаляр = Int(число), Unicode.Scalar(скаляр) != nil else { throw сбойНормализации() }
                результат.append(скаляр)
            }
        }
        for начало in stride(from: 0, to: скаляры.count, by: 64) {
            try шаг(скаляры[начало..<min(начало + 64, скаляры.count)], конец: false)
        }
        try шаг(скаляры[скаляры.count...], конец: true)
        return результат
    }

    private func сбойНормализации() -> ОшибкаИсполнения {
        ОшибкаИсполнения("профиль-поиска", "Граф NFC не вернул ожидаемый поток")
    }
}
