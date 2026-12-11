import Foundation

/// Ограниченная карта Unicode BMP для TrueType. Ноль означает отсутствие глифа.
public struct КартаSFNT: Sendable {
    public enum Ошибка: Error { case повреждение, нетФормата4 }
    public let подтаблица: Range<Int>
    private let номера: [UInt16]
    private let позиции: [Int]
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

    static func сопоставить(_ записи: [Сопоставление], числоГлифов: Int) throws -> [UInt16] {
        do {
            let вход = try каноническиеДанные(ПорцияСопоставлений(записи: записи, числоГлифов: числоГлифов))
            let ответ = try AutomationExecutor.выполнить(программаСопоставлений.get(),
                вход: .текст(String(decoding: вход, as: UTF8.self)))
            guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
            let порция = try JSONDecoder().decode([UInt16?].self, from: Data(текст.utf8))
            let номера = порция.compactMap { $0 }
            guard номера.count == записи.count else { throw Ошибка.повреждение }
            return номера
        } catch {
            throw Ошибка.повреждение
        }
    }

    private struct ПорцияСегментов: Encodable {
        let записи: [[UInt8]]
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
        let читатель = ЧитательБайтов(байты)
        func число(_ p: Int, _ n: Int = 2) throws -> Int {
            Int(try читатель.прочитатьБеззнаковое(соСмещения: p, длиной: n, порядок: .старшийПервым).значение)
        }
        guard let maxp = каталог.таблицы.first(where: { $0.тег == "maxp" }), maxp.длина.значение >= 6,
              let cmap = каталог.таблицы.first(where: { $0.тег == "cmap" }), cmap.длина.значение >= 4
        else { throw Ошибка.повреждение }
        let предел = try число(Int(maxp.смещение.значение) + 4)
        let база = Int(cmap.смещение.значение), размер = Int(cmap.длина.значение)
        let n = try число(база + 2)
        guard try число(база) == 0, n > 0, 4 + n * 8 <= размер else { throw Ошибка.повреждение }
        // Сначала Windows Unicode BMP, затем Unicode BMP.
        for (платформа, кодировка) in [(3,1),(0,3)] {
            for i in 0..<n {
                let p = база + 4 + i * 8
                guard try число(p) == платформа, try число(p + 2) == кодировка else { continue }
                let d = try число(p + 4, 4)
                guard d >= 4 + n * 8, d <= размер - 4 else { throw Ошибка.повреждение }
                guard try число(база + d) == 4 else { continue }
                let длина = try число(база + d + 2)
                guard длина <= размер - d else { throw Ошибка.повреждение }
                try self.init(байты, формат4: (база + d)..<(база + d + длина), числоГлифов: предел)
                return
            }
        }
        throw Ошибка.нетФормата4
    }

    init(_ байты: [UInt8], формат4 r: Range<Int>, числоГлифов: Int) throws {
        guard r.lowerBound >= 0, r.upperBound <= байты.count, r.count >= 24,
              r.count.isMultiple(of: 2), (1...65535).contains(числоГлифов) else { throw Ошибка.повреждение }
        func слово(_ p: Int) -> Int {
            Int(байты[r.lowerBound + p]) << 8 | Int(байты[r.lowerBound + p + 1])
        }
        let n = слово(6) / 2, массив = 16 + 8 * n
        guard слово(0) == 4, слово(2) == r.count, n > 0, слово(6) == 2 * n,
              массив <= r.count, слово(14 + 2 * n) == 0, слово(12 + 2 * n) == 65535
        else { throw Ошибка.повреждение }
        var номера = [UInt16](repeating: 0, count: 65536)
        var позиции = [Int](repeating: -1, count: 65536)
        var сопоставления: [Сопоставление] = []
        сопоставления.reserveCapacity(128)
        func заполнитьПорцию() throws {
            guard !сопоставления.isEmpty else { return }
            let глифы = try Self.сопоставить(сопоставления, числоГлифов: числоГлифов)
            for (сопоставление, глиф) in zip(сопоставления, глифы) {
                номера[сопоставление.код] = глиф
            }
            сопоставления.removeAll(keepingCapacity: true)
        }
        let столбцы = [14, 16 + 2 * n, 16 + 4 * n, 16 + 6 * n]
        var предыдущий = -1
        for первый in stride(from: 0, to: n, by: 128) {
            let конец = min(первый + 128, n)
            let записи = (первый..<конец).map { i in
                столбцы.flatMap { столбец -> ArraySlice<UInt8> in
                    let p = r.lowerBound + столбец + 2 * i
                    return байты[p..<(p + 2)]
                }
            }
            let вход = ПорцияСегментов(записи: записи, предыдущийКонец: предыдущий,
                словоСмещения: столбцы[3] + 2 * первый, началоМассива: массив,
                длина: r.count, последняяПорция: конец == n)
            let сегменты: [Сегмент]
            do {
                let данные = try каноническиеДанные(вход)
                let ответ = try AutomationExecutor.выполнить(Self.программаСегментов.get(),
                    вход: .текст(String(decoding: данные, as: UTF8.self)))
                guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
                let порция = try JSONDecoder().decode([Сегмент?].self, from: Data(текст.utf8))
                сегменты = порция.compactMap { $0 }
                guard сегменты.count == записи.count else { throw Ошибка.повреждение }
            } catch {
                throw Ошибка.повреждение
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
