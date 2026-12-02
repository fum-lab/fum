/// Ограниченная карта Unicode BMP для TrueType. Ноль означает отсутствие глифа.
public struct КартаSFNT: Sendable {
    public enum Ошибка: Error { case повреждение, нетФормата4 }
    public let подтаблица: Range<Int>
    private let номера: [UInt16]
    private let позиции: [Int]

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
        var предыдущий = -1
        for i in 0..<n {
            let конец = слово(14 + 2 * i), начало = слово(16 + 2 * n + 2 * i)
            let delta = 16 + 4 * n + 2 * i, offset = delta + 2 * n
            let d = слово(delta), шаг = слово(offset)
            guard начало > предыдущий, начало <= конец, шаг.isMultiple(of: 2) else { throw Ошибка.повреждение }
            предыдущий = конец
            for c in начало...конец {
                var p = delta, номер = (c + d) & 65535
                if шаг != 0 {
                    p = offset + шаг + 2 * (c - начало)
                    guard p >= массив, p <= r.count - 2 else { throw Ошибка.повреждение }
                    let значение = слово(p)
                    номер = значение == 0 ? 0 : (значение + d) & 65535
                }
                guard номер < числоГлифов else { throw Ошибка.повреждение }
                номера[c] = UInt16(номер)
                позиции[c] = r.lowerBound + p
            }
        }
        self.номера = номера
        self.позиции = позиции
        подтаблица = r
    }
}
