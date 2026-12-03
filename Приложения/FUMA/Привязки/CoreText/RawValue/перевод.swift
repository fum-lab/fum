// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreText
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
    guard запрос.операция == имя, !запрос.id.isEmpty else { throw Отказ.поток }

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
    try выполнить(&память, "CoreText.CTCharacterCollection.adobeCNS1()", { CTCharacterCollection.adobeCNS1 } as @Sendable () -> CTCharacterCollection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTCharacterCollection.init(rawValue:UInt16)", { CTCharacterCollection(rawValue: $0) } as @Sendable (UInt16) -> CTCharacterCollection?)
    try выполнить(&память, "CoreText.CTCharacterCollection.!=(CTCharacterCollection,CTCharacterCollection)", { $0 != $1 } as @Sendable (CTCharacterCollection, CTCharacterCollection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTCharacterCollection.adobeGB1()", { CTCharacterCollection.adobeGB1 } as @Sendable () -> CTCharacterCollection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTCharacterCollection.init(rawValue:UInt16)", { CTCharacterCollection(rawValue: $0) } as @Sendable (UInt16) -> CTCharacterCollection?)
    try выполнить(&память, "CoreText.CTCharacterCollection.!=(CTCharacterCollection,CTCharacterCollection)", { $0 != $1 } as @Sendable (CTCharacterCollection, CTCharacterCollection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTCharacterCollection.adobeJapan1()", { CTCharacterCollection.adobeJapan1 } as @Sendable () -> CTCharacterCollection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTCharacterCollection.init(rawValue:UInt16)", { CTCharacterCollection(rawValue: $0) } as @Sendable (UInt16) -> CTCharacterCollection?)
    try выполнить(&память, "CoreText.CTCharacterCollection.!=(CTCharacterCollection,CTCharacterCollection)", { $0 != $1 } as @Sendable (CTCharacterCollection, CTCharacterCollection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTCharacterCollection.adobeJapan2()", { CTCharacterCollection.adobeJapan2 } as @Sendable () -> CTCharacterCollection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTCharacterCollection.init(rawValue:UInt16)", { CTCharacterCollection(rawValue: $0) } as @Sendable (UInt16) -> CTCharacterCollection?)
    try выполнить(&память, "CoreText.CTCharacterCollection.!=(CTCharacterCollection,CTCharacterCollection)", { $0 != $1 } as @Sendable (CTCharacterCollection, CTCharacterCollection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTCharacterCollection.adobeKorea1()", { CTCharacterCollection.adobeKorea1 } as @Sendable () -> CTCharacterCollection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTCharacterCollection.init(rawValue:UInt16)", { CTCharacterCollection(rawValue: $0) } as @Sendable (UInt16) -> CTCharacterCollection?)
    try выполнить(&память, "CoreText.CTCharacterCollection.!=(CTCharacterCollection,CTCharacterCollection)", { $0 != $1 } as @Sendable (CTCharacterCollection, CTCharacterCollection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTCharacterCollection.identityMapping()", { CTCharacterCollection.identityMapping } as @Sendable () -> CTCharacterCollection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTCharacterCollection.init(rawValue:UInt16)", { CTCharacterCollection(rawValue: $0) } as @Sendable (UInt16) -> CTCharacterCollection?)
    try выполнить(&память, "CoreText.CTCharacterCollection.!=(CTCharacterCollection,CTCharacterCollection)", { $0 != $1 } as @Sendable (CTCharacterCollection, CTCharacterCollection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.standardSort()", { CTFontCollectionCopyOptions.standardSort } as @Sendable () -> CTFontCollectionCopyOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)", { $0.rawValue } as @Sendable (CTFontCollectionCopyOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.init(rawValue:UInt32)", { CTFontCollectionCopyOptions(rawValue: $0) } as @Sendable (UInt32) -> CTFontCollectionCopyOptions)
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.!=(CTFontCollectionCopyOptions,CTFontCollectionCopyOptions)", { $0 != $1 } as @Sendable (CTFontCollectionCopyOptions, CTFontCollectionCopyOptions) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.unique()", { CTFontCollectionCopyOptions.unique } as @Sendable () -> CTFontCollectionCopyOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)", { $0.rawValue } as @Sendable (CTFontCollectionCopyOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.init(rawValue:UInt32)", { CTFontCollectionCopyOptions(rawValue: $0) } as @Sendable (UInt32) -> CTFontCollectionCopyOptions)
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.!=(CTFontCollectionCopyOptions,CTFontCollectionCopyOptions)", { $0 != $1 } as @Sendable (CTFontCollectionCopyOptions, CTFontCollectionCopyOptions) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.didBegin()", { CTFontDescriptorMatchingState.didBegin } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.didFailWithError()", { CTFontDescriptorMatchingState.didFailWithError } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.didFinish()", { CTFontDescriptorMatchingState.didFinish } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.didFinishDownloading()", { CTFontDescriptorMatchingState.didFinishDownloading } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.didMatch()", { CTFontDescriptorMatchingState.didMatch } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.downloading()", { CTFontDescriptorMatchingState.downloading } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.stalled()", { CTFontDescriptorMatchingState.stalled } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.willBeginDownloading()", { CTFontDescriptorMatchingState.willBeginDownloading } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.willBeginQuerying()", { CTFontDescriptorMatchingState.willBeginQuerying } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.!=(CTFontDescriptorMatchingState,CTFontDescriptorMatchingState)", { $0 != $1 } as @Sendable (CTFontDescriptorMatchingState, CTFontDescriptorMatchingState) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontFormat.bitmap()", { CTFontFormat.bitmap } as @Sendable () -> CTFontFormat)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontFormat.init(rawValue:UInt32)", { CTFontFormat(rawValue: $0) } as @Sendable (UInt32) -> CTFontFormat?)
    try выполнить(&память, "CoreText.CTFontFormat.!=(CTFontFormat,CTFontFormat)", { $0 != $1 } as @Sendable (CTFontFormat, CTFontFormat) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontFormat.openTypePostScript()", { CTFontFormat.openTypePostScript } as @Sendable () -> CTFontFormat)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontFormat.init(rawValue:UInt32)", { CTFontFormat(rawValue: $0) } as @Sendable (UInt32) -> CTFontFormat?)
    try выполнить(&память, "CoreText.CTFontFormat.!=(CTFontFormat,CTFontFormat)", { $0 != $1 } as @Sendable (CTFontFormat, CTFontFormat) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontFormat.openTypeTrueType()", { CTFontFormat.openTypeTrueType } as @Sendable () -> CTFontFormat)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontFormat.init(rawValue:UInt32)", { CTFontFormat(rawValue: $0) } as @Sendable (UInt32) -> CTFontFormat?)
    try выполнить(&память, "CoreText.CTFontFormat.!=(CTFontFormat,CTFontFormat)", { $0 != $1 } as @Sendable (CTFontFormat, CTFontFormat) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontFormat.postScript()", { CTFontFormat.postScript } as @Sendable () -> CTFontFormat)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontFormat.init(rawValue:UInt32)", { CTFontFormat(rawValue: $0) } as @Sendable (UInt32) -> CTFontFormat?)
    try выполнить(&память, "CoreText.CTFontFormat.!=(CTFontFormat,CTFontFormat)", { $0 != $1 } as @Sendable (CTFontFormat, CTFontFormat) -> Bool)
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontFormat.trueType()", { CTFontFormat.trueType } as @Sendable () -> CTFontFormat)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontFormat.init(rawValue:UInt32)", { CTFontFormat(rawValue: $0) } as @Sendable (UInt32) -> CTFontFormat?)
    try выполнить(&память, "CoreText.CTFontFormat.!=(CTFontFormat,CTFontFormat)", { $0 != $1 } as @Sendable (CTFontFormat, CTFontFormat) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontFormat.unrecognized()", { CTFontFormat.unrecognized } as @Sendable () -> CTFontFormat)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontFormat.init(rawValue:UInt32)", { CTFontFormat(rawValue: $0) } as @Sendable (UInt32) -> CTFontFormat?)
    try выполнить(&память, "CoreText.CTFontFormat.!=(CTFontFormat,CTFontFormat)", { $0 != $1 } as @Sendable (CTFontFormat, CTFontFormat) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.disabled()", { CTFontManagerAutoActivationSetting.disabled } as @Sendable () -> CTFontManagerAutoActivationSetting)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)", { $0.rawValue } as @Sendable (CTFontManagerAutoActivationSetting) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.init(rawValue:UInt32)", { CTFontManagerAutoActivationSetting(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerAutoActivationSetting?)
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.!=(CTFontManagerAutoActivationSetting,CTFontManagerAutoActivationSetting)", { $0 != $1 } as @Sendable (CTFontManagerAutoActivationSetting, CTFontManagerAutoActivationSetting) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.enabled()", { CTFontManagerAutoActivationSetting.enabled } as @Sendable () -> CTFontManagerAutoActivationSetting)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)", { $0.rawValue } as @Sendable (CTFontManagerAutoActivationSetting) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.init(rawValue:UInt32)", { CTFontManagerAutoActivationSetting(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerAutoActivationSetting?)
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.!=(CTFontManagerAutoActivationSetting,CTFontManagerAutoActivationSetting)", { $0 != $1 } as @Sendable (CTFontManagerAutoActivationSetting, CTFontManagerAutoActivationSetting) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontManagerScope.none()", { CTFontManagerScope.none } as @Sendable () -> CTFontManagerScope)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontManagerScope.init(rawValue:UInt32)", { CTFontManagerScope(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerScope?)
    try выполнить(&память, "CoreText.CTFontManagerScope.!=(CTFontManagerScope,CTFontManagerScope)", { $0 != $1 } as @Sendable (CTFontManagerScope, CTFontManagerScope) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontManagerScope.persistent()", { CTFontManagerScope.persistent } as @Sendable () -> CTFontManagerScope)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontManagerScope.init(rawValue:UInt32)", { CTFontManagerScope(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerScope?)
    try выполнить(&память, "CoreText.CTFontManagerScope.!=(CTFontManagerScope,CTFontManagerScope)", { $0 != $1 } as @Sendable (CTFontManagerScope, CTFontManagerScope) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontManagerScope.process()", { CTFontManagerScope.process } as @Sendable () -> CTFontManagerScope)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontManagerScope.init(rawValue:UInt32)", { CTFontManagerScope(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerScope?)
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerScope.!=(CTFontManagerScope,CTFontManagerScope)", { $0 != $1 } as @Sendable (CTFontManagerScope, CTFontManagerScope) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontManagerScope.session()", { CTFontManagerScope.session } as @Sendable () -> CTFontManagerScope)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontManagerScope.init(rawValue:UInt32)", { CTFontManagerScope(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerScope?)
    try выполнить(&память, "CoreText.CTFontManagerScope.!=(CTFontManagerScope,CTFontManagerScope)", { $0 != $1 } as @Sendable (CTFontManagerScope, CTFontManagerScope) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontManagerScope.user()", { CTFontManagerScope.user } as @Sendable () -> CTFontManagerScope)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontManagerScope.init(rawValue:UInt32)", { CTFontManagerScope(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerScope?)
    try выполнить(&память, "CoreText.CTFontManagerScope.!=(CTFontManagerScope,CTFontManagerScope)", { $0 != $1 } as @Sendable (CTFontManagerScope, CTFontManagerScope) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontOrientation.horizontal()", { CTFontOrientation.horizontal } as @Sendable () -> CTFontOrientation)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOrientation.rawValue(CTFontOrientation)", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
    } else {
        try обработать("CoreText.CTFontOrientation.rawValue(CTFontOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOrientation.rawValue(CTFontOrientation)", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
    } else {
        try обработать("CoreText.CTFontOrientation.rawValue(CTFontOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontOrientation.init(rawValue:UInt32)", { CTFontOrientation(rawValue: $0) } as @Sendable (UInt32) -> CTFontOrientation?)
    try выполнить(&память, "CoreText.CTFontOrientation.!=(CTFontOrientation,CTFontOrientation)", { $0 != $1 } as @Sendable (CTFontOrientation, CTFontOrientation) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontOrientation.vertical()", { CTFontOrientation.vertical } as @Sendable () -> CTFontOrientation)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOrientation.rawValue(CTFontOrientation)", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
    } else {
        try обработать("CoreText.CTFontOrientation.rawValue(CTFontOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOrientation.rawValue(CTFontOrientation)", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
    } else {
        try обработать("CoreText.CTFontOrientation.rawValue(CTFontOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontOrientation.init(rawValue:UInt32)", { CTFontOrientation(rawValue: $0) } as @Sendable (UInt32) -> CTFontOrientation?)
    try выполнить(&память, "CoreText.CTFontOrientation.!=(CTFontOrientation,CTFontOrientation)", { $0 != $1 } as @Sendable (CTFontOrientation, CTFontOrientation) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.clarendonSerifsClass()", { CTFontStylisticClass.clarendonSerifsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classClarendonSerifs()", { CTFontStylisticClass.classClarendonSerifs } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontStylisticClass.classFreeformSerifs()", { CTFontStylisticClass.classFreeformSerifs } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classModernSerifs()", { CTFontStylisticClass.classModernSerifs } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classOldStyleSerifs()", { CTFontStylisticClass.classOldStyleSerifs } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classOrnamentals()", { CTFontStylisticClass.classOrnamentals } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classSansSerif()", { CTFontStylisticClass.classSansSerif } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classScripts()", { CTFontStylisticClass.classScripts } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classSlabSerifs()", { CTFontStylisticClass.classSlabSerifs } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classSymbolic()", { CTFontStylisticClass.classSymbolic } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.classTransitionalSerifs()", { CTFontStylisticClass.classTransitionalSerifs } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.freeformSerifsClass()", { CTFontStylisticClass.freeformSerifsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.modernSerifsClass()", { CTFontStylisticClass.modernSerifsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.oldStyleSerifsClass()", { CTFontStylisticClass.oldStyleSerifsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.ornamentalsClass()", { CTFontStylisticClass.ornamentalsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.sansSerifClass()", { CTFontStylisticClass.sansSerifClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.scriptsClass()", { CTFontStylisticClass.scriptsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.slabSerifsClass()", { CTFontStylisticClass.slabSerifsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.symbolicClass()", { CTFontStylisticClass.symbolicClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontStylisticClass.transitionalSerifsClass()", { CTFontStylisticClass.transitionalSerifsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    try выполнить(&память, "CoreText.CTFontStylisticClass.!=(CTFontStylisticClass,CTFontStylisticClass)", { $0 != $1 } as @Sendable (CTFontStylisticClass, CTFontStylisticClass) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.boldTrait()", { CTFontSymbolicTraits.boldTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.classMaskTrait()", { CTFontSymbolicTraits.classMaskTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.colorGlyphsTrait()", { CTFontSymbolicTraits.colorGlyphsTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.compositeTrait()", { CTFontSymbolicTraits.compositeTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.condensedTrait()", { CTFontSymbolicTraits.condensedTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.expandedTrait()", { CTFontSymbolicTraits.expandedTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.italicTrait()", { CTFontSymbolicTraits.italicTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.monoSpaceTrait()", { CTFontSymbolicTraits.monoSpaceTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitBold()", { CTFontSymbolicTraits.traitBold } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitClassMask()", { CTFontSymbolicTraits.traitClassMask } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitColorGlyphs()", { CTFontSymbolicTraits.traitColorGlyphs } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitComposite()", { CTFontSymbolicTraits.traitComposite } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitCondensed()", { CTFontSymbolicTraits.traitCondensed } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitExpanded()", { CTFontSymbolicTraits.traitExpanded } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitItalic()", { CTFontSymbolicTraits.traitItalic } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitMonoSpace()", { CTFontSymbolicTraits.traitMonoSpace } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitUIOptimized()", { CTFontSymbolicTraits.traitUIOptimized } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.traitVertical()", { CTFontSymbolicTraits.traitVertical } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.uiOptimizedTrait()", { CTFontSymbolicTraits.uiOptimizedTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.verticalTrait()", { CTFontSymbolicTraits.verticalTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.!=(CTFontSymbolicTraits,CTFontSymbolicTraits)", { $0 != $1 } as @Sendable (CTFontSymbolicTraits, CTFontSymbolicTraits) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontTableOptions.init(rawValue:UInt32)", { CTFontTableOptions(rawValue: $0) } as @Sendable (UInt32) -> CTFontTableOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontTableOptions.rawValue(CTFontTableOptions)", { $0.rawValue } as @Sendable (CTFontTableOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontTableOptions.rawValue(CTFontTableOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.alertHeader()", { CTFontUIFontType.alertHeader } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.application()", { CTFontUIFontType.application } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.controlContent()", { CTFontUIFontType.controlContent } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.emphasizedSystem()", { CTFontUIFontType.emphasizedSystem } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.emphasizedSystemDetail()", { CTFontUIFontType.emphasizedSystemDetail } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.label()", { CTFontUIFontType.label } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.menuItem()", { CTFontUIFontType.menuItem } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.menuItemCmdKey()", { CTFontUIFontType.menuItemCmdKey } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.menuItemMark()", { CTFontUIFontType.menuItemMark } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.menuTitle()", { CTFontUIFontType.menuTitle } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.message()", { CTFontUIFontType.message } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.miniEmphasizedSystem()", { CTFontUIFontType.miniEmphasizedSystem } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.miniSystem()", { CTFontUIFontType.miniSystem } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.none()", { CTFontUIFontType.none } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.palette()", { CTFontUIFontType.palette } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.pushButton()", { CTFontUIFontType.pushButton } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.smallEmphasizedSystem()", { CTFontUIFontType.smallEmphasizedSystem } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.smallSystem()", { CTFontUIFontType.smallSystem } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.smallToolbar()", { CTFontUIFontType.smallToolbar } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.system()", { CTFontUIFontType.system } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.systemDetail()", { CTFontUIFontType.systemDetail } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.toolTip()", { CTFontUIFontType.toolTip } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.toolbar()", { CTFontUIFontType.toolbar } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.user()", { CTFontUIFontType.user } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.userFixedPitch()", { CTFontUIFontType.userFixedPitch } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.utilityWindowTitle()", { CTFontUIFontType.utilityWindowTitle } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.views()", { CTFontUIFontType.views } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFontUIFontType.windowTitle()", { CTFontUIFontType.windowTitle } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    try выполнить(&память, "CoreText.CTFontUIFontType.!=(CTFontUIFontType,CTFontUIFontType)", { $0 != $1 } as @Sendable (CTFontUIFontType, CTFontUIFontType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFramePathFillRule.evenOdd()", { CTFramePathFillRule.evenOdd } as @Sendable () -> CTFramePathFillRule)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)", { $0.rawValue } as @Sendable (CTFramePathFillRule) -> UInt32)
    } else {
        try обработать("CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFramePathFillRule.init(rawValue:UInt32)", { CTFramePathFillRule(rawValue: $0) } as @Sendable (UInt32) -> CTFramePathFillRule?)
    try выполнить(&память, "CoreText.CTFramePathFillRule.!=(CTFramePathFillRule,CTFramePathFillRule)", { $0 != $1 } as @Sendable (CTFramePathFillRule, CTFramePathFillRule) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFramePathFillRule.windingNumber()", { CTFramePathFillRule.windingNumber } as @Sendable () -> CTFramePathFillRule)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)", { $0.rawValue } as @Sendable (CTFramePathFillRule) -> UInt32)
    } else {
        try обработать("CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFramePathFillRule.init(rawValue:UInt32)", { CTFramePathFillRule(rawValue: $0) } as @Sendable (UInt32) -> CTFramePathFillRule?)
    try выполнить(&память, "CoreText.CTFramePathFillRule.!=(CTFramePathFillRule,CTFramePathFillRule)", { $0 != $1 } as @Sendable (CTFramePathFillRule, CTFramePathFillRule) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFrameProgression.leftToRight()", { CTFrameProgression.leftToRight } as @Sendable () -> CTFrameProgression)
}
@MainActor func часть720(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFrameProgression.rawValue(CTFrameProgression)", { $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32)
    } else {
        try обработать("CoreText.CTFrameProgression.rawValue(CTFrameProgression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFrameProgression.init(rawValue:UInt32)", { CTFrameProgression(rawValue: $0) } as @Sendable (UInt32) -> CTFrameProgression?)
    try выполнить(&память, "CoreText.CTFrameProgression.!=(CTFrameProgression,CTFrameProgression)", { $0 != $1 } as @Sendable (CTFrameProgression, CTFrameProgression) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFrameProgression.rightToLeft()", { CTFrameProgression.rightToLeft } as @Sendable () -> CTFrameProgression)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFrameProgression.rawValue(CTFrameProgression)", { $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32)
    } else {
        try обработать("CoreText.CTFrameProgression.rawValue(CTFrameProgression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFrameProgression.init(rawValue:UInt32)", { CTFrameProgression(rawValue: $0) } as @Sendable (UInt32) -> CTFrameProgression?)
    try выполнить(&память, "CoreText.CTFrameProgression.!=(CTFrameProgression,CTFrameProgression)", { $0 != $1 } as @Sendable (CTFrameProgression, CTFrameProgression) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTFrameProgression.topToBottom()", { CTFrameProgression.topToBottom } as @Sendable () -> CTFrameProgression)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFrameProgression.rawValue(CTFrameProgression)", { $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32)
    } else {
        try обработать("CoreText.CTFrameProgression.rawValue(CTFrameProgression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTFrameProgression.init(rawValue:UInt32)", { CTFrameProgression(rawValue: $0) } as @Sendable (UInt32) -> CTFrameProgression?)
    try выполнить(&память, "CoreText.CTFrameProgression.!=(CTFrameProgression,CTFrameProgression)", { $0 != $1 } as @Sendable (CTFrameProgression, CTFrameProgression) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTLineBreakMode.byCharWrapping()", { CTLineBreakMode.byCharWrapping } as @Sendable () -> CTLineBreakMode)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineBreakMode.init(rawValue:UInt8)", { CTLineBreakMode(rawValue: $0) } as @Sendable (UInt8) -> CTLineBreakMode?)
    try выполнить(&память, "CoreText.CTLineBreakMode.!=(CTLineBreakMode,CTLineBreakMode)", { $0 != $1 } as @Sendable (CTLineBreakMode, CTLineBreakMode) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTLineBreakMode.byClipping()", { CTLineBreakMode.byClipping } as @Sendable () -> CTLineBreakMode)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineBreakMode.init(rawValue:UInt8)", { CTLineBreakMode(rawValue: $0) } as @Sendable (UInt8) -> CTLineBreakMode?)
    try выполнить(&память, "CoreText.CTLineBreakMode.!=(CTLineBreakMode,CTLineBreakMode)", { $0 != $1 } as @Sendable (CTLineBreakMode, CTLineBreakMode) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTLineBreakMode.byTruncatingHead()", { CTLineBreakMode.byTruncatingHead } as @Sendable () -> CTLineBreakMode)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineBreakMode.init(rawValue:UInt8)", { CTLineBreakMode(rawValue: $0) } as @Sendable (UInt8) -> CTLineBreakMode?)
    try выполнить(&память, "CoreText.CTLineBreakMode.!=(CTLineBreakMode,CTLineBreakMode)", { $0 != $1 } as @Sendable (CTLineBreakMode, CTLineBreakMode) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTLineBreakMode.byTruncatingMiddle()", { CTLineBreakMode.byTruncatingMiddle } as @Sendable () -> CTLineBreakMode)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineBreakMode.init(rawValue:UInt8)", { CTLineBreakMode(rawValue: $0) } as @Sendable (UInt8) -> CTLineBreakMode?)
    try выполнить(&память, "CoreText.CTLineBreakMode.!=(CTLineBreakMode,CTLineBreakMode)", { $0 != $1 } as @Sendable (CTLineBreakMode, CTLineBreakMode) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть768(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineBreakMode.byTruncatingTail()", { CTLineBreakMode.byTruncatingTail } as @Sendable () -> CTLineBreakMode)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineBreakMode.init(rawValue:UInt8)", { CTLineBreakMode(rawValue: $0) } as @Sendable (UInt8) -> CTLineBreakMode?)
    try выполнить(&память, "CoreText.CTLineBreakMode.!=(CTLineBreakMode,CTLineBreakMode)", { $0 != $1 } as @Sendable (CTLineBreakMode, CTLineBreakMode) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTLineBreakMode.byWordWrapping()", { CTLineBreakMode.byWordWrapping } as @Sendable () -> CTLineBreakMode)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineBreakMode.init(rawValue:UInt8)", { CTLineBreakMode(rawValue: $0) } as @Sendable (UInt8) -> CTLineBreakMode?)
    try выполнить(&память, "CoreText.CTLineBreakMode.!=(CTLineBreakMode,CTLineBreakMode)", { $0 != $1 } as @Sendable (CTLineBreakMode, CTLineBreakMode) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTLineTruncationType.end()", { CTLineTruncationType.end } as @Sendable () -> CTLineTruncationType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)", { $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32)
    } else {
        try обработать("CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineTruncationType.init(rawValue:UInt32)", { CTLineTruncationType(rawValue: $0) } as @Sendable (UInt32) -> CTLineTruncationType?)
    try выполнить(&память, "CoreText.CTLineTruncationType.!=(CTLineTruncationType,CTLineTruncationType)", { $0 != $1 } as @Sendable (CTLineTruncationType, CTLineTruncationType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTLineTruncationType.middle()", { CTLineTruncationType.middle } as @Sendable () -> CTLineTruncationType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)", { $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32)
    } else {
        try обработать("CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineTruncationType.init(rawValue:UInt32)", { CTLineTruncationType(rawValue: $0) } as @Sendable (UInt32) -> CTLineTruncationType?)
    try выполнить(&память, "CoreText.CTLineTruncationType.!=(CTLineTruncationType,CTLineTruncationType)", { $0 != $1 } as @Sendable (CTLineTruncationType, CTLineTruncationType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTLineTruncationType.start()", { CTLineTruncationType.start } as @Sendable () -> CTLineTruncationType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)", { $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32)
    } else {
        try обработать("CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTLineTruncationType.init(rawValue:UInt32)", { CTLineTruncationType(rawValue: $0) } as @Sendable (UInt32) -> CTLineTruncationType?)
    try выполнить(&память, "CoreText.CTLineTruncationType.!=(CTLineTruncationType,CTLineTruncationType)", { $0 != $1 } as @Sendable (CTLineTruncationType, CTLineTruncationType) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.alignment()", { CTParagraphStyleSpecifier.alignment } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.baseWritingDirection()", { CTParagraphStyleSpecifier.baseWritingDirection } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть816(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.count()", { CTParagraphStyleSpecifier.count } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.defaultTabInterval()", { CTParagraphStyleSpecifier.defaultTabInterval } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.firstLineHeadIndent()", { CTParagraphStyleSpecifier.firstLineHeadIndent } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.headIndent()", { CTParagraphStyleSpecifier.headIndent } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.lineBoundsOptions()", { CTParagraphStyleSpecifier.lineBoundsOptions } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.lineBreakMode()", { CTParagraphStyleSpecifier.lineBreakMode } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.lineHeightMultiple()", { CTParagraphStyleSpecifier.lineHeightMultiple } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
}
@MainActor func часть864(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.lineSpacingAdjustment()", { CTParagraphStyleSpecifier.lineSpacingAdjustment } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.maximumLineHeight()", { CTParagraphStyleSpecifier.maximumLineHeight } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.maximumLineSpacing()", { CTParagraphStyleSpecifier.maximumLineSpacing } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.minimumLineHeight()", { CTParagraphStyleSpecifier.minimumLineHeight } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.minimumLineSpacing()", { CTParagraphStyleSpecifier.minimumLineSpacing } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.paragraphSpacing()", { CTParagraphStyleSpecifier.paragraphSpacing } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.paragraphSpacingBefore()", { CTParagraphStyleSpecifier.paragraphSpacingBefore } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
}
@MainActor func часть912(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.tabStops()", { CTParagraphStyleSpecifier.tabStops } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.tailIndent()", { CTParagraphStyleSpecifier.tailIndent } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.!=(CTParagraphStyleSpecifier,CTParagraphStyleSpecifier)", { $0 != $1 } as @Sendable (CTParagraphStyleSpecifier, CTParagraphStyleSpecifier) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyAlignment.auto()", { CTRubyAlignment.auto } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    try выполнить(&память, "CoreText.CTRubyAlignment.!=(CTRubyAlignment,CTRubyAlignment)", { $0 != $1 } as @Sendable (CTRubyAlignment, CTRubyAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyAlignment.center()", { CTRubyAlignment.center } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    try выполнить(&память, "CoreText.CTRubyAlignment.!=(CTRubyAlignment,CTRubyAlignment)", { $0 != $1 } as @Sendable (CTRubyAlignment, CTRubyAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyAlignment.distributeLetter()", { CTRubyAlignment.distributeLetter } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    try выполнить(&память, "CoreText.CTRubyAlignment.!=(CTRubyAlignment,CTRubyAlignment)", { $0 != $1 } as @Sendable (CTRubyAlignment, CTRubyAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyAlignment.distributeSpace()", { CTRubyAlignment.distributeSpace } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    try выполнить(&память, "CoreText.CTRubyAlignment.!=(CTRubyAlignment,CTRubyAlignment)", { $0 != $1 } as @Sendable (CTRubyAlignment, CTRubyAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyAlignment.end()", { CTRubyAlignment.end } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
}
@MainActor func часть960(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyAlignment.!=(CTRubyAlignment,CTRubyAlignment)", { $0 != $1 } as @Sendable (CTRubyAlignment, CTRubyAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyAlignment.invalid()", { CTRubyAlignment.invalid } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    try выполнить(&память, "CoreText.CTRubyAlignment.!=(CTRubyAlignment,CTRubyAlignment)", { $0 != $1 } as @Sendable (CTRubyAlignment, CTRubyAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyAlignment.lineEdge()", { CTRubyAlignment.lineEdge } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    try выполнить(&память, "CoreText.CTRubyAlignment.!=(CTRubyAlignment,CTRubyAlignment)", { $0 != $1 } as @Sendable (CTRubyAlignment, CTRubyAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyAlignment.start()", { CTRubyAlignment.start } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    try выполнить(&память, "CoreText.CTRubyAlignment.!=(CTRubyAlignment,CTRubyAlignment)", { $0 != $1 } as @Sendable (CTRubyAlignment, CTRubyAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyOverhang.auto()", { CTRubyOverhang.auto } as @Sendable () -> CTRubyOverhang)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyOverhang.init(rawValue:UInt8)", { CTRubyOverhang(rawValue: $0) } as @Sendable (UInt8) -> CTRubyOverhang?)
    try выполнить(&память, "CoreText.CTRubyOverhang.!=(CTRubyOverhang,CTRubyOverhang)", { $0 != $1 } as @Sendable (CTRubyOverhang, CTRubyOverhang) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyOverhang.end()", { CTRubyOverhang.end } as @Sendable () -> CTRubyOverhang)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyOverhang.init(rawValue:UInt8)", { CTRubyOverhang(rawValue: $0) } as @Sendable (UInt8) -> CTRubyOverhang?)
    try выполнить(&память, "CoreText.CTRubyOverhang.!=(CTRubyOverhang,CTRubyOverhang)", { $0 != $1 } as @Sendable (CTRubyOverhang, CTRubyOverhang) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyOverhang.invalid()", { CTRubyOverhang.invalid } as @Sendable () -> CTRubyOverhang)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyOverhang.init(rawValue:UInt8)", { CTRubyOverhang(rawValue: $0) } as @Sendable (UInt8) -> CTRubyOverhang?)
    try выполнить(&память, "CoreText.CTRubyOverhang.!=(CTRubyOverhang,CTRubyOverhang)", { $0 != $1 } as @Sendable (CTRubyOverhang, CTRubyOverhang) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyOverhang.none()", { CTRubyOverhang.none } as @Sendable () -> CTRubyOverhang)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1008(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyOverhang.init(rawValue:UInt8)", { CTRubyOverhang(rawValue: $0) } as @Sendable (UInt8) -> CTRubyOverhang?)
    try выполнить(&память, "CoreText.CTRubyOverhang.!=(CTRubyOverhang,CTRubyOverhang)", { $0 != $1 } as @Sendable (CTRubyOverhang, CTRubyOverhang) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyOverhang.start()", { CTRubyOverhang.start } as @Sendable () -> CTRubyOverhang)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyOverhang.init(rawValue:UInt8)", { CTRubyOverhang(rawValue: $0) } as @Sendable (UInt8) -> CTRubyOverhang?)
    try выполнить(&память, "CoreText.CTRubyOverhang.!=(CTRubyOverhang,CTRubyOverhang)", { $0 != $1 } as @Sendable (CTRubyOverhang, CTRubyOverhang) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyPosition.after()", { CTRubyPosition.after } as @Sendable () -> CTRubyPosition)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyPosition.init(rawValue:UInt8)", { CTRubyPosition(rawValue: $0) } as @Sendable (UInt8) -> CTRubyPosition?)
    try выполнить(&память, "CoreText.CTRubyPosition.!=(CTRubyPosition,CTRubyPosition)", { $0 != $1 } as @Sendable (CTRubyPosition, CTRubyPosition) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyPosition.before()", { CTRubyPosition.before } as @Sendable () -> CTRubyPosition)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyPosition.init(rawValue:UInt8)", { CTRubyPosition(rawValue: $0) } as @Sendable (UInt8) -> CTRubyPosition?)
    try выполнить(&память, "CoreText.CTRubyPosition.!=(CTRubyPosition,CTRubyPosition)", { $0 != $1 } as @Sendable (CTRubyPosition, CTRubyPosition) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyPosition.count()", { CTRubyPosition.count } as @Sendable () -> CTRubyPosition)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyPosition.init(rawValue:UInt8)", { CTRubyPosition(rawValue: $0) } as @Sendable (UInt8) -> CTRubyPosition?)
    try выполнить(&память, "CoreText.CTRubyPosition.!=(CTRubyPosition,CTRubyPosition)", { $0 != $1 } as @Sendable (CTRubyPosition, CTRubyPosition) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyPosition.inline()", { CTRubyPosition.inline } as @Sendable () -> CTRubyPosition)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyPosition.init(rawValue:UInt8)", { CTRubyPosition(rawValue: $0) } as @Sendable (UInt8) -> CTRubyPosition?)
    try выполнить(&память, "CoreText.CTRubyPosition.!=(CTRubyPosition,CTRubyPosition)", { $0 != $1 } as @Sendable (CTRubyPosition, CTRubyPosition) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRubyPosition.interCharacter()", { CTRubyPosition.interCharacter } as @Sendable () -> CTRubyPosition)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRubyPosition.init(rawValue:UInt8)", { CTRubyPosition(rawValue: $0) } as @Sendable (UInt8) -> CTRubyPosition?)
    try выполнить(&память, "CoreText.CTRubyPosition.!=(CTRubyPosition,CTRubyPosition)", { $0 != $1 } as @Sendable (CTRubyPosition, CTRubyPosition) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRunStatus.hasNonIdentityMatrix()", { CTRunStatus.hasNonIdentityMatrix } as @Sendable () -> CTRunStatus)
}
@MainActor func часть1056(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRunStatus.rawValue(CTRunStatus)", { $0.rawValue } as @Sendable (CTRunStatus) -> UInt32)
    } else {
        try обработать("CoreText.CTRunStatus.rawValue(CTRunStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRunStatus.init(rawValue:UInt32)", { CTRunStatus(rawValue: $0) } as @Sendable (UInt32) -> CTRunStatus)
    try выполнить(&память, "CoreText.CTRunStatus.!=(CTRunStatus,CTRunStatus)", { $0 != $1 } as @Sendable (CTRunStatus, CTRunStatus) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRunStatus.nonMonotonic()", { CTRunStatus.nonMonotonic } as @Sendable () -> CTRunStatus)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRunStatus.rawValue(CTRunStatus)", { $0.rawValue } as @Sendable (CTRunStatus) -> UInt32)
    } else {
        try обработать("CoreText.CTRunStatus.rawValue(CTRunStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRunStatus.init(rawValue:UInt32)", { CTRunStatus(rawValue: $0) } as @Sendable (UInt32) -> CTRunStatus)
    try выполнить(&память, "CoreText.CTRunStatus.!=(CTRunStatus,CTRunStatus)", { $0 != $1 } as @Sendable (CTRunStatus, CTRunStatus) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTRunStatus.rightToLeft()", { CTRunStatus.rightToLeft } as @Sendable () -> CTRunStatus)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRunStatus.rawValue(CTRunStatus)", { $0.rawValue } as @Sendable (CTRunStatus) -> UInt32)
    } else {
        try обработать("CoreText.CTRunStatus.rawValue(CTRunStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTRunStatus.init(rawValue:UInt32)", { CTRunStatus(rawValue: $0) } as @Sendable (UInt32) -> CTRunStatus)
    try выполнить(&память, "CoreText.CTRunStatus.!=(CTRunStatus,CTRunStatus)", { $0 != $1 } as @Sendable (CTRunStatus, CTRunStatus) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTTextAlignment.center()", { CTTextAlignment.center } as @Sendable () -> CTTextAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTTextAlignment.init(rawValue:UInt8)", { CTTextAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTTextAlignment?)
    try выполнить(&память, "CoreText.CTTextAlignment.!=(CTTextAlignment,CTTextAlignment)", { $0 != $1 } as @Sendable (CTTextAlignment, CTTextAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTTextAlignment.justified()", { CTTextAlignment.justified } as @Sendable () -> CTTextAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTTextAlignment.init(rawValue:UInt8)", { CTTextAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTTextAlignment?)
    try выполнить(&память, "CoreText.CTTextAlignment.!=(CTTextAlignment,CTTextAlignment)", { $0 != $1 } as @Sendable (CTTextAlignment, CTTextAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTTextAlignment.left()", { CTTextAlignment.left } as @Sendable () -> CTTextAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTTextAlignment.init(rawValue:UInt8)", { CTTextAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTTextAlignment?)
    try выполнить(&память, "CoreText.CTTextAlignment.!=(CTTextAlignment,CTTextAlignment)", { $0 != $1 } as @Sendable (CTTextAlignment, CTTextAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTTextAlignment.natural()", { CTTextAlignment.natural } as @Sendable () -> CTTextAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTTextAlignment.init(rawValue:UInt8)", { CTTextAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTTextAlignment?)
    try выполнить(&память, "CoreText.CTTextAlignment.!=(CTTextAlignment,CTTextAlignment)", { $0 != $1 } as @Sendable (CTTextAlignment, CTTextAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1104(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTTextAlignment.right()", { CTTextAlignment.right } as @Sendable () -> CTTextAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTTextAlignment.init(rawValue:UInt8)", { CTTextAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTTextAlignment?)
    try выполнить(&память, "CoreText.CTTextAlignment.!=(CTTextAlignment,CTTextAlignment)", { $0 != $1 } as @Sendable (CTTextAlignment, CTTextAlignment) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTUnderlineStyle.double()", { CTUnderlineStyle.double } as @Sendable () -> CTUnderlineStyle)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)", { $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTUnderlineStyle.init(rawValue:Int32)", { CTUnderlineStyle(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyle)
    try выполнить(&память, "CoreText.CTUnderlineStyle.!=(CTUnderlineStyle,CTUnderlineStyle)", { $0 != $1 } as @Sendable (CTUnderlineStyle, CTUnderlineStyle) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTUnderlineStyle.single()", { CTUnderlineStyle.single } as @Sendable () -> CTUnderlineStyle)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)", { $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTUnderlineStyle.init(rawValue:Int32)", { CTUnderlineStyle(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyle)
    try выполнить(&память, "CoreText.CTUnderlineStyle.!=(CTUnderlineStyle,CTUnderlineStyle)", { $0 != $1 } as @Sendable (CTUnderlineStyle, CTUnderlineStyle) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTUnderlineStyle.thick()", { CTUnderlineStyle.thick } as @Sendable () -> CTUnderlineStyle)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)", { $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTUnderlineStyle.init(rawValue:Int32)", { CTUnderlineStyle(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyle)
    try выполнить(&память, "CoreText.CTUnderlineStyle.!=(CTUnderlineStyle,CTUnderlineStyle)", { $0 != $1 } as @Sendable (CTUnderlineStyle, CTUnderlineStyle) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.patternDash()", { CTUnderlineStyleModifiers.patternDash } as @Sendable () -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)", { CTUnderlineStyleModifiers(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyleModifiers)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.!=(CTUnderlineStyleModifiers,CTUnderlineStyleModifiers)", { $0 != $1 } as @Sendable (CTUnderlineStyleModifiers, CTUnderlineStyleModifiers) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.patternDashDot()", { CTUnderlineStyleModifiers.patternDashDot } as @Sendable () -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)", { CTUnderlineStyleModifiers(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyleModifiers)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.!=(CTUnderlineStyleModifiers,CTUnderlineStyleModifiers)", { $0 != $1 } as @Sendable (CTUnderlineStyleModifiers, CTUnderlineStyleModifiers) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.patternDashDotDot()", { CTUnderlineStyleModifiers.patternDashDotDot } as @Sendable () -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)", { CTUnderlineStyleModifiers(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyleModifiers)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.!=(CTUnderlineStyleModifiers,CTUnderlineStyleModifiers)", { $0 != $1 } as @Sendable (CTUnderlineStyleModifiers, CTUnderlineStyleModifiers) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1152(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.patternDot()", { CTUnderlineStyleModifiers.patternDot } as @Sendable () -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)", { CTUnderlineStyleModifiers(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyleModifiers)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.!=(CTUnderlineStyleModifiers,CTUnderlineStyleModifiers)", { $0 != $1 } as @Sendable (CTUnderlineStyleModifiers, CTUnderlineStyleModifiers) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.patternSolid()", { CTUnderlineStyleModifiers.patternSolid } as @Sendable () -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)", { CTUnderlineStyleModifiers(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyleModifiers)
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.!=(CTUnderlineStyleModifiers,CTUnderlineStyleModifiers)", { $0 != $1 } as @Sendable (CTUnderlineStyleModifiers, CTUnderlineStyleModifiers) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTWritingDirection.leftToRight()", { CTWritingDirection.leftToRight } as @Sendable () -> CTWritingDirection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTWritingDirection.rawValue(CTWritingDirection)", { $0.rawValue } as @Sendable (CTWritingDirection) -> Int8)
    } else {
        try обработать("CoreText.CTWritingDirection.rawValue(CTWritingDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTWritingDirection.init(rawValue:Int8)", { CTWritingDirection(rawValue: $0) } as @Sendable (Int8) -> CTWritingDirection?)
    try выполнить(&память, "CoreText.CTWritingDirection.!=(CTWritingDirection,CTWritingDirection)", { $0 != $1 } as @Sendable (CTWritingDirection, CTWritingDirection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTWritingDirection.natural()", { CTWritingDirection.natural } as @Sendable () -> CTWritingDirection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTWritingDirection.rawValue(CTWritingDirection)", { $0.rawValue } as @Sendable (CTWritingDirection) -> Int8)
    } else {
        try обработать("CoreText.CTWritingDirection.rawValue(CTWritingDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTWritingDirection.init(rawValue:Int8)", { CTWritingDirection(rawValue: $0) } as @Sendable (Int8) -> CTWritingDirection?)
    try выполнить(&память, "CoreText.CTWritingDirection.!=(CTWritingDirection,CTWritingDirection)", { $0 != $1 } as @Sendable (CTWritingDirection, CTWritingDirection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "CoreText.CTWritingDirection.rightToLeft()", { CTWritingDirection.rightToLeft } as @Sendable () -> CTWritingDirection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTWritingDirection.rawValue(CTWritingDirection)", { $0.rawValue } as @Sendable (CTWritingDirection) -> Int8)
    } else {
        try обработать("CoreText.CTWritingDirection.rawValue(CTWritingDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "CoreText.CTWritingDirection.init(rawValue:Int8)", { CTWritingDirection(rawValue: $0) } as @Sendable (Int8) -> CTWritingDirection?)
    try выполнить(&память, "CoreText.CTWritingDirection.!=(CTWritingDirection,CTWritingDirection)", { $0 != $1 } as @Sendable (CTWritingDirection, CTWritingDirection) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
do {
    var память = ПамятьAPI()
    try часть0(&память)
    try часть48(&память)
    try часть96(&память)
    try часть144(&память)
    try часть192(&память)
    try часть240(&память)
    try часть288(&память)
    try часть336(&память)
    try часть384(&память)
    try часть432(&память)
    try часть480(&память)
    try часть528(&память)
    try часть576(&память)
    try часть624(&память)
    try часть672(&память)
    try часть720(&память)
    try часть768(&память)
    try часть816(&память)
    try часть864(&память)
    try часть912(&память)
    try часть960(&память)
    try часть1008(&память)
    try часть1056(&память)
    try часть1104(&память)
    try часть1152(&память)
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
