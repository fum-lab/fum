// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
@MainActor private protocol СостояниеВладенияAPI: AnyObject {
    var размер: Int? { get }
    var передано: Bool { get }
}

@MainActor final class ВладелецAPI<T: ~Copyable>: СостояниеВладенияAPI {
    private var ресурс: T?
    private let длина: ((borrowing T) -> Int)?
    init(_ значение: consuming T, длина: ((borrowing T) -> Int)? = nil) {
        ресурс = consume значение
        self.длина = длина
    }
    var размер: Int? { передано ? nil : длина?(значение) }
    var передано: Bool { ресурс == nil }

    // Память проверяет владение до синхронного вызова на том же акторе.
    var значение: T {
        _read { yield ресурс! }
        _modify { yield &ресурс! }
    }
    func передать() -> T { ресурс.take()! }
}

private protocol СоставнаяСсылкаAPI {
    @MainActor static func собрать(_ текст: String, из памяти: ПамятьAPI) throws -> Self
}

extension Array: СоставнаяСсылкаAPI {
    @MainActor fileprivate static func собрать(_ текст: String, из памяти: ПамятьAPI) throws -> Self {
        guard let имена = try? JSONDecoder().decode([String].self, from: Data(текст.dropFirst().utf8))
        else { throw ПамятьAPI.Отказ.аргументы }
        return try имена.map { try памяти.прочитать(Element.self, $0) }
    }
}

extension Dictionary: СоставнаяСсылкаAPI where Key == String {
    @MainActor fileprivate static func собрать(_ текст: String, из памяти: ПамятьAPI) throws -> Self {
        guard let имена = try? JSONDecoder().decode([String: String].self, from: Data(текст.dropFirst().utf8))
        else { throw ПамятьAPI.Отказ.аргументы }
        var итог = Self()
        // Стабильный порядок нужен и при нескольких разных ошибках ссылок.
        for (ключ, имя) in имена.sorted(by: { $0.key < $1.key }) {
            итог.updateValue(try памяти.прочитать(Value.self, имя), forKey: ключ)
        }
        return итог
    }
}

extension Optional: СоставнаяСсылкаAPI {
    @MainActor fileprivate static func собрать(_ текст: String, из памяти: ПамятьAPI) throws -> Self {
        if текст == "null" { return .none }
        guard текст.hasPrefix("@?") else { throw ПамятьAPI.Отказ.аргументы }
        return .some(try памяти.прочитать(Wrapped.self, String(текст.dropFirst(2))))
    }
}

@MainActor struct ПамятьAPI {
    struct Сбой: Error, Encodable {
        let домен: String
        let код: Int
    }
    enum Отказ: String, Error {
        case аргументы = "неверные-аргументы"
        case результат = "недопустимый-результат"
        case имя = "неизвестная-операция"
        case занято = "имя-занято"
        case предел = "память-заполнена"
        case тип = "тип-ссылки"
        case ссылка = "неизвестная-ссылка"
        case сохранить = "нужно-сохранить"
    }

    // Обёртка сохраняет точный тип, включая Optional.none.
    private struct Ячейка<T> {
        let значение: T
        let строкаИндекса: String?
    }
    private var ячейки: [String: Any] = [:]

    mutating func освободить(_ аргументы: [String: String]) throws -> String {
        guard аргументы.count == 1, let имя = аргументы["имя"] else { throw Отказ.аргументы }
        guard ячейки.removeValue(forKey: имя) != nil else { throw Отказ.ссылка }
        return "true"
    }

    static func строка<T: Encodable>(_ значение: T) throws -> String {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        guard let данные = try? кодировщик.encode(значение) else { throw Отказ.результат }
        return String(decoding: данные, as: UTF8.self)
    }

    fileprivate func прочитать<T>(_ тип: T.Type, _ имя: String) throws -> T {
        guard let ячейка = ячейки[имя] else { throw Отказ.ссылка }
        guard let точная = ячейка as? Ячейка<T> else { throw Отказ.тип }
        return точная.значение
    }

    private func взять<T>(_ тип: T.Type, _ текст: String) throws -> T {
        if текст.hasPrefix("@[") || текст.hasPrefix("@{") || текст.hasPrefix("@?")
            || (текст == "null" && !(тип is any Decodable.Type)) {
            guard let сборка = тип as? any СоставнаяСсылкаAPI.Type,
                  let значение = try сборка.собрать(текст, из: self) as? T
            else { throw Отказ.аргументы }
            return значение
        }
        if текст.hasPrefix("@!") {
            let значение = try прочитать(Optional<T>.self, String(текст.dropFirst(2)))
            guard let значение else { throw Отказ.аргументы }
            return значение
        }
        if текст.hasPrefix("@") { return try прочитать(тип, String(текст.dropFirst())) }
        if тип == CFDictionary.self {
            guard let словарь = (try? JSONSerialization.jsonObject(with: Data(текст.utf8))) as? [String: Any],
                  let значение = (словарь as CFDictionary) as? T else { throw Отказ.аргументы }
            return значение
        }
        if тип == CFData.self {
            guard let данные = try? JSONDecoder().decode(Data.self, from: Data(текст.utf8)),
                  let значение = (данные as CFData) as? T else { throw Отказ.аргументы }
            return значение
        }
        if тип == CFString.self {
            guard let строка = try? JSONDecoder().decode(String.self, from: Data(текст.utf8)),
                  let значение = (строка as CFString) as? T else { throw Отказ.аргументы }
            return значение
        }
        guard let декодируемый = тип as? any Decodable.Type,
              let исходное = try? JSONDecoder().decode(декодируемый, from: Data(текст.utf8)),
              let значение = исходное as? T else { throw Отказ.аргументы }
        return значение
    }

    // Равные по Unicode строки могут иметь разные смещения в UTF-8.
    private func проверитьИндексы(_ операция: String, _ аргументы: [String: String]) throws -> String? {
        if операция.hasPrefix("AppKit.IndexPath.item(") || операция.hasPrefix("AppKit.IndexPath.section(") {
            guard let текст = аргументы["1"], try взять(IndexPath.self, текст).count == 2 else { throw Отказ.аргументы }
            return nil
        }
        let вперёд = "Swift.String.index(String,after:String.Index)"
        let назад = "Swift.String.index(String,before:String.Index)"
        let расстояние = "Swift.String.distance(String,String.Index,String.Index)"
        switch операция {
        case "Swift.String.startIndex(String)", "Swift.String.endIndex(String)", вперёд, назад, расстояние:
            break
        default: return nil
        }
        guard let текст = аргументы["1"] else { throw Отказ.аргументы }
        let строка = try взять(String.self, текст)
        func индекс(_ номер: String) throws -> String.Index {
            guard let ссылка = аргументы[номер], ссылка.hasPrefix("@"),
                  let ячейка = ячейки[String(ссылка.dropFirst())] as? Ячейка<String.Index>,
                  let исходная = ячейка.строкаИндекса,
                  исходная.utf8.elementsEqual(строка.utf8) else { throw Отказ.аргументы }
            return ячейка.значение
        }
        if операция == расстояние {
            _ = try индекс("2")
            _ = try индекс("3")
            return nil
        }
        if операция == вперёд, try индекс("2") == строка.endIndex { throw Отказ.аргументы }
        if операция == назад, try индекс("2") == строка.startIndex { throw Отказ.аргументы }
        return строка
    }

    mutating func изменить<Первый, each Вход, Выход>(
        _ аргументы: [String: String],
        _ функция: @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        операция: String = ""
    ) throws -> String {
        guard let ссылка = аргументы["1"], ссылка.hasPrefix("@"),
              !ссылка.hasPrefix("@?"), !ссылка.hasPrefix("@["), !ссылка.hasPrefix("@{"), !ссылка.hasPrefix("@!")
        else { throw Отказ.аргументы }
        let имя = String(ссылка.dropFirst())
        var новое: Ячейка<Первый>?
        defer { if let новое { ячейки[имя] = новое } }
        // Проверка ссылок и места под результат предшествует вызову.
        return try вызвать(аргументы, { (первый: Первый, остальные: repeat each Вход) throws -> Выход in
            var значение = первый
            defer { новое = Ячейка(значение: значение, строкаИндекса: nil) }
            return try функция(&значение, repeat each остальные)
        }, операция: операция)
    }

    private func проверитьБлок(_ операция: String, _ поля: [Any]) throws {
        let имя = операция.prefix { $0 != "(" }
        func размер(_ поле: Any) -> Int? {
            if let блок = поле as? any СостояниеВладенияAPI { return блок.размер }
            return (поле as? any Collection)?.count
        }
        if имя.hasSuffix(".subscript"), поля.count == 2, let индекс = поля[1] as? Int {
            guard let длина = размер(поля[0]), индекс >= 0, индекс < длина else { throw Отказ.аргументы }
        } else if имя.hasSuffix(".extend") || имя.hasSuffix(".+=")
                    || имя.hasSuffix(".+") || имя.hasSuffix(".append") {
            guard поля.count >= 2 else { throw Отказ.аргументы }
            if let первый = поля[0] as? any СостояниеВладенияAPI,
               let второй = поля[1] as? any СостояниеВладенияAPI, первый === второй {
                throw Отказ.аргументы
            }
            if let длина = размер(поля[0]), let прирост = (поля[1] as? Int) ?? размер(поля[1]) {
                guard прирост >= 0, !длина.addingReportingOverflow(прирост).overflow else { throw Отказ.аргументы }
            }
        } else if имя.hasSuffix(".init") || имя.hasSuffix(".makeBlockBuffer") {
            for поле in поля {
                if let длина = поле as? Int, длина < 0 { throw Отказ.аргументы }
            }
        }
    }

    // У ArraySlice нижняя граница может отличаться от нуля.
    private func проверитьСрез<each Вход>(_ операция: String, _ входы: repeat each Вход) throws {
        if операция.hasPrefix("CoreMedia.CMMutableDataBlockBuffer.")
            || операция.hasPrefix("CoreMedia.CMReadOnlyDataBlockBuffer.") {
            var поля: [Any] = []
            for вход in repeat each входы { поля.append(вход) }
            try проверитьБлок(операция, поля)
            return
        }
        let срез = операция.hasPrefix("Swift.Slice<")
        let итератор = операция.hasPrefix("Swift.IndexingIterator<")
        guard итератор || срез || операция.hasPrefix("Swift.Array<") || операция.hasPrefix("Swift.ArraySlice<")
                || операция.hasPrefix("Swift.ContiguousArray<") else { return }
        let имя = операция.prefix { $0 != "(" }
        guard let точка = имя.lastIndex(of: ".") else { return }
        let метод = имя[имя.index(after: точка)...]
        switch метод {
        case "init" where срез && операция.contains(".init(base:"): break
        case "index", "distance", "removeFirst", "removeLast", "remove", "insert": break
        case "prefix", "suffix", "dropFirst", "dropLast", "subscript", "removeSubrange", "swapAt", "split": break
        default: return
        }
        var поля: [Any] = []
        for вход in repeat each входы { поля.append(вход) }
        if метод == "split" {
            guard поля.count == 4, let предел = поля[2] as? Int, предел >= 0 else { throw Отказ.аргументы }
            return
        }
        if итератор {
            // Итератор — Sequence. Для длины части не нужны индексы коллекции.
            guard поля.count == 2, let длина = поля[1] as? Int, длина >= 0 else { throw Отказ.аргументы }
            return
        }
        guard let массив = поля.first as? any RandomAccessCollection,
              let начало = массив.startIndex as? Int, let конец = массив.endIndex as? Int
        else { throw Отказ.аргументы }
        let позиции = начало...конец
        if метод == "removeFirst" || метод == "removeLast" {
            let число = поля.count == 1 ? 1 : поля[1] as? Int
            guard let число, (0...массив.count).contains(число) else { throw Отказ.аргументы }
            return
        }
        guard поля.count >= 2 else { throw Отказ.аргументы }
        if метод == "index" || метод == "distance" {
            guard let i = поля[1] as? Int, позиции.contains(i) else { throw Отказ.аргументы }
            if метод == "distance" {
                guard поля.count == 3, let j = поля[2] as? Int, позиции.contains(j) else { throw Отказ.аргументы }
            } else if поля.count == 2 {
                guard операция.contains(",after:Int)") ? i < конец : i > начало else { throw Отказ.аргументы }
            } else {
                guard let шаг = поля[2] as? Int else { throw Отказ.аргументы }
                let (j, переполнение) = i.addingReportingOverflow(шаг)
                guard !переполнение else { throw Отказ.аргументы }
                if поля.count == 4 {
                    guard let предел = поля[3] as? Int, позиции.contains(предел) else { throw Отказ.аргументы }
                    // При пересечении предела Swift возвращает nil.
                    if (i <= предел && предел < j) || (j < предел && предел <= i) { return }
                }
                guard позиции.contains(j) else { throw Отказ.аргументы }
            }
            return
        }
        if метод == "insert" {
            guard поля.count == 3, let i = поля[2] as? Int, позиции.contains(i) else { throw Отказ.аргументы }
            return
        }
        if let срез = поля[1] as? Range<Int> {
            guard начало <= срез.lowerBound, срез.upperBound <= конец else { throw Отказ.аргументы }
        } else {
            guard let i = поля[1] as? Int else { throw Отказ.аргументы }
            if метод == "swapAt" {
                guard поля.count == 3, let j = поля[2] as? Int,
                      (начало..<конец).contains(i), (начало..<конец).contains(j) else { throw Отказ.аргументы }
            } else if метод == "subscript" || метод == "remove" || операция.contains(",through:Int)") {
                guard (начало..<конец).contains(i) else { throw Отказ.аргументы }
            } else if операция.contains(",upTo:Int)") || операция.contains(",from:Int)") {
                guard (начало...конец).contains(i) else { throw Отказ.аргументы }
            } else if i < 0 { throw Отказ.аргументы }
        }
    }

