import Foundation

/// Ограниченная карта Unicode BMP для TrueType. Ноль означает отсутствие глифа.
public struct КартаSFNT: Sendable {
    public enum Ошибка: Error { case повреждение, нетФормата4 }
    public let подтаблица: Range<Int>
    private let номера: [UInt16]
    private let позиции: [Int]
    private static let программаКаталога = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("каталог-cmap"))
    }

    private struct ВходКаталога: Encodable {
        let заголовок: [UInt8]
        let длина: Int
        let записи: [[UInt8]]
    }

    private struct ВыходКаталога: Decodable {
        struct Кандидат: Decodable {
            let приоритет, смещение: Int
        }
        let числоЗаписей, началоПодтаблиц: Int
        let кандидаты: [Кандидат?]
    }

    static func выбратьФормат4(_ данные: ArraySlice<UInt8>, след: СборщикСледаSFNT? = nil) throws -> Range<Int> {
        let заголовок = Array(данные.prefix(4))
        func прочитать(_ записи: [[UInt8]], начало: Int = 0) throws -> ВыходКаталога {
            do {
                let вход = try каноническиеДанные(ВходКаталога(заголовок: заголовок, длина: данные.count, записи: записи))
                let префикс = данные.startIndex..<(данные.startIndex + заголовок.count)
                let позиция = данные.startIndex + 4 + 8 * начало
                let ответ = try СборщикСледаSFNT.выполнить(программаКаталога.get(),
                    вход: .текст(String(decoding: вход, as: UTF8.self)), след: след,
                    байты: записи.isEmpty ? [префикс] : [префикс, позиция..<(позиция + 8 * записи.count)])
                guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
                return try JSONDecoder().decode(ВыходКаталога.self, from: Data(текст.utf8))
            } catch {
                throw Ошибка.повреждение
            }
        }

        let план = try прочитать([])
        var кандидаты: [[Int]] = [[], []]
        for первый in stride(from: 0, to: план.числоЗаписей, by: 128) {
            let записи = (первый..<min(первый + 128, план.числоЗаписей)).map { i in
                let p = данные.startIndex + 4 + 8 * i
                return Array(данные[p..<(p + 8)])
            }
            for кандидат in try прочитать(записи, начало: первый).кандидаты.compactMap({ $0 }) {
                guard кандидаты.indices.contains(кандидат.приоритет) else { throw Ошибка.повреждение }
                кандидаты[кандидат.приоритет].append(кандидат.смещение)
            }
        }
        for смещение in кандидаты.joined() {
            guard смещение >= план.началоПодтаблиц, смещение <= данные.count - 4 else { throw Ошибка.повреждение }
            let начало = данные.startIndex + смещение
            guard let длина = try длинаКандидата(данные[начало..<(начало + 4)], доступно: данные.count - смещение, след: след)
            else { continue }
            return начало..<(начало + длина)
        }
        throw Ошибка.нетФормата4
    }
    private static let программаЗаголовка = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("заголовок-cmap4"))
    }

    struct ЗаголовокФормата4: Decodable {
        let числоСегментов, резерв, началоМассива: Int
        let столбцы: [Int]
    }

    private struct ВходЗаголовка: Encodable {
        let префикс: [UInt8]
        let длина: Int
        let кандидат: Bool
    }

    static func заголовокФормата4(_ данные: ArraySlice<UInt8>, длина: Int, след: СборщикСледаSFNT? = nil) throws -> ЗаголовокФормата4 {
        try прочитатьЗаголовок(данные, длина: длина, кандидат: false, как: ЗаголовокФормата4.self, след: след)
    }

    static func длинаКандидата(_ данные: ArraySlice<UInt8>, доступно: Int, след: СборщикСледаSFNT? = nil) throws -> Int? {
        try прочитатьЗаголовок(данные, длина: доступно, кандидат: true, как: Int?.self, след: след)
    }

    private static func прочитатьЗаголовок<Выход: Decodable>(_ данные: ArraySlice<UInt8>, длина: Int,
                                                            кандидат: Bool, как тип: Выход.Type, след: СборщикСледаSFNT?) throws -> Выход {
        do {
            let префикс = данные.prefix(кандидат ? 4 : 8)
            let вход = try каноническиеДанные(ВходЗаголовка(
                префикс: Array(префикс), длина: длина, кандидат: кандидат))
            let ответ = try СборщикСледаSFNT.выполнить(программаЗаголовка.get(),
                вход: .текст(String(decoding: вход, as: UTF8.self)), след: след,
                байты: [префикс.startIndex..<префикс.endIndex])
            guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
            return try JSONDecoder().decode(тип, from: Data(текст.utf8))
        } catch {
            throw Ошибка.повреждение
        }
    }

    private static let программаСегментов = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("сегменты-cmap4"))
    }
    private static let программаСопоставлений = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("сопоставления-cmap4"))
    }

    struct Сопоставление: Encodable {
        let код, дельта: Int
        let слово: [UInt8]?
    }

    private struct ПорцияСопоставлений: Encodable {
        let записи: [Сопоставление]
        let числоГлифов: Int
    }

    static func сопоставить(_ записи: [Сопоставление], числоГлифов: Int, след: СборщикСледаSFNT? = nil,
                           байты: [Range<Int>] = []) throws -> [UInt16] {
        do {
            let вход = try каноническиеДанные(ПорцияСопоставлений(записи: записи, числоГлифов: числоГлифов))
            let ответ = try СборщикСледаSFNT.выполнить(программаСопоставлений.get(),
                вход: .текст(String(decoding: вход, as: UTF8.self)), след: след, байты: байты)
            guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
            let порция = try JSONDecoder().decode([UInt16?].self, from: Data(текст.utf8))
            let номера = порция.compactMap { $0 }
            guard номера.count == записи.count else { throw Ошибка.повреждение }
            return номера
        } catch {
            throw Ошибка.повреждение
        }
    }

    private static func первоеОшибочноеСопоставление(_ записи: [Сопоставление], числоГлифов: Int) -> Int? {
        // В этой порции граф вычисляет каждое сопоставление независимо.
        var начало = 0
        var конец = записи.count - 1
        while начало < конец {
            let середина = начало + (конец - начало) / 2
            if (try? сопоставить(Array(записи.prefix(середина + 1)), числоГлифов: числоГлифов)) != nil {
                начало = середина + 1
            } else {
                конец = середина
            }
        }
        let проба = try? сопоставить([записи[начало]], числоГлифов: числоГлифов)
        return проба == nil ? начало : nil
    }

    private struct ПорцияСегментов: Encodable {
        let записи: [[UInt8]]
        let резерв: [UInt8]
        let предыдущийКонец, словоСмещения, началоМассива, длина: Int
        let последняяПорция: Bool
    }

    private struct Сегмент: Decodable {
        let начало, конец, дельта: Int
        let словоМассива: Int?
    }

    public func глиф(_ символ: Unicode.Scalar) -> UInt16? {
        символ.value <= 65535 ? номера[Int(символ.value)] : nil
    }

    /// Диапазон слова glyphIdArray или idDelta при прямом сопоставлении.
    public func источник(_ символ: Unicode.Scalar) -> Range<Int>? {
        guard символ.value <= 65535 else { return nil }
        let p = позиции[Int(символ.value)]
        return p >= 0 ? p..<(p + 2) : nil
    }

    public init(_ байты: [UInt8]) throws {
        let каталог = try ОператорРазбораSFNT.выполнить(байты)
        guard let maxp = каталог.таблицы.first(where: { $0.тег == "maxp" }), maxp.длина.значение >= 6
        else { throw Ошибка.повреждение }
        let формат4 = try Self.подтаблицаФормата4(байты, каталог: каталог)
        let начало = Int(maxp.смещение.значение)
        let числоГлифов: Int
        do {
            числоГлифов = try КонтурыSFNT.числоГлифов(maxp: байты[начало..<(начало + 6)])
        } catch {
            throw Ошибка.повреждение
        }
        try self.init(байты, формат4: формат4, числоГлифов: числоГлифов)
    }

    static func подтаблицаФормата4(_ байты: [UInt8], каталог: ЗаголовокSFNT, след: СборщикСледаSFNT? = nil) throws -> Range<Int> {
        guard let cmap = каталог.таблицы.first(where: { $0.тег == "cmap" }), cmap.длина.значение >= 4
        else { throw Ошибка.повреждение }
        let диапазон = Int(cmap.диапазонДанных.lowerBound)..<Int(cmap.диапазонДанных.upperBound)
        return try выбратьФормат4(байты[диапазон], след: след)
    }

    init(_ байты: [UInt8], формат4 r: Range<Int>, числоГлифов: Int, след: СборщикСледаSFNT? = nil, диагностика: Bool = false) throws {
        guard r.lowerBound >= 0, r.upperBound <= байты.count, (1...65535).contains(числоГлифов)
        else { throw Ошибка.повреждение }
        let заголовок: ЗаголовокФормата4
        do {
            заголовок = try Self.заголовокФормата4(байты[r], длина: r.count, след: след)
        } catch {
            guard диагностика else { throw error }
            throw ДиагностикаТаблицSFNT(стадия: "заголовок-cmap4",
                байты: [r.lowerBound..<min(r.lowerBound + 8, r.upperBound)])
        }
        let n = заголовок.числоСегментов
        let столбцы = заголовок.столбцы
        let резерв = r.lowerBound + заголовок.резерв
        let байтыРезерва = Array(байты[резерв..<(резерв + 2)])
        var номера = [UInt16](repeating: 0, count: 65536)
        var позиции = [Int](repeating: -1, count: 65536)
        var сопоставления: [Сопоставление] = []
        сопоставления.reserveCapacity(128)
        var источники: [[Range<Int>]] = []
        func заполнитьПорцию() throws {
            guard !сопоставления.isEmpty else { return }
            let словаПорции = Set(источники.joined()).sorted { $0.lowerBound < $1.lowerBound }
            let глифы: [UInt16]
            do {
                глифы = try Self.сопоставить(сопоставления, числоГлифов: числоГлифов, след: след, байты: словаПорции)
            } catch {
                guard диагностика else { throw error }
                let номер = Self.первоеОшибочноеСопоставление(сопоставления, числоГлифов: числоГлифов)
                throw ДиагностикаТаблицSFNT(стадия: "сопоставления-cmap4",
                    байты: номер.map { источники[$0] } ?? словаПорции)
            }
            for (сопоставление, глиф) in zip(сопоставления, глифы) {
                номера[сопоставление.код] = глиф
            }
            сопоставления.removeAll(keepingCapacity: true)
            источники.removeAll(keepingCapacity: true)
        }
        var предыдущий = -1
        for первый in stride(from: 0, to: n, by: 128) {
            let конец = min(первый + 128, n)
            let записи = (первый..<конец).map { i in
                столбцы.flatMap { столбец -> ArraySlice<UInt8> in
                    let p = r.lowerBound + столбец + 2 * i
                    return байты[p..<(p + 2)]
                }
            }
            let вход = ПорцияСегментов(записи: записи, резерв: байтыРезерва, предыдущийКонец: предыдущий,
                словоСмещения: столбцы[3] + 2 * первый, началоМассива: заголовок.началоМассива,
                длина: r.count, последняяПорция: конец == n)
            func поляПорции() -> [Range<Int>] {
                [резерв..<(резерв + 2)] + столбцы.map { столбец in
                    (r.lowerBound + столбец + 2 * первый)..<(r.lowerBound + столбец + 2 * конец)
                }
            }
            let сегменты: [Сегмент]
            do {
                let данные = try каноническиеДанные(вход)
                let ответ = try СборщикСледаSFNT.выполнить(Self.программаСегментов.get(),
                    вход: .текст(String(decoding: данные, as: UTF8.self)), след: след, байты: поляПорции())
                guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
                let порция = try JSONDecoder().decode([Сегмент?].self, from: Data(текст.utf8))
                сегменты = порция.compactMap { $0 }
                guard сегменты.count == записи.count else { throw Ошибка.повреждение }
            } catch {
                guard диагностика else { throw Ошибка.повреждение }
                throw ДиагностикаТаблицSFNT(стадия: "сегменты-cmap4", байты: поляПорции())
            }
            for (сдвиг, сегмент) in сегменты.enumerated() {
                let delta = столбцы[2] + 2 * (первый + сдвиг)
                for c in сегмент.начало...сегмент.конец {
                    var p = r.lowerBound + delta
                    let слово: [UInt8]?
                    if let словоМассива = сегмент.словоМассива {
                        p = r.lowerBound + словоМассива + 2 * (c - сегмент.начало)
                        слово = Array(байты[p..<(p + 2)])
                    } else {
                        слово = nil
                    }
                    if след != nil || диагностика {
                        let адресДельты = r.lowerBound + delta
                        let словоДельты = адресДельты..<(адресДельты + 2)
                        источники.append(p == адресДельты ? [словоДельты] : [словоДельты, p..<(p + 2)])
                    }
                    позиции[c] = p
                    сопоставления.append(.init(код: c, дельта: сегмент.дельта, слово: слово))
                    if сопоставления.count == 128 { try заполнитьПорцию() }
                }
                предыдущий = сегмент.конец
            }
        }
        try заполнитьПорцию()
        self.номера = номера
        self.позиции = позиции
        подтаблица = r
    }
}
