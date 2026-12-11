import Foundation

/// Собирает таблицы TrueType по каталогу FUMA и заполняет общую контрольную сумму.
public enum ЭкспортКонтейнераSFNT {
    private struct Метаданные: Encodable {
        let тег: [UInt8]
        let длина: Int
        let сумма: UInt32
    }

    private struct Каталог: Decodable {
        let заголовок: [UInt8]
        let записи: [[UInt8]]
        let размер: Int
    }

    public static func собрать(_ таблицы: [String: [UInt8]], программа: ОпределениеОператора) throws -> [UInt8] {
        let ошибка = ОшибкаИсполнения("экспорт-sfnt", "Некорректный каталог или таблицы")
        guard var head = таблицы["head"], head.count >= 54 else { throw ошибка }
        head.replaceSubrange(8..<12, with: [0,0,0,0])

        let теги = таблицы.keys.sorted { $0.utf8.lexicographicallyPrecedes($1.utf8) }
        let тела = теги.map { $0 == "head" ? head : таблицы[$0, default: []] }
        let метаданные = try zip(теги, тела).map { тег, байты in
            let код = Array(тег.utf8)
            guard код.count == 4, код.first != 32, код.allSatisfy({ (32...126).contains($0) }),
                  код.drop(while: { $0 != 32 }).allSatisfy({ $0 == 32 }) else { throw ошибка }
            return Метаданные(тег: код, длина: байты.count, сумма: сумма(байты))
        }
        let каталог: Каталог = try ЭкспортГлифаSFNT.выполнить(программа, метаданные)
        let записи = каталог.записи.dropFirst()
        guard каталог.заголовок.count == 12, каталог.записи.first?.isEmpty == true,
              записи.count == тела.count, записи.allSatisfy({ $0.count == 16 }) else { throw ошибка }

        var файл = каталог.заголовок + записи.joined()
        var поправка: Int?
        for ((тег, тело), запись) in zip(zip(теги, тела), записи) {
            guard запись.prefix(4).elementsEqual(тег.utf8),
                  запись[8..<12].reduce(0, { ($0 << 8) | Int($1) }) == файл.count,
                  запись[12..<16].reduce(0, { ($0 << 8) | Int($1) }) == тело.count else { throw ошибка }
            if тег == "head" { поправка = файл.count + 8 }
            файл.append(contentsOf: тело)
            файл.append(contentsOf: repeatElement(0, count: (4 - файл.count % 4) % 4))
        }
        guard файл.count == каталог.размер, let поправка else { throw ошибка }
        let значение = 0xB1B0AFBA &- сумма(файл)
        файл.replaceSubrange(поправка..<(поправка + 4), with: [24,16,8,0].map {
            UInt8(truncatingIfNeeded: значение >> $0)
        })
        return файл
    }

    private static func сумма(_ байты: [UInt8]) -> UInt32 {
        var результат: UInt32 = 0
        for начало in stride(from: 0, to: байты.count, by: 4) {
            let конец = min(начало + 4, байты.count)
            let слово = байты[начало..<конец].reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
            результат &+= слово << (8 * (начало + 4 - конец))
        }
        return результат
    }
}