    private func проверитьВектор<each Вход>(_ операция: String, _ входы: repeat each Вход) throws {
        guard операция.hasPrefix("Swift.SIMD") else { return }
        let имя = операция.prefix { $0 != "(" }
        guard let точка = имя.lastIndex(of: ".") else { return }
        let метод = имя[имя.index(after: точка)...]
        switch метод {
        case "subscript", "/", "/=", "%", "%=": break
        default: return
        }
        var поля: [Any] = []
        for вход in repeat each входы { поля.append(вход) }
        guard поля.count == 2 else { throw Отказ.аргументы }
        let левый = поля[0] as? any SIMD
        let правый = поля[1] as? any SIMD
        if метод == "subscript" {
            guard let вектор = левый, let i = поля[1] as? Int, (0..<вектор.scalarCount).contains(i)
            else { throw Отказ.аргументы }
            return
        }
        // Скаляр применяется ко всем компонентам второго операнда.
        guard let размер = левый?.scalarCount ?? правый?.scalarCount,
              (правый?.scalarCount ?? размер) == размер else { throw Отказ.аргументы }
        func проверить<T: FixedWidthInteger>(_ a: T, _ делитель: Any) throws {
            guard let b = делитель as? T, b != 0, !a.dividedReportingOverflow(by: b).overflow
            else { throw Отказ.аргументы }
        }
        for i in 0..<размер {
            let a: Any = левый.map { $0[i] as Any } ?? поля[0]
            guard let целое = a as? any FixedWidthInteger else { return }
            let b: Any = правый.map { $0[i] as Any } ?? поля[1]
            try проверить(целое, b)
        }
    }

    // Swift прерывает процесс на переполнении. Проверяем уже декодированные операнды.
    private func проверитьАрифметику<each Вход>(_ операция: String, _ входы: repeat each Вход) throws {
        let имя = операция.prefix { $0 != "(" }
        guard let точка = имя.lastIndex(of: ".") else { return }
        let знак = имя[имя.index(after: точка)...]
        switch знак {
        case "+", "-", "*", "/", "%", "+=", "-=", "*=", "/=", "%=": break
        default: return
        }
        var левое: (any FixedWidthInteger)?
        var правое: Any?
        for вход in repeat each входы {
            if левое == nil {
                guard let число = вход as? any FixedWidthInteger else { return }
                левое = число
            } else { правое = вход }
        }
        func проверить<T: FixedWidthInteger>(_ a: T) throws {
            guard let b = правое as? T else {
                if правое == nil && знак == "-" && T.zero.subtractingReportingOverflow(a).overflow {
                    throw Отказ.аргументы
                }
                return
            }
            let ошибка: Bool
            switch знак {
            case "+", "+=": ошибка = a.addingReportingOverflow(b).overflow
            case "-", "-=": ошибка = a.subtractingReportingOverflow(b).overflow
            case "*", "*=": ошибка = a.multipliedReportingOverflow(by: b).overflow
            case "/", "/=": ошибка = b == 0 || a.dividedReportingOverflow(by: b).overflow
            case "%", "%=": ошибка = b == 0 || a.remainderReportingOverflow(dividingBy: b).overflow
            default: return
            }
            if ошибка { throw Отказ.аргументы }
        }
        if let левое { try проверить(левое) }
    }

    private func подготовить<each Вход>(
        _ аргументы: [String: String], выход: Any.Type, типы: repeat (each Вход).Type
    ) throws -> (repeat each Вход) {
        let имя = аргументы["сохранить"]
        let действие = выход == Void.self
        guard !действие || имя == nil else { throw Отказ.аргументы }
        if let имя {
            guard !имя.isEmpty, имя.utf8.count <= 128,
                  имя.unicodeScalars.allSatisfy({ CharacterSet.alphanumerics.contains($0) || $0 == "_" || $0 == "-" })
            else { throw Отказ.аргументы }
            guard ячейки[имя] == nil else { throw Отказ.занято }
            guard ячейки.count < 256 else { throw Отказ.предел }
        } else if !действие && !(выход is any Encodable.Type) {
            throw Отказ.сохранить
        }

        var номер = 0
        func следующий<T>(_ тип: T.Type) throws -> T {
            номер += 1
            guard let текст = аргументы[String(номер)] else { throw Отказ.аргументы }
            let значение = try взять(тип, текст)
            if let владелец = значение as? any СостояниеВладенияAPI {
                guard !владелец.передано else { throw Отказ.ссылка }
            }
            return значение
        }
        let входы = (repeat try следующий((each Вход).self))
        guard номер + (имя == nil ? 0 : 1) == аргументы.count else { throw Отказ.аргументы }
        return входы
    }

    @MainActor mutating func вызвать<each Вход, Выход>(
        _ аргументы: [String: String], _ функция: @MainActor @Sendable (repeat each Вход) throws -> Выход, операция: String = ""
    ) throws -> String {
        let входы = try подготовить(аргументы, выход: Выход.self, типы: repeat (each Вход).self)
        try проверитьАрифметику(операция, repeat each входы)
        try проверитьСрез(операция, repeat each входы)
        try проверитьВектор(операция, repeat each входы)
        let исходная = try проверитьИндексы(операция, аргументы)
        defer {
            var номер = 0
            for вход in repeat each входы {
                номер += 1
                if let владелец = вход as? any СостояниеВладенияAPI, владелец.передано,
                   let ссылка = аргументы[String(номер)], ссылка.hasPrefix("@") {
                    ячейки.removeValue(forKey: String(ссылка.dropFirst(ссылка.hasPrefix("@!") ? 2 : 1)))
                }
            }
        }
        let результат: Выход
        do { результат = try функция(repeat each входы) }
        catch {
            let причина = error as NSError
            throw Сбой(домен: причина.domain, код: причина.code)
        }
        return try завершить(результат, имя: аргументы["сохранить"], исходная: исходная)
    }

    @MainActor mutating func ожидать<each Вход, Выход>(
        _ аргументы: [String: String], _ функция: @MainActor @Sendable (repeat each Вход) async throws -> Выход, операция: String = ""
    ) async throws -> String {
        let входы = try подготовить(аргументы, выход: Выход.self, типы: repeat (each Вход).self)
        let исходная = try проверитьИндексы(операция, аргументы)
        let результат: Выход
        do { результат = try await функция(repeat each входы) }
        catch {
            let причина = error as NSError
            throw Сбой(домен: причина.domain, код: причина.code)
        }
        return try завершить(результат, имя: аргументы["сохранить"], исходная: исходная)
    }

    private mutating func завершить<Выход>(_ результат: Выход, имя: String?, исходная: String?) throws -> String {
        if Выход.self == Void.self { return "null" }
        if let имя {
            let ссылка = try Self.строка("@" + имя)
            ячейки[имя] = Ячейка(значение: результат, строкаИндекса: исходная)
            return ссылка
        }
        guard let представление = результат as? any Encodable else { throw Отказ.результат }
        return try Self.строка(представление)
    }
}
private func полноеИмя(_ ключ: String) -> String {
    switch ключ {
    case "sha256:ecab4ada15f3b243ea77151797402c0b247fd55f967057f822d6e3a2f8a1a16c": return "Darwin.tcpstat.init(tcps_connattempt:UInt32,tcps_accepts:UInt32,tcps_connects:UInt32,tcps_drops:UInt32,tcps_conndrops:UInt32,tcps_closed:UInt32,tcps_segstimed:UInt32,tcps_rttupdated:UInt32,tcps_delack:UInt32,tcps_timeoutdrop:UInt32,tcps_rexmttimeo:UInt32,tcps_persisttimeo:UInt32,tcps_keeptimeo:UInt32,tcps_keepprobe:UInt32,tcps_keepdrops:UInt32,tcps_sndtotal:UInt32,tcps_sndpack:UInt32,tcps_sndbyte:UInt32,tcps_sndrexmitpack:UInt32,tcps_sndrexmitbyte:UInt32,tcps_sndacks:UInt32,tcps_sndprobe:UInt32,tcps_sndurg:UInt32,tcps_sndwinup:UInt32,tcps_sndctrl:UInt32,tcps_rcvtotal:UInt32,tcps_rcvpack:UInt32,tcps_rcvbyte:UInt32,tcps_rcvbadsum:UInt32,tcps_rcvbadoff:UInt32,tcps_rcvmemdrop:UInt32,tcps_rcvshort:UInt32,tcps_rcvduppack:UInt32,tcps_rcvdupbyte:UInt32,tcps_rcvpartduppack:UInt32,tcps_rcvpartdupbyte:UInt32,tcps_rcvoopack:UInt32,tcps_rcvoobyte:UInt32,tcps_rcvpackafterwin:UInt32,tcps_rcvbyteafterwin:UInt32,tcps_rcvafterclose:UInt32,tcps_rcvwinprobe:UInt32,tcps_rcvdupack:UInt32,tcps_rcvacktoomuch:UInt32,tcps_rcvackpack:UInt32,tcps_rcvackbyte:UInt32,tcps_rcvwinupd:UInt32,tcps_pawsdrop:UInt32,tcps_predack:UInt32,tcps_preddat:UInt32,tcps_cachedrtt:UInt32,tcps_cachedrttvar:UInt32,tcps_cachedssthresh:UInt32,tcps_usedrtt:UInt32,tcps_usedrttvar:UInt32,tcps_usedssthresh:UInt32,tcps_persistdrop:UInt32,tcps_badsyn:UInt32,tcps_mturesent:UInt32,tcps_listendrop:UInt32,tcps_synchallenge:UInt32,tcps_rstchallenge:UInt32,tcps_minmssdrops:UInt32,tcps_sndrexmitbad:UInt32,tcps_badrst:UInt32,tcps_sc_dropped:UInt32,tcps_sc_completed:UInt32,tcps_sc_aborted:UInt32,tcps_sc_sendcookie:UInt32,tcps_sc_recvcookie:UInt32,tcps_sack_recovery_episode:UInt32,tcps_sack_rexmits:UInt32,tcps_sack_rexmit_bytes:UInt32,tcps_sack_rcv_blocks:UInt32,tcps_sack_send_blocks:UInt32,tcps_sack_sboverflow:UInt32,tcps_rack_recovery_episode:UInt32,tcps_rack_reordering_timeout_recovery_episode:UInt32,tcps_rack_rexmits:UInt32,tcps_bg_rcvtotal:UInt32,tcps_rxtfindrop:UInt32,tcps_fcholdpacket:UInt32,tcps_limited_txt:UInt32,tcps_early_rexmt:UInt32,tcps_sack_ackadv:UInt32,tcps_rcv_swcsum:UInt32,tcps_rcv_swcsum_bytes:UInt32,tcps_rcv6_swcsum:UInt32,tcps_rcv6_swcsum_bytes:UInt32,tcps_snd_swcsum:UInt32,tcps_snd_swcsum_bytes:UInt32,tcps_snd6_swcsum:UInt32,tcps_snd6_swcsum_bytes:UInt32,tcps_invalid_mpcap:UInt32,tcps_invalid_joins:UInt32,tcps_mpcap_fallback:UInt32,tcps_join_fallback:UInt32,tcps_estab_fallback:UInt32,tcps_invalid_opt:UInt32,tcps_mp_reducedwin:UInt32,tcps_mp_badcsum:UInt32,tcps_mp_oodata:UInt32,tcps_mp_switches:UInt32,tcps_mp_rcvtotal:UInt32,tcps_mp_rcvbytes:UInt32,tcps_mp_sndpacks:UInt32,tcps_mp_sndbytes:UInt32,tcps_join_rxmts:UInt32,tcps_tailloss_rto:UInt32,tcps_reordered_pkts:UInt32,tcps_recovered_pkts:UInt32,tcps_pto:UInt32,tcps_rto_after_pto:UInt32,tcps_tlp_recovery:UInt32,tcps_tlp_recoverlastpkt:UInt32,tcps_ecn_client_success:UInt32,tcps_ecn_recv_ece:UInt32,tcps_ecn_sent_ece:UInt32,tcps_detect_reordering:UInt32,tcps_delay_recovery:UInt32,tcps_avoid_rxmt:UInt32,tcps_pto_in_recovery:UInt32,tcps_pmtudbh_reverted:UInt32,tcps_dsack_ackloss:UInt32,tcps_dsack_badrexmt:UInt32,tcps_dsack_sent:UInt32,tcps_dsack_recvd:UInt32,tcps_dsack_recvd_old:UInt32,tcps_mp_sel_rtt:UInt32,tcps_mp_sel_rto:UInt32,tcps_mp_num_probes:UInt32,tcps_mp_verdowngrade:UInt32,tcps_drop_after_sleep:UInt32,tcps_probe_if:UInt32,tcps_probe_if_conflict:UInt32,tcps_ecn_client_setup:UInt32,tcps_ecn_server_setup:UInt32,tcps_ecn_server_success:UInt32,tcps_ecn_ace_syn_not_ect:UInt32,tcps_ecn_ace_syn_ect1:UInt32,tcps_ecn_ace_syn_ect0:UInt32,tcps_ecn_ace_syn_ce:UInt32,tcps_ecn_lost_synack:UInt32,tcps_ecn_lost_syn:UInt32,tcps_ecn_not_supported:UInt32,tcps_ecn_recv_ce:UInt32,tcps_ecn_ace_recv_ce:UInt32,tcps_ecn_conn_recv_ce:UInt32,tcps_ecn_conn_recv_ece:UInt32,tcps_ecn_conn_plnoce:UInt32,tcps_ecn_conn_pl_ce:UInt32,tcps_ecn_conn_nopl_ce:UInt32,tcps_ecn_fallback_synloss:UInt32,tcps_ecn_fallback_reorder:UInt32,tcps_ecn_fallback_ce:UInt32,tcps_tfo_syn_data_rcv:UInt32,tcps_tfo_cookie_req_rcv:UInt32,tcps_tfo_cookie_sent:UInt32,tcps_tfo_cookie_invalid:UInt32,tcps_tfo_cookie_req:UInt32,tcps_tfo_cookie_rcv:UInt32,tcps_tfo_syn_data_sent:UInt32,tcps_tfo_syn_data_acked:UInt32,tcps_tfo_syn_loss:UInt32,tcps_tfo_blackhole:UInt32,tcps_tfo_cookie_wrong:UInt32,tcps_tfo_no_cookie_rcv:UInt32,tcps_tfo_heuristics_disable:UInt32,tcps_tfo_sndblackhole:UInt32,tcps_mss_to_default:UInt32,tcps_mss_to_medium:UInt32,tcps_mss_to_low:UInt32,tcps_ecn_fallback_droprst:UInt32,tcps_ecn_fallback_droprxmt:UInt32,tcps_ecn_fallback_synrst:UInt32,tcps_mptcp_rcvmemdrop:UInt32,tcps_mptcp_rcvduppack:UInt32,tcps_mptcp_rcvpackafterwin:UInt32,tcps_timer_drift_le_1_ms:UInt32,tcps_timer_drift_le_10_ms:UInt32,tcps_timer_drift_le_20_ms:UInt32,tcps_timer_drift_le_50_ms:UInt32,tcps_timer_drift_le_100_ms:UInt32,tcps_timer_drift_le_200_ms:UInt32,tcps_timer_drift_le_500_ms:UInt32,tcps_timer_drift_le_1000_ms:UInt32,tcps_timer_drift_gt_1000_ms:UInt32,tcps_mptcp_handover_attempt:UInt32,tcps_mptcp_interactive_attempt:UInt32,tcps_mptcp_aggregate_attempt:UInt32,tcps_mptcp_fp_handover_attempt:UInt32,tcps_mptcp_fp_interactive_attempt:UInt32,tcps_mptcp_fp_aggregate_attempt:UInt32,tcps_mptcp_heuristic_fallback:UInt32,tcps_mptcp_fp_heuristic_fallback:UInt32,tcps_mptcp_handover_success_wifi:UInt32,tcps_mptcp_handover_success_cell:UInt32,tcps_mptcp_interactive_success:UInt32,tcps_mptcp_aggregate_success:UInt32,tcps_mptcp_fp_handover_success_wifi:UInt32,tcps_mptcp_fp_handover_success_cell:UInt32,tcps_mptcp_fp_interactive_success:UInt32,tcps_mptcp_fp_aggregate_success:UInt32,tcps_mptcp_handover_cell_from_wifi:UInt32,tcps_mptcp_handover_wifi_from_cell:UInt32,tcps_mptcp_interactive_cell_from_wifi:UInt32,tcps_mptcp_handover_cell_bytes:UInt64,tcps_mptcp_interactive_cell_bytes:UInt64,tcps_mptcp_aggregate_cell_bytes:UInt64,tcps_mptcp_handover_all_bytes:UInt64,tcps_mptcp_interactive_all_bytes:UInt64,tcps_mptcp_aggregate_all_bytes:UInt64,tcps_mptcp_back_to_wifi:UInt32,tcps_mptcp_wifi_proxy:UInt32,tcps_mptcp_cell_proxy:UInt32,tcps_ka_offload_drops:UInt32,tcps_mptcp_triggered_cell:UInt32,tcps_fin_timeout_drops:UInt32,tcps_rst_dup_suppressed:UInt64,tcps_rst_not_suppressed:UInt64)"
    default: return ключ
    }
}
struct Запрос: Decodable {
    let id: String
    let операция: String
    let аргументы: [String: String]
}
struct Ответ: Encodable {
    let id: String
    let процесс = getpid()
    var результат: String?
    var ошибка: String?
    var сбой: ПамятьAPI.Сбой?
}
enum Отказ: Error { case поток }

