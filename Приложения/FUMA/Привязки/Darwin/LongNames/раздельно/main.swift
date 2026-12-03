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
