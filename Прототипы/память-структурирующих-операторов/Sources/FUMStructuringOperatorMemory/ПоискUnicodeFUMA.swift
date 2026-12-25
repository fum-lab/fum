import Foundation

/// Поиск сравнивает NFC-ключи целых графем. Адрес относится к исходному UTF-8.
public struct ПоискUnicodeFUMA: Sendable {
    public struct Ресурсы: Codable, Equatable, Sendable {
        public let раскрытия, нормализация: Data
        public let схема: String
        public let компоненты, словарьKeyboard: Data?

        public init(раскрытия: Data, нормализация: Data, компоненты: Data? = nil, словарьKeyboard: Data? = nil) {
            self.компоненты = компоненты
            self.словарьKeyboard = словарьKeyboard
            схема = Self.схемаПоиска(компоненты, словарьKeyboard) + "+группы.1"
            self.раскрытия = раскрытия
            self.нормализация = нормализация
        }

        fileprivate static func схемаПоиска(_ компоненты: Data?, _ словарь: Data?) -> String {
            if словарь != nil { return "поиск-компонентов-keyboard.1" }
            return компоненты == nil ? "поиск-nfc-расширенные-графемы.1" : "поиск-компонентов-графемы.1"
        }

        public static func изПриложения() -> Self? {
            guard let каталог = Bundle.main.resourceURL?
                .appendingPathComponent("fuma/packages/правила-unicode"),
                  let раскрытия = try? Data(contentsOf: каталог.appendingPathComponent("раскрытия.json")),
                  let нормализация = try? Data(contentsOf: каталог.appendingPathComponent("поток-нормализации.json"))
            else { return nil }
            let компоненты = try? Data(contentsOf: каталог.deletingLastPathComponent()
                .appendingPathComponent("текстовый-буфер/поиск-компонента-leap.json"))
            let словарь = компоненты.flatMap { _ in
                try? Data(contentsOf: каталог.appendingPathComponent("компоненты-keyboard.json"))
            }
            return .init(раскрытия: раскрытия, нормализация: нормализация, компоненты: компоненты, словарьKeyboard: словарь)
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
    private let компоненты: ОпределениеОператора?
    private let словарьKeyboard: [Data: [Int]]
    private let разложения: [Int: Разложение]
    private let страницы: [String: [[Int]]]
    private let пары: [Int: [String: Int]]

    private let сопоставлятьГруппы: Bool
    // Маски пересекаются только через дефис-минус и его варианты ширины.
    private static let группы: [Int: UInt8] = {
        var таблица: [Int: UInt8] = [:]
        for (маска, знаки): (UInt8, [Int]) in [
            (7, [0x002D, 0xFE63, 0xFF0D]),
            (1, [0x00AD, 0x058A, 0x05BE, 0x1400, 0x1806, 0x2010, 0x2011, 0x2E17,
                 0x2E1A, 0x2E40, 0x2E5D, 0x30A0, 0x10D6E, 0x10EAD]),
            (2, [0x02D7, 0x0320, 0x1AE2, 0x2052, 0x207B, 0x208B, 0x2212, 0x2296,
                 0x229F, 0x2796, 0x2A29, 0x2A2A, 0x2A2B, 0x2A2C, 0x2A3A, 0x10D8F]),
            (4, [0x2012, 0x2013, 0x2014, 0x2015, 0x2053, 0x2E3A, 0x2E3B, 0x301C,
                 0x3030, 0xFE31, 0xFE32, 0xFE58]),
            (8, [0x0020, 0x00A0, 0x1680, 0x202F, 0x205F, 0x3000] + Array(0x2000...0x200A)),
            (16, [0x000A, 0x000D, 0x0085, 0x2028, 0x2029])
        ] {
            for знак in знаки { таблица[знак] = маска }
        }
        return таблица
    }()

    static func проверенныеРесурсы(_ графемы: ПрофильГрафемFUMA) throws -> Ресурсы {
        guard let ресурсы = графемы.ресурсы.поискUnicode,
              ресурсы.словарьKeyboard == nil || ресурсы.компоненты != nil,
              ["", "+группы.1"].contains(where: { ресурсы.схема == Ресурсы.схемаПоиска(ресурсы.компоненты, ресурсы.словарьKeyboard) + $0 }) else {
            throw ОшибкаИсполнения("профиль-поиска", "Нет закреплённых ресурсов NFC для профиля графем")
        }
        var отпечатки: [(Data, String)] = [
            (ресурсы.раскрытия, "6b601d2fae0ffe56ab308d3bf53385aaeb5cc7a7230498120491828462ee4e22"),
            (ресурсы.нормализация, "b8dc12b0bfb119b965ad494e33c2528dfbc45304b7d26fad7161e105f69beca1"),
        ]
        if let компоненты = ресурсы.компоненты {
            отпечатки.append((компоненты, "7db6714931f035f0f54c8e20ce4b45710a65065d0afc8dbff8df30f7a797c24b"))
        }
        if let словарь = ресурсы.словарьKeyboard {
            отпечатки.append((словарь, "b5eaa559d7612787517fdd7b7ca7e739a655d72bafdb1228fffd453694f709c9"))
        }
        for (данные, ожидаемый) in отпечатки {
            let отпечаток = байтыSHA256(данные).map { String(format: "%02x", $0) }.joined()
            guard отпечаток == ожидаемый else {
                throw ОшибкаИсполнения("профиль-поиска", "Отпечаток определения NFC не совпал")
            }
        }
        return ресурсы
    }

    public init(графемы: ПрофильГрафемFUMA) throws {
        let ресурсы = try Self.проверенныеРесурсы(графемы)
        сопоставлятьГруппы = ресурсы.схема.hasSuffix("+группы.1")
        self.графемы = графемы
        раскрытия = try .разобрать(ресурсы.раскрытия)
        нормализация = try .разобрать(ресурсы.нормализация)
        компоненты = try ресурсы.компоненты.map { try .разобрать($0) }
        if let данные = ресурсы.словарьKeyboard {
            let словарь = try JSONDecoder().decode(СловарьKeyboard.self, from: данные)
            let имена = Set(словарь.строки.flatMap(\.компоненты)).sorted()
            let коды = Dictionary(uniqueKeysWithValues: имена.enumerated().map { ($0.element, 0x110000 + $0.offset) })
            словарьKeyboard = Dictionary(uniqueKeysWithValues: словарь.строки.compactMap { строка in
                let компоненты = строка.компоненты
                guard !компоненты.isEmpty, компоненты != ["combined"] else { return nil }
                return (Data(строка.знак.utf8), компоненты.compactMap { коды[$0] })
            })
        } else {
            словарьKeyboard = [:]
        }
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
            if сопоставлятьГруппы && скаляры == [13, 10] { return [10] }
            let результат = try нормализовать(скаляры, раскрыто: &раскрыто)
            кэш[скаляры] = результат
            return результат
        }
        let знакиШаблона = шаблон.unicodeScalars.map { Int($0.value) }
        let особый = сопоставлятьГруппы && знакиШаблона.contains { Self.группы[$0] != nil }
        if !особый, let компоненты, знакиШаблона.count == 1,
           let элемент = try единственныйКомпонент(знакиШаблона, раскрыто: &раскрыто) {
            let логический = словарьKeyboard[Data(шаблон.utf8)]
            let ключ = логический?.count == 1 ? логический?.first ?? элемент : элемент
            return try найтиКомпонент(ключ, в: текст, границы: границы, от: позиция,
                направление: направление, программа: компоненты)
        }
        let разрезы = try графемы.границы(шаблон).границы
        let образец = try (1..<разрезы.count).map { конец in
            try ключ(Array(знакиШаблона[разрезы[конец - 1]..<разрезы[конец]]))
        }
        guard !образец.isEmpty, образец.count <= длина else { return nil }

        if особый {
            // Отношение нетранзитивно. Сохраняем все подходящие начала, включая перекрытия.
            let скаляры = текст.unicodeScalars.map { Int($0.value) }
            let от = направление == 1 ? позиция + 1 : 0
            let до = направление == 1 ? длина : min(длина, позиция + образец.count - 1)
            guard от < до else { return nil }
            var начала: [Int] = []
            var ответ: Совпадение?
            for i in от..<до {
                let знак = try ключ(Array(скаляры[границы.границы[i]..<границы.границы[i + 1]]))
                начала.append(i)
                начала.removeAll { начало in
                    let цель = образец[i - начало]
                    if знак == цель { return false }
                    guard let а = знак.first, let б = цель.first,
                          let слева = Self.группы[а], let справа = Self.группы[б],
                          слева & справа != 0 else { return true }
                    return !знак.dropFirst().elementsEqual(цель.dropFirst())
                }
                if let начало = начала.first, i + 1 - начало == образец.count {
                    ответ = .init(графемы: начало..<(i + 1), байты: границы.байты[начало]..<границы.байты[i + 1])
                    if направление == 1 { break }
                    начала.removeFirst()
                }
            }
            return ответ
        }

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

    private func единственныйКомпонент(_ скаляры: [Int], раскрыто: inout [Int: [[Int]]]) throws -> Int? {
        let nfd = try нормализовать(скаляры, форма: "NFD", раскрыто: &раскрыто)
        return nfd.count == 1 ? nfd.first : nil
    }

    private func найтиКомпонент(_ компонент: Int, в текст: String, границы: ПрофильГрафемFUMA.Границы,
                                от позиция: Int, направление: Int, программа: ОпределениеОператора) throws -> Совпадение? {
        struct Графема: Encodable {
            let компоненты: [Int]
            let графемы, байты: Range<Int>
        }
        struct Запрос: Encodable {
            let компонент, позиция, направление: Int
            let графемы: [Графема]
        }
        let скаляры = текст.unicodeScalars.map { Int($0.value) }
        let исходныеБайты = Array(текст.utf8)
        let длина = границы.границы.count - 1
        var курсор = направление == 1 ? позиция + 1 : позиция
        var раскрыто: [Int: [[Int]]] = [:]
        var ключи: [[Int]: [Int]] = [:]
        while направление == 1 ? курсор < длина : курсор > 0 {
            let от = направление == 1 ? курсор : max(0, курсор - 32)
            let до = направление == 1 ? min(длина, курсор + 32) : курсор
            let блок = try (от..<до).map { i in
                let вход = Array(скаляры[границы.границы[i]..<границы.границы[i + 1]])
                let nfd = try ключи[вход] ?? нормализовать(вход, форма: "NFD", раскрыто: &раскрыто)
                ключи[вход] = nfd
                let байты = границы.байты[i]..<границы.байты[i + 1]
                let логические = словарьKeyboard[Data(исходныеБайты[байты])] ?? nfd.flatMap { код in
                    Unicode.Scalar(код).flatMap { словарьKeyboard[Data(String($0).utf8)] } ?? []
                }
                return Графема(компоненты: nfd + логические, графемы: i..<(i + 1), байты: байты)
            }
            let ответ = try ВводТекстаFUMA.выполнить(программа,
                Запрос(компонент: компонент, позиция: позиция, направление: направление, графемы: блок))
            if let адрес = try JSONDecoder().decode(Совпадение?.self, from: ответ) { return адрес }
            курсор = направление == 1 ? до : от
        }
        return nil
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

    public func нормализоватьNFC(_ текст: String) throws -> String {
        try нормализоватьNFC(текст, наблюдать: nil)
    }

    func нормализоватьNFC(_ текст: String, наблюдать: ((Int, Bool) -> Void)?) throws -> String {
        var кэш: [Int: [[Int]]] = [:]
        let коды = try нормализовать(текст.unicodeScalars.map { Int($0.value) }, раскрыто: &кэш, наблюдать: наблюдать)
        let скаляры = коды.compactMap { Unicode.Scalar($0) }
        guard скаляры.count == коды.count else {
            throw ОшибкаИсполнения("нормализация", "Граф вернул неверный скаляр")
        }
        return String(String.UnicodeScalarView(скаляры))
    }

    private func нормализовать(_ скаляры: [Int], форма: String = "NFC", раскрыто: inout [Int: [[Int]]], наблюдать: ((Int, Bool) -> Void)? = nil) throws -> [Int] {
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
                "версия": графемы.идентичность.версия, "форма": форма, "скаляры": Array(блок),
                "конец": конец, "состояние": состояние, "раскрытия": отображения, "ccc": ccc, "пары": композиции,
            ]
            let данные = try JSONSerialization.data(withJSONObject: запрос, options: [.sortedKeys])
            наблюдать?(блок.count, конец)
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
            let предел = min(начало + 64, скаляры.count)
            try шаг(скаляры[начало..<предел], конец: предел == скаляры.count)
        }
        if скаляры.isEmpty { try шаг(скаляры[...], конец: true) }
        return результат
    }

    private func сбойНормализации() -> ОшибкаИсполнения {
        ОшибкаИсполнения("профиль-поиска", "Граф NFC не вернул ожидаемый поток")
    }
}