func прочитать(_ имя: String) throws -> Запрос {
    var строка = Data()
    while true {
        let байт = getchar()
        if байт == 10 { break }
        guard байт != EOF, строка.count < 4096 else { throw Отказ.поток }
        строка.append(UInt8(байт))
    }
    let декодер = JSONDecoder()
    let запрос = try декодер.decode(Запрос.self, from: строка)
    guard полноеИмя(запрос.операция) == имя, !запрос.id.isEmpty else { throw Отказ.поток }

    return запрос
}

func обработать(_ имя: String, _ действие: ([String: String]) throws -> String) throws {
    let запрос = try прочитать(имя)
    try отправить(запрос, Result { try действие(запрос.аргументы) })
}

func отправить(_ запрос: Запрос, _ результат: Result<String, any Error>) throws {
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    var ответ = Ответ(id: запрос.id)
    do {
        ответ.результат = try результат.get()
    } catch let причина as ПамятьAPI.Сбой {
        ответ.ошибка = "ошибка-api"
        ответ.сбой = причина
    } catch let отказ as ПамятьAPI.Отказ {
        ответ.ошибка = отказ.rawValue
    }
    try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(ответ) + Data([10]))
}

@MainActor func выполнить<each Вход, Выход>(
    _ память: inout ПамятьAPI, _ имя: String, _ функция: @MainActor @Sendable (repeat each Вход) throws -> Выход
) throws {
    try обработать(имя) { try память.вызвать($0, функция, операция: имя) }
}

@MainActor func выполнитьОжидание<each Вход, Выход>(
    _ память: inout ПамятьAPI, _ имя: String, _ функция: @MainActor @Sendable (repeat each Вход) async throws -> Выход
) async throws {
    let запрос = try прочитать(имя)
    let результат: Result<String, any Error>
    do { результат = .success(try await память.ожидать(запрос.аргументы, функция, операция: имя)) }
    catch { результат = .failure(error) }
    try отправить(запрос, результат)
}

@MainActor func выполнитьИзменение<Первый, each Вход, Выход>(
    _ память: inout ПамятьAPI, _ имя: String,
    _ функция: @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход
) throws {
    try обработать(имя) { try память.изменить($0, функция, операция: имя) }
}

@MainActor func освободить(_ память: inout ПамятьAPI) throws {
    try обработать("освободить-значение") { try память.освободить($0) }
}
@MainActor func часть0(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.init(tcps_connattempt:UInt32,tcps_accepts:UInt32,tcps_connects:UInt32,tcps_drops:UInt32,tcps_conndrops:UInt32,tcps_closed:UInt32,tcps_segstimed:UInt32,tcps_rttupdated:UInt32,tcps_delack:UInt32,tcps_timeoutdrop:UInt32,tcps_rexmttimeo:UInt32,tcps_persisttimeo:UInt32,tcps_keeptimeo:UInt32,tcps_keepprobe:UInt32,tcps_keepdrops:UInt32,tcps_sndtotal:UInt32,tcps_sndpack:UInt32,tcps_sndbyte:UInt32,tcps_sndrexmitpack:UInt32,tcps_sndrexmitbyte:UInt32,tcps_sndacks:UInt32,tcps_sndprobe:UInt32,tcps_sndurg:UInt32,tcps_sndwinup:UInt32,tcps_sndctrl:UInt32,tcps_rcvtotal:UInt32,tcps_rcvpack:UInt32,tcps_rcvbyte:UInt32,tcps_rcvbadsum:UInt32,tcps_rcvbadoff:UInt32,tcps_rcvmemdrop:UInt32,tcps_rcvshort:UInt32,tcps_rcvduppack:UInt32,tcps_rcvdupbyte:UInt32,tcps_rcvpartduppack:UInt32,tcps_rcvpartdupbyte:UInt32,tcps_rcvoopack:UInt32,tcps_rcvoobyte:UInt32,tcps_rcvpackafterwin:UInt32,tcps_rcvbyteafterwin:UInt32,tcps_rcvafterclose:UInt32,tcps_rcvwinprobe:UInt32,tcps_rcvdupack:UInt32,tcps_rcvacktoomuch:UInt32,tcps_rcvackpack:UInt32,tcps_rcvackbyte:UInt32,tcps_rcvwinupd:UInt32,tcps_pawsdrop:UInt32,tcps_predack:UInt32,tcps_preddat:UInt32,tcps_cachedrtt:UInt32,tcps_cachedrttvar:UInt32,tcps_cachedssthresh:UInt32,tcps_usedrtt:UInt32,tcps_usedrttvar:UInt32,tcps_usedssthresh:UInt32,tcps_persistdrop:UInt32,tcps_badsyn:UInt32,tcps_mturesent:UInt32,tcps_listendrop:UInt32,tcps_synchallenge:UInt32,tcps_rstchallenge:UInt32,tcps_minmssdrops:UInt32,tcps_sndrexmitbad:UInt32,tcps_badrst:UInt32,tcps_sc_dropped:UInt32,tcps_sc_completed:UInt32,tcps_sc_aborted:UInt32,tcps_sc_sendcookie:UInt32,tcps_sc_recvcookie:UInt32,tcps_sack_recovery_episode:UInt32,tcps_sack_rexmits:UInt32,tcps_sack_rexmit_bytes:UInt32,tcps_sack_rcv_blocks:UInt32,tcps_sack_send_blocks:UInt32,tcps_sack_sboverflow:UInt32,tcps_rack_recovery_episode:UInt32,tcps_rack_reordering_timeout_recovery_episode:UInt32,tcps_rack_rexmits:UInt32,tcps_bg_rcvtotal:UInt32,tcps_rxtfindrop:UInt32,tcps_fcholdpacket:UInt32,tcps_limited_txt:UInt32,tcps_early_rexmt:UInt32,tcps_sack_ackadv:UInt32,tcps_rcv_swcsum:UInt32,tcps_rcv_swcsum_bytes:UInt32,tcps_rcv6_swcsum:UInt32,tcps_rcv6_swcsum_bytes:UInt32,tcps_snd_swcsum:UInt32,tcps_snd_swcsum_bytes:UInt32,tcps_snd6_swcsum:UInt32,tcps_snd6_swcsum_bytes:UInt32,tcps_invalid_mpcap:UInt32,tcps_invalid_joins:UInt32,tcps_mpcap_fallback:UInt32,tcps_join_fallback:UInt32,tcps_estab_fallback:UInt32,tcps_invalid_opt:UInt32,tcps_mp_reducedwin:UInt32,tcps_mp_badcsum:UInt32,tcps_mp_oodata:UInt32,tcps_mp_switches:UInt32,tcps_mp_rcvtotal:UInt32,tcps_mp_rcvbytes:UInt32,tcps_mp_sndpacks:UInt32,tcps_mp_sndbytes:UInt32,tcps_join_rxmts:UInt32,tcps_tailloss_rto:UInt32,tcps_reordered_pkts:UInt32,tcps_recovered_pkts:UInt32,tcps_pto:UInt32,tcps_rto_after_pto:UInt32,tcps_tlp_recovery:UInt32,tcps_tlp_recoverlastpkt:UInt32,tcps_ecn_client_success:UInt32,tcps_ecn_recv_ece:UInt32,tcps_ecn_sent_ece:UInt32,tcps_detect_reordering:UInt32,tcps_delay_recovery:UInt32,tcps_avoid_rxmt:UInt32,tcps_pto_in_recovery:UInt32,tcps_pmtudbh_reverted:UInt32,tcps_dsack_ackloss:UInt32,tcps_dsack_badrexmt:UInt32,tcps_dsack_sent:UInt32,tcps_dsack_recvd:UInt32,tcps_dsack_recvd_old:UInt32,tcps_mp_sel_rtt:UInt32,tcps_mp_sel_rto:UInt32,tcps_mp_num_probes:UInt32,tcps_mp_verdowngrade:UInt32,tcps_drop_after_sleep:UInt32,tcps_probe_if:UInt32,tcps_probe_if_conflict:UInt32,tcps_ecn_client_setup:UInt32,tcps_ecn_server_setup:UInt32,tcps_ecn_server_success:UInt32,tcps_ecn_ace_syn_not_ect:UInt32,tcps_ecn_ace_syn_ect1:UInt32,tcps_ecn_ace_syn_ect0:UInt32,tcps_ecn_ace_syn_ce:UInt32,tcps_ecn_lost_synack:UInt32,tcps_ecn_lost_syn:UInt32,tcps_ecn_not_supported:UInt32,tcps_ecn_recv_ce:UInt32,tcps_ecn_ace_recv_ce:UInt32,tcps_ecn_conn_recv_ce:UInt32,tcps_ecn_conn_recv_ece:UInt32,tcps_ecn_conn_plnoce:UInt32,tcps_ecn_conn_pl_ce:UInt32,tcps_ecn_conn_nopl_ce:UInt32,tcps_ecn_fallback_synloss:UInt32,tcps_ecn_fallback_reorder:UInt32,tcps_ecn_fallback_ce:UInt32,tcps_tfo_syn_data_rcv:UInt32,tcps_tfo_cookie_req_rcv:UInt32,tcps_tfo_cookie_sent:UInt32,tcps_tfo_cookie_invalid:UInt32,tcps_tfo_cookie_req:UInt32,tcps_tfo_cookie_rcv:UInt32,tcps_tfo_syn_data_sent:UInt32,tcps_tfo_syn_data_acked:UInt32,tcps_tfo_syn_loss:UInt32,tcps_tfo_blackhole:UInt32,tcps_tfo_cookie_wrong:UInt32,tcps_tfo_no_cookie_rcv:UInt32,tcps_tfo_heuristics_disable:UInt32,tcps_tfo_sndblackhole:UInt32,tcps_mss_to_default:UInt32,tcps_mss_to_medium:UInt32,tcps_mss_to_low:UInt32,tcps_ecn_fallback_droprst:UInt32,tcps_ecn_fallback_droprxmt:UInt32,tcps_ecn_fallback_synrst:UInt32,tcps_mptcp_rcvmemdrop:UInt32,tcps_mptcp_rcvduppack:UInt32,tcps_mptcp_rcvpackafterwin:UInt32,tcps_timer_drift_le_1_ms:UInt32,tcps_timer_drift_le_10_ms:UInt32,tcps_timer_drift_le_20_ms:UInt32,tcps_timer_drift_le_50_ms:UInt32,tcps_timer_drift_le_100_ms:UInt32,tcps_timer_drift_le_200_ms:UInt32,tcps_timer_drift_le_500_ms:UInt32,tcps_timer_drift_le_1000_ms:UInt32,tcps_timer_drift_gt_1000_ms:UInt32,tcps_mptcp_handover_attempt:UInt32,tcps_mptcp_interactive_attempt:UInt32,tcps_mptcp_aggregate_attempt:UInt32,tcps_mptcp_fp_handover_attempt:UInt32,tcps_mptcp_fp_interactive_attempt:UInt32,tcps_mptcp_fp_aggregate_attempt:UInt32,tcps_mptcp_heuristic_fallback:UInt32,tcps_mptcp_fp_heuristic_fallback:UInt32,tcps_mptcp_handover_success_wifi:UInt32,tcps_mptcp_handover_success_cell:UInt32,tcps_mptcp_interactive_success:UInt32,tcps_mptcp_aggregate_success:UInt32,tcps_mptcp_fp_handover_success_wifi:UInt32,tcps_mptcp_fp_handover_success_cell:UInt32,tcps_mptcp_fp_interactive_success:UInt32,tcps_mptcp_fp_aggregate_success:UInt32,tcps_mptcp_handover_cell_from_wifi:UInt32,tcps_mptcp_handover_wifi_from_cell:UInt32,tcps_mptcp_interactive_cell_from_wifi:UInt32,tcps_mptcp_handover_cell_bytes:UInt64,tcps_mptcp_interactive_cell_bytes:UInt64,tcps_mptcp_aggregate_cell_bytes:UInt64,tcps_mptcp_handover_all_bytes:UInt64,tcps_mptcp_interactive_all_bytes:UInt64,tcps_mptcp_aggregate_all_bytes:UInt64,tcps_mptcp_back_to_wifi:UInt32,tcps_mptcp_wifi_proxy:UInt32,tcps_mptcp_cell_proxy:UInt32,tcps_ka_offload_drops:UInt32,tcps_mptcp_triggered_cell:UInt32,tcps_fin_timeout_drops:UInt32,tcps_rst_dup_suppressed:UInt64,tcps_rst_not_suppressed:UInt64)", { tcpstat(tcps_connattempt: $0, tcps_accepts: $1, tcps_connects: $2, tcps_drops: $3, tcps_conndrops: $4, tcps_closed: $5, tcps_segstimed: $6, tcps_rttupdated: $7, tcps_delack: $8, tcps_timeoutdrop: $9, tcps_rexmttimeo: $10, tcps_persisttimeo: $11, tcps_keeptimeo: $12, tcps_keepprobe: $13, tcps_keepdrops: $14, tcps_sndtotal: $15, tcps_sndpack: $16, tcps_sndbyte: $17, tcps_sndrexmitpack: $18, tcps_sndrexmitbyte: $19, tcps_sndacks: $20, tcps_sndprobe: $21, tcps_sndurg: $22, tcps_sndwinup: $23, tcps_sndctrl: $24, tcps_rcvtotal: $25, tcps_rcvpack: $26, tcps_rcvbyte: $27, tcps_rcvbadsum: $28, tcps_rcvbadoff: $29, tcps_rcvmemdrop: $30, tcps_rcvshort: $31, tcps_rcvduppack: $32, tcps_rcvdupbyte: $33, tcps_rcvpartduppack: $34, tcps_rcvpartdupbyte: $35, tcps_rcvoopack: $36, tcps_rcvoobyte: $37, tcps_rcvpackafterwin: $38, tcps_rcvbyteafterwin: $39, tcps_rcvafterclose: $40, tcps_rcvwinprobe: $41, tcps_rcvdupack: $42, tcps_rcvacktoomuch: $43, tcps_rcvackpack: $44, tcps_rcvackbyte: $45, tcps_rcvwinupd: $46, tcps_pawsdrop: $47, tcps_predack: $48, tcps_preddat: $49, tcps_cachedrtt: $50, tcps_cachedrttvar: $51, tcps_cachedssthresh: $52, tcps_usedrtt: $53, tcps_usedrttvar: $54, tcps_usedssthresh: $55, tcps_persistdrop: $56, tcps_badsyn: $57, tcps_mturesent: $58, tcps_listendrop: $59, tcps_synchallenge: $60, tcps_rstchallenge: $61, tcps_minmssdrops: $62, tcps_sndrexmitbad: $63, tcps_badrst: $64, tcps_sc_dropped: $65, tcps_sc_completed: $66, tcps_sc_aborted: $67, tcps_sc_sendcookie: $68, tcps_sc_recvcookie: $69, tcps_sack_recovery_episode: $70, tcps_sack_rexmits: $71, tcps_sack_rexmit_bytes: $72, tcps_sack_rcv_blocks: $73, tcps_sack_send_blocks: $74, tcps_sack_sboverflow: $75, tcps_rack_recovery_episode: $76, tcps_rack_reordering_timeout_recovery_episode: $77, tcps_rack_rexmits: $78, tcps_bg_rcvtotal: $79, tcps_rxtfindrop: $80, tcps_fcholdpacket: $81, tcps_limited_txt: $82, tcps_early_rexmt: $83, tcps_sack_ackadv: $84, tcps_rcv_swcsum: $85, tcps_rcv_swcsum_bytes: $86, tcps_rcv6_swcsum: $87, tcps_rcv6_swcsum_bytes: $88, tcps_snd_swcsum: $89, tcps_snd_swcsum_bytes: $90, tcps_snd6_swcsum: $91, tcps_snd6_swcsum_bytes: $92, tcps_invalid_mpcap: $93, tcps_invalid_joins: $94, tcps_mpcap_fallback: $95, tcps_join_fallback: $96, tcps_estab_fallback: $97, tcps_invalid_opt: $98, tcps_mp_reducedwin: $99, tcps_mp_badcsum: $100, tcps_mp_oodata: $101, tcps_mp_switches: $102, tcps_mp_rcvtotal: $103, tcps_mp_rcvbytes: $104, tcps_mp_sndpacks: $105, tcps_mp_sndbytes: $106, tcps_join_rxmts: $107, tcps_tailloss_rto: $108, tcps_reordered_pkts: $109, tcps_recovered_pkts: $110, tcps_pto: $111, tcps_rto_after_pto: $112, tcps_tlp_recovery: $113, tcps_tlp_recoverlastpkt: $114, tcps_ecn_client_success: $115, tcps_ecn_recv_ece: $116, tcps_ecn_sent_ece: $117, tcps_detect_reordering: $118, tcps_delay_recovery: $119, tcps_avoid_rxmt: $120, tcps_pto_in_recovery: $121, tcps_pmtudbh_reverted: $122, tcps_dsack_ackloss: $123, tcps_dsack_badrexmt: $124, tcps_dsack_sent: $125, tcps_dsack_recvd: $126, tcps_dsack_recvd_old: $127, tcps_mp_sel_rtt: $128, tcps_mp_sel_rto: $129, tcps_mp_num_probes: $130, tcps_mp_verdowngrade: $131, tcps_drop_after_sleep: $132, tcps_probe_if: $133, tcps_probe_if_conflict: $134, tcps_ecn_client_setup: $135, tcps_ecn_server_setup: $136, tcps_ecn_server_success: $137, tcps_ecn_ace_syn_not_ect: $138, tcps_ecn_ace_syn_ect1: $139, tcps_ecn_ace_syn_ect0: $140, tcps_ecn_ace_syn_ce: $141, tcps_ecn_lost_synack: $142, tcps_ecn_lost_syn: $143, tcps_ecn_not_supported: $144, tcps_ecn_recv_ce: $145, tcps_ecn_ace_recv_ce: $146, tcps_ecn_conn_recv_ce: $147, tcps_ecn_conn_recv_ece: $148, tcps_ecn_conn_plnoce: $149, tcps_ecn_conn_pl_ce: $150, tcps_ecn_conn_nopl_ce: $151, tcps_ecn_fallback_synloss: $152, tcps_ecn_fallback_reorder: $153, tcps_ecn_fallback_ce: $154, tcps_tfo_syn_data_rcv: $155, tcps_tfo_cookie_req_rcv: $156, tcps_tfo_cookie_sent: $157, tcps_tfo_cookie_invalid: $158, tcps_tfo_cookie_req: $159, tcps_tfo_cookie_rcv: $160, tcps_tfo_syn_data_sent: $161, tcps_tfo_syn_data_acked: $162, tcps_tfo_syn_loss: $163, tcps_tfo_blackhole: $164, tcps_tfo_cookie_wrong: $165, tcps_tfo_no_cookie_rcv: $166, tcps_tfo_heuristics_disable: $167, tcps_tfo_sndblackhole: $168, tcps_mss_to_default: $169, tcps_mss_to_medium: $170, tcps_mss_to_low: $171, tcps_ecn_fallback_droprst: $172, tcps_ecn_fallback_droprxmt: $173, tcps_ecn_fallback_synrst: $174, tcps_mptcp_rcvmemdrop: $175, tcps_mptcp_rcvduppack: $176, tcps_mptcp_rcvpackafterwin: $177, tcps_timer_drift_le_1_ms: $178, tcps_timer_drift_le_10_ms: $179, tcps_timer_drift_le_20_ms: $180, tcps_timer_drift_le_50_ms: $181, tcps_timer_drift_le_100_ms: $182, tcps_timer_drift_le_200_ms: $183, tcps_timer_drift_le_500_ms: $184, tcps_timer_drift_le_1000_ms: $185, tcps_timer_drift_gt_1000_ms: $186, tcps_mptcp_handover_attempt: $187, tcps_mptcp_interactive_attempt: $188, tcps_mptcp_aggregate_attempt: $189, tcps_mptcp_fp_handover_attempt: $190, tcps_mptcp_fp_interactive_attempt: $191, tcps_mptcp_fp_aggregate_attempt: $192, tcps_mptcp_heuristic_fallback: $193, tcps_mptcp_fp_heuristic_fallback: $194, tcps_mptcp_handover_success_wifi: $195, tcps_mptcp_handover_success_cell: $196, tcps_mptcp_interactive_success: $197, tcps_mptcp_aggregate_success: $198, tcps_mptcp_fp_handover_success_wifi: $199, tcps_mptcp_fp_handover_success_cell: $200, tcps_mptcp_fp_interactive_success: $201, tcps_mptcp_fp_aggregate_success: $202, tcps_mptcp_handover_cell_from_wifi: $203, tcps_mptcp_handover_wifi_from_cell: $204, tcps_mptcp_interactive_cell_from_wifi: $205, tcps_mptcp_handover_cell_bytes: $206, tcps_mptcp_interactive_cell_bytes: $207, tcps_mptcp_aggregate_cell_bytes: $208, tcps_mptcp_handover_all_bytes: $209, tcps_mptcp_interactive_all_bytes: $210, tcps_mptcp_aggregate_all_bytes: $211, tcps_mptcp_back_to_wifi: $212, tcps_mptcp_wifi_proxy: $213, tcps_mptcp_cell_proxy: $214, tcps_ka_offload_drops: $215, tcps_mptcp_triggered_cell: $216, tcps_fin_timeout_drops: $217, tcps_rst_dup_suppressed: $218, tcps_rst_not_suppressed: $219) } as @Sendable (UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt64, UInt64, UInt64, UInt64, UInt64, UInt64, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt64, UInt64) -> tcpstat)
    } else {
        try обработать("Darwin.tcpstat.init(tcps_connattempt:UInt32,tcps_accepts:UInt32,tcps_connects:UInt32,tcps_drops:UInt32,tcps_conndrops:UInt32,tcps_closed:UInt32,tcps_segstimed:UInt32,tcps_rttupdated:UInt32,tcps_delack:UInt32,tcps_timeoutdrop:UInt32,tcps_rexmttimeo:UInt32,tcps_persisttimeo:UInt32,tcps_keeptimeo:UInt32,tcps_keepprobe:UInt32,tcps_keepdrops:UInt32,tcps_sndtotal:UInt32,tcps_sndpack:UInt32,tcps_sndbyte:UInt32,tcps_sndrexmitpack:UInt32,tcps_sndrexmitbyte:UInt32,tcps_sndacks:UInt32,tcps_sndprobe:UInt32,tcps_sndurg:UInt32,tcps_sndwinup:UInt32,tcps_sndctrl:UInt32,tcps_rcvtotal:UInt32,tcps_rcvpack:UInt32,tcps_rcvbyte:UInt32,tcps_rcvbadsum:UInt32,tcps_rcvbadoff:UInt32,tcps_rcvmemdrop:UInt32,tcps_rcvshort:UInt32,tcps_rcvduppack:UInt32,tcps_rcvdupbyte:UInt32,tcps_rcvpartduppack:UInt32,tcps_rcvpartdupbyte:UInt32,tcps_rcvoopack:UInt32,tcps_rcvoobyte:UInt32,tcps_rcvpackafterwin:UInt32,tcps_rcvbyteafterwin:UInt32,tcps_rcvafterclose:UInt32,tcps_rcvwinprobe:UInt32,tcps_rcvdupack:UInt32,tcps_rcvacktoomuch:UInt32,tcps_rcvackpack:UInt32,tcps_rcvackbyte:UInt32,tcps_rcvwinupd:UInt32,tcps_pawsdrop:UInt32,tcps_predack:UInt32,tcps_preddat:UInt32,tcps_cachedrtt:UInt32,tcps_cachedrttvar:UInt32,tcps_cachedssthresh:UInt32,tcps_usedrtt:UInt32,tcps_usedrttvar:UInt32,tcps_usedssthresh:UInt32,tcps_persistdrop:UInt32,tcps_badsyn:UInt32,tcps_mturesent:UInt32,tcps_listendrop:UInt32,tcps_synchallenge:UInt32,tcps_rstchallenge:UInt32,tcps_minmssdrops:UInt32,tcps_sndrexmitbad:UInt32,tcps_badrst:UInt32,tcps_sc_dropped:UInt32,tcps_sc_completed:UInt32,tcps_sc_aborted:UInt32,tcps_sc_sendcookie:UInt32,tcps_sc_recvcookie:UInt32,tcps_sack_recovery_episode:UInt32,tcps_sack_rexmits:UInt32,tcps_sack_rexmit_bytes:UInt32,tcps_sack_rcv_blocks:UInt32,tcps_sack_send_blocks:UInt32,tcps_sack_sboverflow:UInt32,tcps_rack_recovery_episode:UInt32,tcps_rack_reordering_timeout_recovery_episode:UInt32,tcps_rack_rexmits:UInt32,tcps_bg_rcvtotal:UInt32,tcps_rxtfindrop:UInt32,tcps_fcholdpacket:UInt32,tcps_limited_txt:UInt32,tcps_early_rexmt:UInt32,tcps_sack_ackadv:UInt32,tcps_rcv_swcsum:UInt32,tcps_rcv_swcsum_bytes:UInt32,tcps_rcv6_swcsum:UInt32,tcps_rcv6_swcsum_bytes:UInt32,tcps_snd_swcsum:UInt32,tcps_snd_swcsum_bytes:UInt32,tcps_snd6_swcsum:UInt32,tcps_snd6_swcsum_bytes:UInt32,tcps_invalid_mpcap:UInt32,tcps_invalid_joins:UInt32,tcps_mpcap_fallback:UInt32,tcps_join_fallback:UInt32,tcps_estab_fallback:UInt32,tcps_invalid_opt:UInt32,tcps_mp_reducedwin:UInt32,tcps_mp_badcsum:UInt32,tcps_mp_oodata:UInt32,tcps_mp_switches:UInt32,tcps_mp_rcvtotal:UInt32,tcps_mp_rcvbytes:UInt32,tcps_mp_sndpacks:UInt32,tcps_mp_sndbytes:UInt32,tcps_join_rxmts:UInt32,tcps_tailloss_rto:UInt32,tcps_reordered_pkts:UInt32,tcps_recovered_pkts:UInt32,tcps_pto:UInt32,tcps_rto_after_pto:UInt32,tcps_tlp_recovery:UInt32,tcps_tlp_recoverlastpkt:UInt32,tcps_ecn_client_success:UInt32,tcps_ecn_recv_ece:UInt32,tcps_ecn_sent_ece:UInt32,tcps_detect_reordering:UInt32,tcps_delay_recovery:UInt32,tcps_avoid_rxmt:UInt32,tcps_pto_in_recovery:UInt32,tcps_pmtudbh_reverted:UInt32,tcps_dsack_ackloss:UInt32,tcps_dsack_badrexmt:UInt32,tcps_dsack_sent:UInt32,tcps_dsack_recvd:UInt32,tcps_dsack_recvd_old:UInt32,tcps_mp_sel_rtt:UInt32,tcps_mp_sel_rto:UInt32,tcps_mp_num_probes:UInt32,tcps_mp_verdowngrade:UInt32,tcps_drop_after_sleep:UInt32,tcps_probe_if:UInt32,tcps_probe_if_conflict:UInt32,tcps_ecn_client_setup:UInt32,tcps_ecn_server_setup:UInt32,tcps_ecn_server_success:UInt32,tcps_ecn_ace_syn_not_ect:UInt32,tcps_ecn_ace_syn_ect1:UInt32,tcps_ecn_ace_syn_ect0:UInt32,tcps_ecn_ace_syn_ce:UInt32,tcps_ecn_lost_synack:UInt32,tcps_ecn_lost_syn:UInt32,tcps_ecn_not_supported:UInt32,tcps_ecn_recv_ce:UInt32,tcps_ecn_ace_recv_ce:UInt32,tcps_ecn_conn_recv_ce:UInt32,tcps_ecn_conn_recv_ece:UInt32,tcps_ecn_conn_plnoce:UInt32,tcps_ecn_conn_pl_ce:UInt32,tcps_ecn_conn_nopl_ce:UInt32,tcps_ecn_fallback_synloss:UInt32,tcps_ecn_fallback_reorder:UInt32,tcps_ecn_fallback_ce:UInt32,tcps_tfo_syn_data_rcv:UInt32,tcps_tfo_cookie_req_rcv:UInt32,tcps_tfo_cookie_sent:UInt32,tcps_tfo_cookie_invalid:UInt32,tcps_tfo_cookie_req:UInt32,tcps_tfo_cookie_rcv:UInt32,tcps_tfo_syn_data_sent:UInt32,tcps_tfo_syn_data_acked:UInt32,tcps_tfo_syn_loss:UInt32,tcps_tfo_blackhole:UInt32,tcps_tfo_cookie_wrong:UInt32,tcps_tfo_no_cookie_rcv:UInt32,tcps_tfo_heuristics_disable:UInt32,tcps_tfo_sndblackhole:UInt32,tcps_mss_to_default:UInt32,tcps_mss_to_medium:UInt32,tcps_mss_to_low:UInt32,tcps_ecn_fallback_droprst:UInt32,tcps_ecn_fallback_droprxmt:UInt32,tcps_ecn_fallback_synrst:UInt32,tcps_mptcp_rcvmemdrop:UInt32,tcps_mptcp_rcvduppack:UInt32,tcps_mptcp_rcvpackafterwin:UInt32,tcps_timer_drift_le_1_ms:UInt32,tcps_timer_drift_le_10_ms:UInt32,tcps_timer_drift_le_20_ms:UInt32,tcps_timer_drift_le_50_ms:UInt32,tcps_timer_drift_le_100_ms:UInt32,tcps_timer_drift_le_200_ms:UInt32,tcps_timer_drift_le_500_ms:UInt32,tcps_timer_drift_le_1000_ms:UInt32,tcps_timer_drift_gt_1000_ms:UInt32,tcps_mptcp_handover_attempt:UInt32,tcps_mptcp_interactive_attempt:UInt32,tcps_mptcp_aggregate_attempt:UInt32,tcps_mptcp_fp_handover_attempt:UInt32,tcps_mptcp_fp_interactive_attempt:UInt32,tcps_mptcp_fp_aggregate_attempt:UInt32,tcps_mptcp_heuristic_fallback:UInt32,tcps_mptcp_fp_heuristic_fallback:UInt32,tcps_mptcp_handover_success_wifi:UInt32,tcps_mptcp_handover_success_cell:UInt32,tcps_mptcp_interactive_success:UInt32,tcps_mptcp_aggregate_success:UInt32,tcps_mptcp_fp_handover_success_wifi:UInt32,tcps_mptcp_fp_handover_success_cell:UInt32,tcps_mptcp_fp_interactive_success:UInt32,tcps_mptcp_fp_aggregate_success:UInt32,tcps_mptcp_handover_cell_from_wifi:UInt32,tcps_mptcp_handover_wifi_from_cell:UInt32,tcps_mptcp_interactive_cell_from_wifi:UInt32,tcps_mptcp_handover_cell_bytes:UInt64,tcps_mptcp_interactive_cell_bytes:UInt64,tcps_mptcp_aggregate_cell_bytes:UInt64,tcps_mptcp_handover_all_bytes:UInt64,tcps_mptcp_interactive_all_bytes:UInt64,tcps_mptcp_aggregate_all_bytes:UInt64,tcps_mptcp_back_to_wifi:UInt32,tcps_mptcp_wifi_proxy:UInt32,tcps_mptcp_cell_proxy:UInt32,tcps_ka_offload_drops:UInt32,tcps_mptcp_triggered_cell:UInt32,tcps_fin_timeout_drops:UInt32,tcps_rst_dup_suppressed:UInt64,tcps_rst_not_suppressed:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.init(tcps_connattempt:UInt32,tcps_accepts:UInt32,tcps_connects:UInt32,tcps_drops:UInt32,tcps_conndrops:UInt32,tcps_closed:UInt32,tcps_segstimed:UInt32,tcps_rttupdated:UInt32,tcps_delack:UInt32,tcps_timeoutdrop:UInt32,tcps_rexmttimeo:UInt32,tcps_persisttimeo:UInt32,tcps_keeptimeo:UInt32,tcps_keepprobe:UInt32,tcps_keepdrops:UInt32,tcps_sndtotal:UInt32,tcps_sndpack:UInt32,tcps_sndbyte:UInt32,tcps_sndrexmitpack:UInt32,tcps_sndrexmitbyte:UInt32,tcps_sndacks:UInt32,tcps_sndprobe:UInt32,tcps_sndurg:UInt32,tcps_sndwinup:UInt32,tcps_sndctrl:UInt32,tcps_rcvtotal:UInt32,tcps_rcvpack:UInt32,tcps_rcvbyte:UInt32,tcps_rcvbadsum:UInt32,tcps_rcvbadoff:UInt32,tcps_rcvmemdrop:UInt32,tcps_rcvshort:UInt32,tcps_rcvduppack:UInt32,tcps_rcvdupbyte:UInt32,tcps_rcvpartduppack:UInt32,tcps_rcvpartdupbyte:UInt32,tcps_rcvoopack:UInt32,tcps_rcvoobyte:UInt32,tcps_rcvpackafterwin:UInt32,tcps_rcvbyteafterwin:UInt32,tcps_rcvafterclose:UInt32,tcps_rcvwinprobe:UInt32,tcps_rcvdupack:UInt32,tcps_rcvacktoomuch:UInt32,tcps_rcvackpack:UInt32,tcps_rcvackbyte:UInt32,tcps_rcvwinupd:UInt32,tcps_pawsdrop:UInt32,tcps_predack:UInt32,tcps_preddat:UInt32,tcps_cachedrtt:UInt32,tcps_cachedrttvar:UInt32,tcps_cachedssthresh:UInt32,tcps_usedrtt:UInt32,tcps_usedrttvar:UInt32,tcps_usedssthresh:UInt32,tcps_persistdrop:UInt32,tcps_badsyn:UInt32,tcps_mturesent:UInt32,tcps_listendrop:UInt32,tcps_synchallenge:UInt32,tcps_rstchallenge:UInt32,tcps_minmssdrops:UInt32,tcps_sndrexmitbad:UInt32,tcps_badrst:UInt32,tcps_sc_dropped:UInt32,tcps_sc_completed:UInt32,tcps_sc_aborted:UInt32,tcps_sc_sendcookie:UInt32,tcps_sc_recvcookie:UInt32,tcps_sack_recovery_episode:UInt32,tcps_sack_rexmits:UInt32,tcps_sack_rexmit_bytes:UInt32,tcps_sack_rcv_blocks:UInt32,tcps_sack_send_blocks:UInt32,tcps_sack_sboverflow:UInt32,tcps_rack_recovery_episode:UInt32,tcps_rack_reordering_timeout_recovery_episode:UInt32,tcps_rack_rexmits:UInt32,tcps_bg_rcvtotal:UInt32,tcps_rxtfindrop:UInt32,tcps_fcholdpacket:UInt32,tcps_limited_txt:UInt32,tcps_early_rexmt:UInt32,tcps_sack_ackadv:UInt32,tcps_rcv_swcsum:UInt32,tcps_rcv_swcsum_bytes:UInt32,tcps_rcv6_swcsum:UInt32,tcps_rcv6_swcsum_bytes:UInt32,tcps_snd_swcsum:UInt32,tcps_snd_swcsum_bytes:UInt32,tcps_snd6_swcsum:UInt32,tcps_snd6_swcsum_bytes:UInt32,tcps_invalid_mpcap:UInt32,tcps_invalid_joins:UInt32,tcps_mpcap_fallback:UInt32,tcps_join_fallback:UInt32,tcps_estab_fallback:UInt32,tcps_invalid_opt:UInt32,tcps_mp_reducedwin:UInt32,tcps_mp_badcsum:UInt32,tcps_mp_oodata:UInt32,tcps_mp_switches:UInt32,tcps_mp_rcvtotal:UInt32,tcps_mp_rcvbytes:UInt32,tcps_mp_sndpacks:UInt32,tcps_mp_sndbytes:UInt32,tcps_join_rxmts:UInt32,tcps_tailloss_rto:UInt32,tcps_reordered_pkts:UInt32,tcps_recovered_pkts:UInt32,tcps_pto:UInt32,tcps_rto_after_pto:UInt32,tcps_tlp_recovery:UInt32,tcps_tlp_recoverlastpkt:UInt32,tcps_ecn_client_success:UInt32,tcps_ecn_recv_ece:UInt32,tcps_ecn_sent_ece:UInt32,tcps_detect_reordering:UInt32,tcps_delay_recovery:UInt32,tcps_avoid_rxmt:UInt32,tcps_pto_in_recovery:UInt32,tcps_pmtudbh_reverted:UInt32,tcps_dsack_ackloss:UInt32,tcps_dsack_badrexmt:UInt32,tcps_dsack_sent:UInt32,tcps_dsack_recvd:UInt32,tcps_dsack_recvd_old:UInt32,tcps_mp_sel_rtt:UInt32,tcps_mp_sel_rto:UInt32,tcps_mp_num_probes:UInt32,tcps_mp_verdowngrade:UInt32,tcps_drop_after_sleep:UInt32,tcps_probe_if:UInt32,tcps_probe_if_conflict:UInt32,tcps_ecn_client_setup:UInt32,tcps_ecn_server_setup:UInt32,tcps_ecn_server_success:UInt32,tcps_ecn_ace_syn_not_ect:UInt32,tcps_ecn_ace_syn_ect1:UInt32,tcps_ecn_ace_syn_ect0:UInt32,tcps_ecn_ace_syn_ce:UInt32,tcps_ecn_lost_synack:UInt32,tcps_ecn_lost_syn:UInt32,tcps_ecn_not_supported:UInt32,tcps_ecn_recv_ce:UInt32,tcps_ecn_ace_recv_ce:UInt32,tcps_ecn_conn_recv_ce:UInt32,tcps_ecn_conn_recv_ece:UInt32,tcps_ecn_conn_plnoce:UInt32,tcps_ecn_conn_pl_ce:UInt32,tcps_ecn_conn_nopl_ce:UInt32,tcps_ecn_fallback_synloss:UInt32,tcps_ecn_fallback_reorder:UInt32,tcps_ecn_fallback_ce:UInt32,tcps_tfo_syn_data_rcv:UInt32,tcps_tfo_cookie_req_rcv:UInt32,tcps_tfo_cookie_sent:UInt32,tcps_tfo_cookie_invalid:UInt32,tcps_tfo_cookie_req:UInt32,tcps_tfo_cookie_rcv:UInt32,tcps_tfo_syn_data_sent:UInt32,tcps_tfo_syn_data_acked:UInt32,tcps_tfo_syn_loss:UInt32,tcps_tfo_blackhole:UInt32,tcps_tfo_cookie_wrong:UInt32,tcps_tfo_no_cookie_rcv:UInt32,tcps_tfo_heuristics_disable:UInt32,tcps_tfo_sndblackhole:UInt32,tcps_mss_to_default:UInt32,tcps_mss_to_medium:UInt32,tcps_mss_to_low:UInt32,tcps_ecn_fallback_droprst:UInt32,tcps_ecn_fallback_droprxmt:UInt32,tcps_ecn_fallback_synrst:UInt32,tcps_mptcp_rcvmemdrop:UInt32,tcps_mptcp_rcvduppack:UInt32,tcps_mptcp_rcvpackafterwin:UInt32,tcps_timer_drift_le_1_ms:UInt32,tcps_timer_drift_le_10_ms:UInt32,tcps_timer_drift_le_20_ms:UInt32,tcps_timer_drift_le_50_ms:UInt32,tcps_timer_drift_le_100_ms:UInt32,tcps_timer_drift_le_200_ms:UInt32,tcps_timer_drift_le_500_ms:UInt32,tcps_timer_drift_le_1000_ms:UInt32,tcps_timer_drift_gt_1000_ms:UInt32,tcps_mptcp_handover_attempt:UInt32,tcps_mptcp_interactive_attempt:UInt32,tcps_mptcp_aggregate_attempt:UInt32,tcps_mptcp_fp_handover_attempt:UInt32,tcps_mptcp_fp_interactive_attempt:UInt32,tcps_mptcp_fp_aggregate_attempt:UInt32,tcps_mptcp_heuristic_fallback:UInt32,tcps_mptcp_fp_heuristic_fallback:UInt32,tcps_mptcp_handover_success_wifi:UInt32,tcps_mptcp_handover_success_cell:UInt32,tcps_mptcp_interactive_success:UInt32,tcps_mptcp_aggregate_success:UInt32,tcps_mptcp_fp_handover_success_wifi:UInt32,tcps_mptcp_fp_handover_success_cell:UInt32,tcps_mptcp_fp_interactive_success:UInt32,tcps_mptcp_fp_aggregate_success:UInt32,tcps_mptcp_handover_cell_from_wifi:UInt32,tcps_mptcp_handover_wifi_from_cell:UInt32,tcps_mptcp_interactive_cell_from_wifi:UInt32,tcps_mptcp_handover_cell_bytes:UInt64,tcps_mptcp_interactive_cell_bytes:UInt64,tcps_mptcp_aggregate_cell_bytes:UInt64,tcps_mptcp_handover_all_bytes:UInt64,tcps_mptcp_interactive_all_bytes:UInt64,tcps_mptcp_aggregate_all_bytes:UInt64,tcps_mptcp_back_to_wifi:UInt32,tcps_mptcp_wifi_proxy:UInt32,tcps_mptcp_cell_proxy:UInt32,tcps_ka_offload_drops:UInt32,tcps_mptcp_triggered_cell:UInt32,tcps_fin_timeout_drops:UInt32,tcps_rst_dup_suppressed:UInt64,tcps_rst_not_suppressed:UInt64)", { tcpstat(tcps_connattempt: $0, tcps_accepts: $1, tcps_connects: $2, tcps_drops: $3, tcps_conndrops: $4, tcps_closed: $5, tcps_segstimed: $6, tcps_rttupdated: $7, tcps_delack: $8, tcps_timeoutdrop: $9, tcps_rexmttimeo: $10, tcps_persisttimeo: $11, tcps_keeptimeo: $12, tcps_keepprobe: $13, tcps_keepdrops: $14, tcps_sndtotal: $15, tcps_sndpack: $16, tcps_sndbyte: $17, tcps_sndrexmitpack: $18, tcps_sndrexmitbyte: $19, tcps_sndacks: $20, tcps_sndprobe: $21, tcps_sndurg: $22, tcps_sndwinup: $23, tcps_sndctrl: $24, tcps_rcvtotal: $25, tcps_rcvpack: $26, tcps_rcvbyte: $27, tcps_rcvbadsum: $28, tcps_rcvbadoff: $29, tcps_rcvmemdrop: $30, tcps_rcvshort: $31, tcps_rcvduppack: $32, tcps_rcvdupbyte: $33, tcps_rcvpartduppack: $34, tcps_rcvpartdupbyte: $35, tcps_rcvoopack: $36, tcps_rcvoobyte: $37, tcps_rcvpackafterwin: $38, tcps_rcvbyteafterwin: $39, tcps_rcvafterclose: $40, tcps_rcvwinprobe: $41, tcps_rcvdupack: $42, tcps_rcvacktoomuch: $43, tcps_rcvackpack: $44, tcps_rcvackbyte: $45, tcps_rcvwinupd: $46, tcps_pawsdrop: $47, tcps_predack: $48, tcps_preddat: $49, tcps_cachedrtt: $50, tcps_cachedrttvar: $51, tcps_cachedssthresh: $52, tcps_usedrtt: $53, tcps_usedrttvar: $54, tcps_usedssthresh: $55, tcps_persistdrop: $56, tcps_badsyn: $57, tcps_mturesent: $58, tcps_listendrop: $59, tcps_synchallenge: $60, tcps_rstchallenge: $61, tcps_minmssdrops: $62, tcps_sndrexmitbad: $63, tcps_badrst: $64, tcps_sc_dropped: $65, tcps_sc_completed: $66, tcps_sc_aborted: $67, tcps_sc_sendcookie: $68, tcps_sc_recvcookie: $69, tcps_sack_recovery_episode: $70, tcps_sack_rexmits: $71, tcps_sack_rexmit_bytes: $72, tcps_sack_rcv_blocks: $73, tcps_sack_send_blocks: $74, tcps_sack_sboverflow: $75, tcps_rack_recovery_episode: $76, tcps_rack_reordering_timeout_recovery_episode: $77, tcps_rack_rexmits: $78, tcps_bg_rcvtotal: $79, tcps_rxtfindrop: $80, tcps_fcholdpacket: $81, tcps_limited_txt: $82, tcps_early_rexmt: $83, tcps_sack_ackadv: $84, tcps_rcv_swcsum: $85, tcps_rcv_swcsum_bytes: $86, tcps_rcv6_swcsum: $87, tcps_rcv6_swcsum_bytes: $88, tcps_snd_swcsum: $89, tcps_snd_swcsum_bytes: $90, tcps_snd6_swcsum: $91, tcps_snd6_swcsum_bytes: $92, tcps_invalid_mpcap: $93, tcps_invalid_joins: $94, tcps_mpcap_fallback: $95, tcps_join_fallback: $96, tcps_estab_fallback: $97, tcps_invalid_opt: $98, tcps_mp_reducedwin: $99, tcps_mp_badcsum: $100, tcps_mp_oodata: $101, tcps_mp_switches: $102, tcps_mp_rcvtotal: $103, tcps_mp_rcvbytes: $104, tcps_mp_sndpacks: $105, tcps_mp_sndbytes: $106, tcps_join_rxmts: $107, tcps_tailloss_rto: $108, tcps_reordered_pkts: $109, tcps_recovered_pkts: $110, tcps_pto: $111, tcps_rto_after_pto: $112, tcps_tlp_recovery: $113, tcps_tlp_recoverlastpkt: $114, tcps_ecn_client_success: $115, tcps_ecn_recv_ece: $116, tcps_ecn_sent_ece: $117, tcps_detect_reordering: $118, tcps_delay_recovery: $119, tcps_avoid_rxmt: $120, tcps_pto_in_recovery: $121, tcps_pmtudbh_reverted: $122, tcps_dsack_ackloss: $123, tcps_dsack_badrexmt: $124, tcps_dsack_sent: $125, tcps_dsack_recvd: $126, tcps_dsack_recvd_old: $127, tcps_mp_sel_rtt: $128, tcps_mp_sel_rto: $129, tcps_mp_num_probes: $130, tcps_mp_verdowngrade: $131, tcps_drop_after_sleep: $132, tcps_probe_if: $133, tcps_probe_if_conflict: $134, tcps_ecn_client_setup: $135, tcps_ecn_server_setup: $136, tcps_ecn_server_success: $137, tcps_ecn_ace_syn_not_ect: $138, tcps_ecn_ace_syn_ect1: $139, tcps_ecn_ace_syn_ect0: $140, tcps_ecn_ace_syn_ce: $141, tcps_ecn_lost_synack: $142, tcps_ecn_lost_syn: $143, tcps_ecn_not_supported: $144, tcps_ecn_recv_ce: $145, tcps_ecn_ace_recv_ce: $146, tcps_ecn_conn_recv_ce: $147, tcps_ecn_conn_recv_ece: $148, tcps_ecn_conn_plnoce: $149, tcps_ecn_conn_pl_ce: $150, tcps_ecn_conn_nopl_ce: $151, tcps_ecn_fallback_synloss: $152, tcps_ecn_fallback_reorder: $153, tcps_ecn_fallback_ce: $154, tcps_tfo_syn_data_rcv: $155, tcps_tfo_cookie_req_rcv: $156, tcps_tfo_cookie_sent: $157, tcps_tfo_cookie_invalid: $158, tcps_tfo_cookie_req: $159, tcps_tfo_cookie_rcv: $160, tcps_tfo_syn_data_sent: $161, tcps_tfo_syn_data_acked: $162, tcps_tfo_syn_loss: $163, tcps_tfo_blackhole: $164, tcps_tfo_cookie_wrong: $165, tcps_tfo_no_cookie_rcv: $166, tcps_tfo_heuristics_disable: $167, tcps_tfo_sndblackhole: $168, tcps_mss_to_default: $169, tcps_mss_to_medium: $170, tcps_mss_to_low: $171, tcps_ecn_fallback_droprst: $172, tcps_ecn_fallback_droprxmt: $173, tcps_ecn_fallback_synrst: $174, tcps_mptcp_rcvmemdrop: $175, tcps_mptcp_rcvduppack: $176, tcps_mptcp_rcvpackafterwin: $177, tcps_timer_drift_le_1_ms: $178, tcps_timer_drift_le_10_ms: $179, tcps_timer_drift_le_20_ms: $180, tcps_timer_drift_le_50_ms: $181, tcps_timer_drift_le_100_ms: $182, tcps_timer_drift_le_200_ms: $183, tcps_timer_drift_le_500_ms: $184, tcps_timer_drift_le_1000_ms: $185, tcps_timer_drift_gt_1000_ms: $186, tcps_mptcp_handover_attempt: $187, tcps_mptcp_interactive_attempt: $188, tcps_mptcp_aggregate_attempt: $189, tcps_mptcp_fp_handover_attempt: $190, tcps_mptcp_fp_interactive_attempt: $191, tcps_mptcp_fp_aggregate_attempt: $192, tcps_mptcp_heuristic_fallback: $193, tcps_mptcp_fp_heuristic_fallback: $194, tcps_mptcp_handover_success_wifi: $195, tcps_mptcp_handover_success_cell: $196, tcps_mptcp_interactive_success: $197, tcps_mptcp_aggregate_success: $198, tcps_mptcp_fp_handover_success_wifi: $199, tcps_mptcp_fp_handover_success_cell: $200, tcps_mptcp_fp_interactive_success: $201, tcps_mptcp_fp_aggregate_success: $202, tcps_mptcp_handover_cell_from_wifi: $203, tcps_mptcp_handover_wifi_from_cell: $204, tcps_mptcp_interactive_cell_from_wifi: $205, tcps_mptcp_handover_cell_bytes: $206, tcps_mptcp_interactive_cell_bytes: $207, tcps_mptcp_aggregate_cell_bytes: $208, tcps_mptcp_handover_all_bytes: $209, tcps_mptcp_interactive_all_bytes: $210, tcps_mptcp_aggregate_all_bytes: $211, tcps_mptcp_back_to_wifi: $212, tcps_mptcp_wifi_proxy: $213, tcps_mptcp_cell_proxy: $214, tcps_ka_offload_drops: $215, tcps_mptcp_triggered_cell: $216, tcps_fin_timeout_drops: $217, tcps_rst_dup_suppressed: $218, tcps_rst_not_suppressed: $219) } as @Sendable (UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt64, UInt64, UInt64, UInt64, UInt64, UInt64, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32, UInt64, UInt64) -> tcpstat)
    } else {
        try обработать("Darwin.tcpstat.init(tcps_connattempt:UInt32,tcps_accepts:UInt32,tcps_connects:UInt32,tcps_drops:UInt32,tcps_conndrops:UInt32,tcps_closed:UInt32,tcps_segstimed:UInt32,tcps_rttupdated:UInt32,tcps_delack:UInt32,tcps_timeoutdrop:UInt32,tcps_rexmttimeo:UInt32,tcps_persisttimeo:UInt32,tcps_keeptimeo:UInt32,tcps_keepprobe:UInt32,tcps_keepdrops:UInt32,tcps_sndtotal:UInt32,tcps_sndpack:UInt32,tcps_sndbyte:UInt32,tcps_sndrexmitpack:UInt32,tcps_sndrexmitbyte:UInt32,tcps_sndacks:UInt32,tcps_sndprobe:UInt32,tcps_sndurg:UInt32,tcps_sndwinup:UInt32,tcps_sndctrl:UInt32,tcps_rcvtotal:UInt32,tcps_rcvpack:UInt32,tcps_rcvbyte:UInt32,tcps_rcvbadsum:UInt32,tcps_rcvbadoff:UInt32,tcps_rcvmemdrop:UInt32,tcps_rcvshort:UInt32,tcps_rcvduppack:UInt32,tcps_rcvdupbyte:UInt32,tcps_rcvpartduppack:UInt32,tcps_rcvpartdupbyte:UInt32,tcps_rcvoopack:UInt32,tcps_rcvoobyte:UInt32,tcps_rcvpackafterwin:UInt32,tcps_rcvbyteafterwin:UInt32,tcps_rcvafterclose:UInt32,tcps_rcvwinprobe:UInt32,tcps_rcvdupack:UInt32,tcps_rcvacktoomuch:UInt32,tcps_rcvackpack:UInt32,tcps_rcvackbyte:UInt32,tcps_rcvwinupd:UInt32,tcps_pawsdrop:UInt32,tcps_predack:UInt32,tcps_preddat:UInt32,tcps_cachedrtt:UInt32,tcps_cachedrttvar:UInt32,tcps_cachedssthresh:UInt32,tcps_usedrtt:UInt32,tcps_usedrttvar:UInt32,tcps_usedssthresh:UInt32,tcps_persistdrop:UInt32,tcps_badsyn:UInt32,tcps_mturesent:UInt32,tcps_listendrop:UInt32,tcps_synchallenge:UInt32,tcps_rstchallenge:UInt32,tcps_minmssdrops:UInt32,tcps_sndrexmitbad:UInt32,tcps_badrst:UInt32,tcps_sc_dropped:UInt32,tcps_sc_completed:UInt32,tcps_sc_aborted:UInt32,tcps_sc_sendcookie:UInt32,tcps_sc_recvcookie:UInt32,tcps_sack_recovery_episode:UInt32,tcps_sack_rexmits:UInt32,tcps_sack_rexmit_bytes:UInt32,tcps_sack_rcv_blocks:UInt32,tcps_sack_send_blocks:UInt32,tcps_sack_sboverflow:UInt32,tcps_rack_recovery_episode:UInt32,tcps_rack_reordering_timeout_recovery_episode:UInt32,tcps_rack_rexmits:UInt32,tcps_bg_rcvtotal:UInt32,tcps_rxtfindrop:UInt32,tcps_fcholdpacket:UInt32,tcps_limited_txt:UInt32,tcps_early_rexmt:UInt32,tcps_sack_ackadv:UInt32,tcps_rcv_swcsum:UInt32,tcps_rcv_swcsum_bytes:UInt32,tcps_rcv6_swcsum:UInt32,tcps_rcv6_swcsum_bytes:UInt32,tcps_snd_swcsum:UInt32,tcps_snd_swcsum_bytes:UInt32,tcps_snd6_swcsum:UInt32,tcps_snd6_swcsum_bytes:UInt32,tcps_invalid_mpcap:UInt32,tcps_invalid_joins:UInt32,tcps_mpcap_fallback:UInt32,tcps_join_fallback:UInt32,tcps_estab_fallback:UInt32,tcps_invalid_opt:UInt32,tcps_mp_reducedwin:UInt32,tcps_mp_badcsum:UInt32,tcps_mp_oodata:UInt32,tcps_mp_switches:UInt32,tcps_mp_rcvtotal:UInt32,tcps_mp_rcvbytes:UInt32,tcps_mp_sndpacks:UInt32,tcps_mp_sndbytes:UInt32,tcps_join_rxmts:UInt32,tcps_tailloss_rto:UInt32,tcps_reordered_pkts:UInt32,tcps_recovered_pkts:UInt32,tcps_pto:UInt32,tcps_rto_after_pto:UInt32,tcps_tlp_recovery:UInt32,tcps_tlp_recoverlastpkt:UInt32,tcps_ecn_client_success:UInt32,tcps_ecn_recv_ece:UInt32,tcps_ecn_sent_ece:UInt32,tcps_detect_reordering:UInt32,tcps_delay_recovery:UInt32,tcps_avoid_rxmt:UInt32,tcps_pto_in_recovery:UInt32,tcps_pmtudbh_reverted:UInt32,tcps_dsack_ackloss:UInt32,tcps_dsack_badrexmt:UInt32,tcps_dsack_sent:UInt32,tcps_dsack_recvd:UInt32,tcps_dsack_recvd_old:UInt32,tcps_mp_sel_rtt:UInt32,tcps_mp_sel_rto:UInt32,tcps_mp_num_probes:UInt32,tcps_mp_verdowngrade:UInt32,tcps_drop_after_sleep:UInt32,tcps_probe_if:UInt32,tcps_probe_if_conflict:UInt32,tcps_ecn_client_setup:UInt32,tcps_ecn_server_setup:UInt32,tcps_ecn_server_success:UInt32,tcps_ecn_ace_syn_not_ect:UInt32,tcps_ecn_ace_syn_ect1:UInt32,tcps_ecn_ace_syn_ect0:UInt32,tcps_ecn_ace_syn_ce:UInt32,tcps_ecn_lost_synack:UInt32,tcps_ecn_lost_syn:UInt32,tcps_ecn_not_supported:UInt32,tcps_ecn_recv_ce:UInt32,tcps_ecn_ace_recv_ce:UInt32,tcps_ecn_conn_recv_ce:UInt32,tcps_ecn_conn_recv_ece:UInt32,tcps_ecn_conn_plnoce:UInt32,tcps_ecn_conn_pl_ce:UInt32,tcps_ecn_conn_nopl_ce:UInt32,tcps_ecn_fallback_synloss:UInt32,tcps_ecn_fallback_reorder:UInt32,tcps_ecn_fallback_ce:UInt32,tcps_tfo_syn_data_rcv:UInt32,tcps_tfo_cookie_req_rcv:UInt32,tcps_tfo_cookie_sent:UInt32,tcps_tfo_cookie_invalid:UInt32,tcps_tfo_cookie_req:UInt32,tcps_tfo_cookie_rcv:UInt32,tcps_tfo_syn_data_sent:UInt32,tcps_tfo_syn_data_acked:UInt32,tcps_tfo_syn_loss:UInt32,tcps_tfo_blackhole:UInt32,tcps_tfo_cookie_wrong:UInt32,tcps_tfo_no_cookie_rcv:UInt32,tcps_tfo_heuristics_disable:UInt32,tcps_tfo_sndblackhole:UInt32,tcps_mss_to_default:UInt32,tcps_mss_to_medium:UInt32,tcps_mss_to_low:UInt32,tcps_ecn_fallback_droprst:UInt32,tcps_ecn_fallback_droprxmt:UInt32,tcps_ecn_fallback_synrst:UInt32,tcps_mptcp_rcvmemdrop:UInt32,tcps_mptcp_rcvduppack:UInt32,tcps_mptcp_rcvpackafterwin:UInt32,tcps_timer_drift_le_1_ms:UInt32,tcps_timer_drift_le_10_ms:UInt32,tcps_timer_drift_le_20_ms:UInt32,tcps_timer_drift_le_50_ms:UInt32,tcps_timer_drift_le_100_ms:UInt32,tcps_timer_drift_le_200_ms:UInt32,tcps_timer_drift_le_500_ms:UInt32,tcps_timer_drift_le_1000_ms:UInt32,tcps_timer_drift_gt_1000_ms:UInt32,tcps_mptcp_handover_attempt:UInt32,tcps_mptcp_interactive_attempt:UInt32,tcps_mptcp_aggregate_attempt:UInt32,tcps_mptcp_fp_handover_attempt:UInt32,tcps_mptcp_fp_interactive_attempt:UInt32,tcps_mptcp_fp_aggregate_attempt:UInt32,tcps_mptcp_heuristic_fallback:UInt32,tcps_mptcp_fp_heuristic_fallback:UInt32,tcps_mptcp_handover_success_wifi:UInt32,tcps_mptcp_handover_success_cell:UInt32,tcps_mptcp_interactive_success:UInt32,tcps_mptcp_aggregate_success:UInt32,tcps_mptcp_fp_handover_success_wifi:UInt32,tcps_mptcp_fp_handover_success_cell:UInt32,tcps_mptcp_fp_interactive_success:UInt32,tcps_mptcp_fp_aggregate_success:UInt32,tcps_mptcp_handover_cell_from_wifi:UInt32,tcps_mptcp_handover_wifi_from_cell:UInt32,tcps_mptcp_interactive_cell_from_wifi:UInt32,tcps_mptcp_handover_cell_bytes:UInt64,tcps_mptcp_interactive_cell_bytes:UInt64,tcps_mptcp_aggregate_cell_bytes:UInt64,tcps_mptcp_handover_all_bytes:UInt64,tcps_mptcp_interactive_all_bytes:UInt64,tcps_mptcp_aggregate_all_bytes:UInt64,tcps_mptcp_back_to_wifi:UInt32,tcps_mptcp_wifi_proxy:UInt32,tcps_mptcp_cell_proxy:UInt32,tcps_ka_offload_drops:UInt32,tcps_mptcp_triggered_cell:UInt32,tcps_fin_timeout_drops:UInt32,tcps_rst_dup_suppressed:UInt64,tcps_rst_not_suppressed:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_connattempt(tcpstat)", { $0.tcps_connattempt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_connattempt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_accepts(tcpstat)", { $0.tcps_accepts } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_accepts(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_connects(tcpstat)", { $0.tcps_connects } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_connects(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_drops(tcpstat)", { $0.tcps_drops } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_drops(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_conndrops(tcpstat)", { $0.tcps_conndrops } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_conndrops(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_closed(tcpstat)", { $0.tcps_closed } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_closed(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_segstimed(tcpstat)", { $0.tcps_segstimed } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_segstimed(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rttupdated(tcpstat)", { $0.tcps_rttupdated } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rttupdated(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_delack(tcpstat)", { $0.tcps_delack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_delack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timeoutdrop(tcpstat)", { $0.tcps_timeoutdrop } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timeoutdrop(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rexmttimeo(tcpstat)", { $0.tcps_rexmttimeo } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rexmttimeo(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_persisttimeo(tcpstat)", { $0.tcps_persisttimeo } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_persisttimeo(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_keeptimeo(tcpstat)", { $0.tcps_keeptimeo } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_keeptimeo(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_keepprobe(tcpstat)", { $0.tcps_keepprobe } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_keepprobe(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_keepdrops(tcpstat)", { $0.tcps_keepdrops } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_keepdrops(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndtotal(tcpstat)", { $0.tcps_sndtotal } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndtotal(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndpack(tcpstat)", { $0.tcps_sndpack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndpack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndbyte(tcpstat)", { $0.tcps_sndbyte } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndbyte(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndrexmitpack(tcpstat)", { $0.tcps_sndrexmitpack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndrexmitpack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndrexmitbyte(tcpstat)", { $0.tcps_sndrexmitbyte } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndrexmitbyte(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndacks(tcpstat)", { $0.tcps_sndacks } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndacks(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndprobe(tcpstat)", { $0.tcps_sndprobe } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndprobe(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndurg(tcpstat)", { $0.tcps_sndurg } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndurg(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndwinup(tcpstat)", { $0.tcps_sndwinup } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndwinup(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndctrl(tcpstat)", { $0.tcps_sndctrl } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndctrl(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvtotal(tcpstat)", { $0.tcps_rcvtotal } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvtotal(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvpack(tcpstat)", { $0.tcps_rcvpack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvpack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvbyte(tcpstat)", { $0.tcps_rcvbyte } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvbyte(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvbadsum(tcpstat)", { $0.tcps_rcvbadsum } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvbadsum(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvbadoff(tcpstat)", { $0.tcps_rcvbadoff } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvbadoff(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvmemdrop(tcpstat)", { $0.tcps_rcvmemdrop } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvmemdrop(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvshort(tcpstat)", { $0.tcps_rcvshort } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvshort(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvduppack(tcpstat)", { $0.tcps_rcvduppack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvduppack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvdupbyte(tcpstat)", { $0.tcps_rcvdupbyte } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvdupbyte(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvpartduppack(tcpstat)", { $0.tcps_rcvpartduppack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvpartduppack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvpartdupbyte(tcpstat)", { $0.tcps_rcvpartdupbyte } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvpartdupbyte(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvoopack(tcpstat)", { $0.tcps_rcvoopack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvoopack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvoobyte(tcpstat)", { $0.tcps_rcvoobyte } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvoobyte(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvpackafterwin(tcpstat)", { $0.tcps_rcvpackafterwin } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvpackafterwin(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvbyteafterwin(tcpstat)", { $0.tcps_rcvbyteafterwin } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvbyteafterwin(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvafterclose(tcpstat)", { $0.tcps_rcvafterclose } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvafterclose(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvwinprobe(tcpstat)", { $0.tcps_rcvwinprobe } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvwinprobe(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvdupack(tcpstat)", { $0.tcps_rcvdupack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvdupack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvacktoomuch(tcpstat)", { $0.tcps_rcvacktoomuch } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvacktoomuch(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvackpack(tcpstat)", { $0.tcps_rcvackpack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvackpack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvackbyte(tcpstat)", { $0.tcps_rcvackbyte } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvackbyte(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcvwinupd(tcpstat)", { $0.tcps_rcvwinupd } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcvwinupd(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_pawsdrop(tcpstat)", { $0.tcps_pawsdrop } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_pawsdrop(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_predack(tcpstat)", { $0.tcps_predack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_predack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_preddat(tcpstat)", { $0.tcps_preddat } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_preddat(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_cachedrtt(tcpstat)", { $0.tcps_cachedrtt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_cachedrtt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_cachedrttvar(tcpstat)", { $0.tcps_cachedrttvar } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_cachedrttvar(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_cachedssthresh(tcpstat)", { $0.tcps_cachedssthresh } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_cachedssthresh(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_usedrtt(tcpstat)", { $0.tcps_usedrtt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_usedrtt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_usedrttvar(tcpstat)", { $0.tcps_usedrttvar } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_usedrttvar(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_usedssthresh(tcpstat)", { $0.tcps_usedssthresh } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_usedssthresh(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_persistdrop(tcpstat)", { $0.tcps_persistdrop } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_persistdrop(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_badsyn(tcpstat)", { $0.tcps_badsyn } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_badsyn(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mturesent(tcpstat)", { $0.tcps_mturesent } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mturesent(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_listendrop(tcpstat)", { $0.tcps_listendrop } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_listendrop(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_synchallenge(tcpstat)", { $0.tcps_synchallenge } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_synchallenge(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rstchallenge(tcpstat)", { $0.tcps_rstchallenge } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rstchallenge(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_minmssdrops(tcpstat)", { $0.tcps_minmssdrops } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_minmssdrops(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sndrexmitbad(tcpstat)", { $0.tcps_sndrexmitbad } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sndrexmitbad(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_badrst(tcpstat)", { $0.tcps_badrst } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_badrst(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sc_dropped(tcpstat)", { $0.tcps_sc_dropped } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sc_dropped(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sc_completed(tcpstat)", { $0.tcps_sc_completed } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sc_completed(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sc_aborted(tcpstat)", { $0.tcps_sc_aborted } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sc_aborted(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sc_sendcookie(tcpstat)", { $0.tcps_sc_sendcookie } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sc_sendcookie(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sc_recvcookie(tcpstat)", { $0.tcps_sc_recvcookie } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sc_recvcookie(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sack_recovery_episode(tcpstat)", { $0.tcps_sack_recovery_episode } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sack_recovery_episode(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sack_rexmits(tcpstat)", { $0.tcps_sack_rexmits } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sack_rexmits(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sack_rexmit_bytes(tcpstat)", { $0.tcps_sack_rexmit_bytes } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sack_rexmit_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sack_rcv_blocks(tcpstat)", { $0.tcps_sack_rcv_blocks } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sack_rcv_blocks(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sack_send_blocks(tcpstat)", { $0.tcps_sack_send_blocks } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sack_send_blocks(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sack_sboverflow(tcpstat)", { $0.tcps_sack_sboverflow } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sack_sboverflow(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rack_recovery_episode(tcpstat)", { $0.tcps_rack_recovery_episode } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rack_recovery_episode(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rack_reordering_timeout_recovery_episode(tcpstat)", { $0.tcps_rack_reordering_timeout_recovery_episode } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rack_reordering_timeout_recovery_episode(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rack_rexmits(tcpstat)", { $0.tcps_rack_rexmits } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rack_rexmits(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_bg_rcvtotal(tcpstat)", { $0.tcps_bg_rcvtotal } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_bg_rcvtotal(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rxtfindrop(tcpstat)", { $0.tcps_rxtfindrop } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rxtfindrop(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_fcholdpacket(tcpstat)", { $0.tcps_fcholdpacket } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_fcholdpacket(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_limited_txt(tcpstat)", { $0.tcps_limited_txt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_limited_txt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_early_rexmt(tcpstat)", { $0.tcps_early_rexmt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_early_rexmt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_sack_ackadv(tcpstat)", { $0.tcps_sack_ackadv } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_sack_ackadv(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcv_swcsum(tcpstat)", { $0.tcps_rcv_swcsum } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcv_swcsum(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcv_swcsum_bytes(tcpstat)", { $0.tcps_rcv_swcsum_bytes } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcv_swcsum_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcv6_swcsum(tcpstat)", { $0.tcps_rcv6_swcsum } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcv6_swcsum(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rcv6_swcsum_bytes(tcpstat)", { $0.tcps_rcv6_swcsum_bytes } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rcv6_swcsum_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_snd_swcsum(tcpstat)", { $0.tcps_snd_swcsum } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_snd_swcsum(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_snd_swcsum_bytes(tcpstat)", { $0.tcps_snd_swcsum_bytes } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_snd_swcsum_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_snd6_swcsum(tcpstat)", { $0.tcps_snd6_swcsum } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_snd6_swcsum(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_snd6_swcsum_bytes(tcpstat)", { $0.tcps_snd6_swcsum_bytes } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_snd6_swcsum_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_invalid_mpcap(tcpstat)", { $0.tcps_invalid_mpcap } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_invalid_mpcap(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_invalid_joins(tcpstat)", { $0.tcps_invalid_joins } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_invalid_joins(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mpcap_fallback(tcpstat)", { $0.tcps_mpcap_fallback } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mpcap_fallback(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_join_fallback(tcpstat)", { $0.tcps_join_fallback } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_join_fallback(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_estab_fallback(tcpstat)", { $0.tcps_estab_fallback } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_estab_fallback(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_invalid_opt(tcpstat)", { $0.tcps_invalid_opt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_invalid_opt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_reducedwin(tcpstat)", { $0.tcps_mp_reducedwin } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_reducedwin(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_badcsum(tcpstat)", { $0.tcps_mp_badcsum } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_badcsum(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_oodata(tcpstat)", { $0.tcps_mp_oodata } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_oodata(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_switches(tcpstat)", { $0.tcps_mp_switches } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_switches(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_rcvtotal(tcpstat)", { $0.tcps_mp_rcvtotal } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_rcvtotal(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_rcvbytes(tcpstat)", { $0.tcps_mp_rcvbytes } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_rcvbytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_sndpacks(tcpstat)", { $0.tcps_mp_sndpacks } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_sndpacks(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_sndbytes(tcpstat)", { $0.tcps_mp_sndbytes } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_sndbytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_join_rxmts(tcpstat)", { $0.tcps_join_rxmts } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_join_rxmts(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tailloss_rto(tcpstat)", { $0.tcps_tailloss_rto } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tailloss_rto(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_reordered_pkts(tcpstat)", { $0.tcps_reordered_pkts } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_reordered_pkts(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_recovered_pkts(tcpstat)", { $0.tcps_recovered_pkts } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_recovered_pkts(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_pto(tcpstat)", { $0.tcps_pto } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_pto(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rto_after_pto(tcpstat)", { $0.tcps_rto_after_pto } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_rto_after_pto(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tlp_recovery(tcpstat)", { $0.tcps_tlp_recovery } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tlp_recovery(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tlp_recoverlastpkt(tcpstat)", { $0.tcps_tlp_recoverlastpkt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tlp_recoverlastpkt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_client_success(tcpstat)", { $0.tcps_ecn_client_success } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_client_success(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_recv_ece(tcpstat)", { $0.tcps_ecn_recv_ece } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_recv_ece(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_sent_ece(tcpstat)", { $0.tcps_ecn_sent_ece } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_sent_ece(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_detect_reordering(tcpstat)", { $0.tcps_detect_reordering } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_detect_reordering(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_delay_recovery(tcpstat)", { $0.tcps_delay_recovery } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_delay_recovery(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_avoid_rxmt(tcpstat)", { $0.tcps_avoid_rxmt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_avoid_rxmt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_pto_in_recovery(tcpstat)", { $0.tcps_pto_in_recovery } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_pto_in_recovery(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_pmtudbh_reverted(tcpstat)", { $0.tcps_pmtudbh_reverted } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_pmtudbh_reverted(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_dsack_ackloss(tcpstat)", { $0.tcps_dsack_ackloss } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_dsack_ackloss(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_dsack_badrexmt(tcpstat)", { $0.tcps_dsack_badrexmt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_dsack_badrexmt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_dsack_sent(tcpstat)", { $0.tcps_dsack_sent } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_dsack_sent(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_dsack_recvd(tcpstat)", { $0.tcps_dsack_recvd } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_dsack_recvd(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_dsack_recvd_old(tcpstat)", { $0.tcps_dsack_recvd_old } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_dsack_recvd_old(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_sel_rtt(tcpstat)", { $0.tcps_mp_sel_rtt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_sel_rtt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_sel_rto(tcpstat)", { $0.tcps_mp_sel_rto } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_sel_rto(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_num_probes(tcpstat)", { $0.tcps_mp_num_probes } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_num_probes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mp_verdowngrade(tcpstat)", { $0.tcps_mp_verdowngrade } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mp_verdowngrade(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_drop_after_sleep(tcpstat)", { $0.tcps_drop_after_sleep } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_drop_after_sleep(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_probe_if(tcpstat)", { $0.tcps_probe_if } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_probe_if(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_probe_if_conflict(tcpstat)", { $0.tcps_probe_if_conflict } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_probe_if_conflict(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_client_setup(tcpstat)", { $0.tcps_ecn_client_setup } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_client_setup(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_server_setup(tcpstat)", { $0.tcps_ecn_server_setup } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_server_setup(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_server_success(tcpstat)", { $0.tcps_ecn_server_success } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_server_success(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_ace_syn_not_ect(tcpstat)", { $0.tcps_ecn_ace_syn_not_ect } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_ace_syn_not_ect(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_ace_syn_ect1(tcpstat)", { $0.tcps_ecn_ace_syn_ect1 } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_ace_syn_ect1(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_ace_syn_ect0(tcpstat)", { $0.tcps_ecn_ace_syn_ect0 } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_ace_syn_ect0(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_ace_syn_ce(tcpstat)", { $0.tcps_ecn_ace_syn_ce } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_ace_syn_ce(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_lost_synack(tcpstat)", { $0.tcps_ecn_lost_synack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_lost_synack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_lost_syn(tcpstat)", { $0.tcps_ecn_lost_syn } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_lost_syn(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_not_supported(tcpstat)", { $0.tcps_ecn_not_supported } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_not_supported(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_recv_ce(tcpstat)", { $0.tcps_ecn_recv_ce } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_recv_ce(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_ace_recv_ce(tcpstat)", { $0.tcps_ecn_ace_recv_ce } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_ace_recv_ce(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_conn_recv_ce(tcpstat)", { $0.tcps_ecn_conn_recv_ce } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_conn_recv_ce(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_conn_recv_ece(tcpstat)", { $0.tcps_ecn_conn_recv_ece } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_conn_recv_ece(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_conn_plnoce(tcpstat)", { $0.tcps_ecn_conn_plnoce } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_conn_plnoce(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_conn_pl_ce(tcpstat)", { $0.tcps_ecn_conn_pl_ce } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_conn_pl_ce(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_conn_nopl_ce(tcpstat)", { $0.tcps_ecn_conn_nopl_ce } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_conn_nopl_ce(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_fallback_synloss(tcpstat)", { $0.tcps_ecn_fallback_synloss } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_fallback_synloss(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_fallback_reorder(tcpstat)", { $0.tcps_ecn_fallback_reorder } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_fallback_reorder(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_fallback_ce(tcpstat)", { $0.tcps_ecn_fallback_ce } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_fallback_ce(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_syn_data_rcv(tcpstat)", { $0.tcps_tfo_syn_data_rcv } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_syn_data_rcv(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_cookie_req_rcv(tcpstat)", { $0.tcps_tfo_cookie_req_rcv } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_cookie_req_rcv(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_cookie_sent(tcpstat)", { $0.tcps_tfo_cookie_sent } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_cookie_sent(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_cookie_invalid(tcpstat)", { $0.tcps_tfo_cookie_invalid } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_cookie_invalid(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_cookie_req(tcpstat)", { $0.tcps_tfo_cookie_req } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_cookie_req(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_cookie_rcv(tcpstat)", { $0.tcps_tfo_cookie_rcv } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_cookie_rcv(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_syn_data_sent(tcpstat)", { $0.tcps_tfo_syn_data_sent } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_syn_data_sent(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_syn_data_acked(tcpstat)", { $0.tcps_tfo_syn_data_acked } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_syn_data_acked(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_syn_loss(tcpstat)", { $0.tcps_tfo_syn_loss } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_syn_loss(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_blackhole(tcpstat)", { $0.tcps_tfo_blackhole } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_blackhole(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_cookie_wrong(tcpstat)", { $0.tcps_tfo_cookie_wrong } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_cookie_wrong(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_no_cookie_rcv(tcpstat)", { $0.tcps_tfo_no_cookie_rcv } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_no_cookie_rcv(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_heuristics_disable(tcpstat)", { $0.tcps_tfo_heuristics_disable } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_heuristics_disable(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_tfo_sndblackhole(tcpstat)", { $0.tcps_tfo_sndblackhole } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_tfo_sndblackhole(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mss_to_default(tcpstat)", { $0.tcps_mss_to_default } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mss_to_default(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mss_to_medium(tcpstat)", { $0.tcps_mss_to_medium } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mss_to_medium(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mss_to_low(tcpstat)", { $0.tcps_mss_to_low } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mss_to_low(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_fallback_droprst(tcpstat)", { $0.tcps_ecn_fallback_droprst } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_fallback_droprst(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_fallback_droprxmt(tcpstat)", { $0.tcps_ecn_fallback_droprxmt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_fallback_droprxmt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ecn_fallback_synrst(tcpstat)", { $0.tcps_ecn_fallback_synrst } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ecn_fallback_synrst(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_rcvmemdrop(tcpstat)", { $0.tcps_mptcp_rcvmemdrop } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_rcvmemdrop(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_rcvduppack(tcpstat)", { $0.tcps_mptcp_rcvduppack } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_rcvduppack(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_rcvpackafterwin(tcpstat)", { $0.tcps_mptcp_rcvpackafterwin } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_rcvpackafterwin(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_le_1_ms(tcpstat)", { $0.tcps_timer_drift_le_1_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_le_1_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_le_10_ms(tcpstat)", { $0.tcps_timer_drift_le_10_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_le_10_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_le_20_ms(tcpstat)", { $0.tcps_timer_drift_le_20_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_le_20_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_le_50_ms(tcpstat)", { $0.tcps_timer_drift_le_50_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_le_50_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_le_100_ms(tcpstat)", { $0.tcps_timer_drift_le_100_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_le_100_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_le_200_ms(tcpstat)", { $0.tcps_timer_drift_le_200_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_le_200_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_le_500_ms(tcpstat)", { $0.tcps_timer_drift_le_500_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_le_500_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_le_1000_ms(tcpstat)", { $0.tcps_timer_drift_le_1000_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_le_1000_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_timer_drift_gt_1000_ms(tcpstat)", { $0.tcps_timer_drift_gt_1000_ms } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_timer_drift_gt_1000_ms(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_handover_attempt(tcpstat)", { $0.tcps_mptcp_handover_attempt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_handover_attempt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_interactive_attempt(tcpstat)", { $0.tcps_mptcp_interactive_attempt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_interactive_attempt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_aggregate_attempt(tcpstat)", { $0.tcps_mptcp_aggregate_attempt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_aggregate_attempt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_fp_handover_attempt(tcpstat)", { $0.tcps_mptcp_fp_handover_attempt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_fp_handover_attempt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_fp_interactive_attempt(tcpstat)", { $0.tcps_mptcp_fp_interactive_attempt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_fp_interactive_attempt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_fp_aggregate_attempt(tcpstat)", { $0.tcps_mptcp_fp_aggregate_attempt } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_fp_aggregate_attempt(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_heuristic_fallback(tcpstat)", { $0.tcps_mptcp_heuristic_fallback } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_heuristic_fallback(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_fp_heuristic_fallback(tcpstat)", { $0.tcps_mptcp_fp_heuristic_fallback } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_fp_heuristic_fallback(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_handover_success_wifi(tcpstat)", { $0.tcps_mptcp_handover_success_wifi } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_handover_success_wifi(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_handover_success_cell(tcpstat)", { $0.tcps_mptcp_handover_success_cell } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_handover_success_cell(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_interactive_success(tcpstat)", { $0.tcps_mptcp_interactive_success } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_interactive_success(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_aggregate_success(tcpstat)", { $0.tcps_mptcp_aggregate_success } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_aggregate_success(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_fp_handover_success_wifi(tcpstat)", { $0.tcps_mptcp_fp_handover_success_wifi } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_fp_handover_success_wifi(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_fp_handover_success_cell(tcpstat)", { $0.tcps_mptcp_fp_handover_success_cell } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_fp_handover_success_cell(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_fp_interactive_success(tcpstat)", { $0.tcps_mptcp_fp_interactive_success } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_fp_interactive_success(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_fp_aggregate_success(tcpstat)", { $0.tcps_mptcp_fp_aggregate_success } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_fp_aggregate_success(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_handover_cell_from_wifi(tcpstat)", { $0.tcps_mptcp_handover_cell_from_wifi } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_handover_cell_from_wifi(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_handover_wifi_from_cell(tcpstat)", { $0.tcps_mptcp_handover_wifi_from_cell } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_handover_wifi_from_cell(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_interactive_cell_from_wifi(tcpstat)", { $0.tcps_mptcp_interactive_cell_from_wifi } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_interactive_cell_from_wifi(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_handover_cell_bytes(tcpstat)", { $0.tcps_mptcp_handover_cell_bytes } as @Sendable (tcpstat) -> UInt64)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_handover_cell_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_interactive_cell_bytes(tcpstat)", { $0.tcps_mptcp_interactive_cell_bytes } as @Sendable (tcpstat) -> UInt64)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_interactive_cell_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_aggregate_cell_bytes(tcpstat)", { $0.tcps_mptcp_aggregate_cell_bytes } as @Sendable (tcpstat) -> UInt64)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_aggregate_cell_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_handover_all_bytes(tcpstat)", { $0.tcps_mptcp_handover_all_bytes } as @Sendable (tcpstat) -> UInt64)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_handover_all_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_interactive_all_bytes(tcpstat)", { $0.tcps_mptcp_interactive_all_bytes } as @Sendable (tcpstat) -> UInt64)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_interactive_all_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_aggregate_all_bytes(tcpstat)", { $0.tcps_mptcp_aggregate_all_bytes } as @Sendable (tcpstat) -> UInt64)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_aggregate_all_bytes(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_back_to_wifi(tcpstat)", { $0.tcps_mptcp_back_to_wifi } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_back_to_wifi(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_wifi_proxy(tcpstat)", { $0.tcps_mptcp_wifi_proxy } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_wifi_proxy(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_cell_proxy(tcpstat)", { $0.tcps_mptcp_cell_proxy } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_cell_proxy(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_ka_offload_drops(tcpstat)", { $0.tcps_ka_offload_drops } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_ka_offload_drops(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_mptcp_triggered_cell(tcpstat)", { $0.tcps_mptcp_triggered_cell } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_mptcp_triggered_cell(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_fin_timeout_drops(tcpstat)", { $0.tcps_fin_timeout_drops } as @Sendable (tcpstat) -> UInt32)
    } else {
        try обработать("Darwin.tcpstat.tcps_fin_timeout_drops(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rst_dup_suppressed(tcpstat)", { $0.tcps_rst_dup_suppressed } as @Sendable (tcpstat) -> UInt64)
    } else {
        try обработать("Darwin.tcpstat.tcps_rst_dup_suppressed(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.tcpstat.tcps_rst_not_suppressed(tcpstat)", { $0.tcps_rst_not_suppressed } as @Sendable (tcpstat) -> UInt64)
    } else {
        try обработать("Darwin.tcpstat.tcps_rst_not_suppressed(tcpstat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
do {
    var память = ПамятьAPI()
    try часть0(&память)
    try часть48(&память)
    try часть96(&память)
    try часть144(&память)
    try часть192(&память)
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
