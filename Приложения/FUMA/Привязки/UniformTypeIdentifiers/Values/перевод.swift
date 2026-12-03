// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
import Swift
import UniformTypeIdentifiers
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
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.filenameExtension()", { UTTagClass.filenameExtension } as @MainActor @Sendable () -> UTTagClass)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.filenameExtension()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.filenameExtension()", { UTTagClass.filenameExtension } as @MainActor @Sendable () -> UTTagClass)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.filenameExtension()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.==(UTTagClass,UTTagClass)", { $0 == $1 } as @MainActor @Sendable (UTTagClass, UTTagClass) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.==(UTTagClass,UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.!=(UTTagClass,UTTagClass)", { $0 != $1 } as @MainActor @Sendable (UTTagClass, UTTagClass) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.!=(UTTagClass,UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.hashValue(UTTagClass)", { $0.hashValue } as @MainActor @Sendable (UTTagClass) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.hashValue(UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.hashValue(UTTagClass)", { $0.hashValue } as @MainActor @Sendable (UTTagClass) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.hashValue(UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.mimeType()", { UTTagClass.mimeType } as @MainActor @Sendable () -> UTTagClass)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.mimeType()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.mimeType()", { UTTagClass.mimeType } as @MainActor @Sendable () -> UTTagClass)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.mimeType()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.==(UTTagClass,UTTagClass)", { $0 == $1 } as @MainActor @Sendable (UTTagClass, UTTagClass) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.==(UTTagClass,UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.!=(UTTagClass,UTTagClass)", { $0 != $1 } as @MainActor @Sendable (UTTagClass, UTTagClass) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.!=(UTTagClass,UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.hashValue(UTTagClass)", { $0.hashValue } as @MainActor @Sendable (UTTagClass) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.hashValue(UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.hashValue(UTTagClass)", { $0.hashValue } as @MainActor @Sendable (UTTagClass) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.hashValue(UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.ahap()", { UTType.ahap } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.ahap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.ahap()", { UTType.ahap } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.ahap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.aiff()", { UTType.aiff } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.aiff()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.aiff()", { UTType.aiff } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.aiff()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.aliasFile()", { UTType.aliasFile } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.aliasFile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.aliasFile()", { UTType.aliasFile } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.aliasFile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.appleArchive()", { UTType.appleArchive } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.appleArchive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.appleArchive()", { UTType.appleArchive } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.appleArchive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.appleProtectedMPEG4Audio()", { UTType.appleProtectedMPEG4Audio } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.appleProtectedMPEG4Audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.appleProtectedMPEG4Audio()", { UTType.appleProtectedMPEG4Audio } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.appleProtectedMPEG4Audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.appleProtectedMPEG4Video()", { UTType.appleProtectedMPEG4Video } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.appleProtectedMPEG4Video()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.appleProtectedMPEG4Video()", { UTType.appleProtectedMPEG4Video } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.appleProtectedMPEG4Video()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.appleScript()", { UTType.appleScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.appleScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.appleScript()", { UTType.appleScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.appleScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.application()", { UTType.application } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.application()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.application()", { UTType.application } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.application()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.applicationBundle()", { UTType.applicationBundle } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.applicationBundle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.applicationBundle()", { UTType.applicationBundle } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.applicationBundle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.applicationExtension()", { UTType.applicationExtension } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.applicationExtension()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.applicationExtension()", { UTType.applicationExtension } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.applicationExtension()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.arReferenceObject()", { UTType.arReferenceObject } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.arReferenceObject()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.arReferenceObject()", { UTType.arReferenceObject } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.arReferenceObject()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.archive()", { UTType.archive } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.archive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.archive()", { UTType.archive } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.archive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.assemblyLanguageSource()", { UTType.assemblyLanguageSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.assemblyLanguageSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.assemblyLanguageSource()", { UTType.assemblyLanguageSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.assemblyLanguageSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.audio()", { UTType.audio } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.audio()", { UTType.audio } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.audiovisualContent()", { UTType.audiovisualContent } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.audiovisualContent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.audiovisualContent()", { UTType.audiovisualContent } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.audiovisualContent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.avi()", { UTType.avi } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.avi()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.avi()", { UTType.avi } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.avi()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.binaryPropertyList()", { UTType.binaryPropertyList } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.binaryPropertyList()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.binaryPropertyList()", { UTType.binaryPropertyList } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.binaryPropertyList()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.bmp()", { UTType.bmp } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.bmp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.bmp()", { UTType.bmp } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.bmp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.bookmark()", { UTType.bookmark } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.bookmark()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.bookmark()", { UTType.bookmark } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.bookmark()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.bundle()", { UTType.bundle } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.bundle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.bundle()", { UTType.bundle } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.bundle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.bz2()", { UTType.bz2 } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.bz2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.bz2()", { UTType.bz2 } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.bz2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.cHeader()", { UTType.cHeader } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.cHeader()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.cHeader()", { UTType.cHeader } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.cHeader()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.cPlusPlusHeader()", { UTType.cPlusPlusHeader } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.cPlusPlusHeader()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.cPlusPlusHeader()", { UTType.cPlusPlusHeader } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.cPlusPlusHeader()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.cPlusPlusSource()", { UTType.cPlusPlusSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.cPlusPlusSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.cPlusPlusSource()", { UTType.cPlusPlusSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.cPlusPlusSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.cSource()", { UTType.cSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.cSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.cSource()", { UTType.cSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.cSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.calendarEvent()", { UTType.calendarEvent } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.calendarEvent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.calendarEvent()", { UTType.calendarEvent } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.calendarEvent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.commaSeparatedText()", { UTType.commaSeparatedText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.commaSeparatedText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.commaSeparatedText()", { UTType.commaSeparatedText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.commaSeparatedText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.compositeContent()", { UTType.compositeContent } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.compositeContent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.compositeContent()", { UTType.compositeContent } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.compositeContent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.contact()", { UTType.contact } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.contact()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.contact()", { UTType.contact } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.contact()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.content()", { UTType.content } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.content()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.content()", { UTType.content } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.content()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.css()", { UTType.css } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.css()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.css()", { UTType.css } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.css()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.data()", { UTType.data } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.data()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.data()", { UTType.data } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.data()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.database()", { UTType.database } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.database()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.database()", { UTType.database } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.database()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.delimitedText()", { UTType.delimitedText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.delimitedText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.delimitedText()", { UTType.delimitedText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.delimitedText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.directory()", { UTType.directory } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.directory()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.directory()", { UTType.directory } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.directory()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.diskImage()", { UTType.diskImage } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.diskImage()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.diskImage()", { UTType.diskImage } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.diskImage()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.dng()", { UTType.dng } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.dng()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.dng()", { UTType.dng } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.dng()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.emailMessage()", { UTType.emailMessage } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.emailMessage()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.emailMessage()", { UTType.emailMessage } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.emailMessage()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.epub()", { UTType.epub } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.epub()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.epub()", { UTType.epub } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.epub()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.exe()", { UTType.exe } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.exe()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.exe()", { UTType.exe } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.exe()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.executable()", { UTType.executable } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.executable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.executable()", { UTType.executable } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.executable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.exr()", { UTType.exr } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.exr()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.exr()", { UTType.exr } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.exr()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.fileURL()", { UTType.fileURL } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.fileURL()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.fileURL()", { UTType.fileURL } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.fileURL()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.flatRTFD()", { UTType.flatRTFD } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.flatRTFD()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.flatRTFD()", { UTType.flatRTFD } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.flatRTFD()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.folder()", { UTType.folder } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.folder()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.folder()", { UTType.folder } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.folder()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.font()", { UTType.font } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.font()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.font()", { UTType.font } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.font()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.framework()", { UTType.framework } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.framework()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.framework()", { UTType.framework } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.framework()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.geoJSON()", { UTType.geoJSON } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.geoJSON()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.geoJSON()", { UTType.geoJSON } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.geoJSON()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.gif()", { UTType.gif } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.gif()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.gif()", { UTType.gif } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.gif()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.gzip()", { UTType.gzip } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.gzip()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.gzip()", { UTType.gzip } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.gzip()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.heic()", { UTType.heic } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.heic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.heic()", { UTType.heic } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.heic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.heics()", { UTType.heics } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.heics()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.heics()", { UTType.heics } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.heics()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.heif()", { UTType.heif } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.heif()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.heif()", { UTType.heif } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.heif()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.html()", { UTType.html } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.html()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.html()", { UTType.html } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.html()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.icns()", { UTType.icns } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.icns()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.icns()", { UTType.icns } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.icns()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.ico()", { UTType.ico } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.ico()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.ico()", { UTType.ico } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.ico()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.image()", { UTType.image } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.image()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.image()", { UTType.image } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.image()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.internetLocation()", { UTType.internetLocation } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.internetLocation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.internetLocation()", { UTType.internetLocation } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.internetLocation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.internetShortcut()", { UTType.internetShortcut } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.internetShortcut()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.internetShortcut()", { UTType.internetShortcut } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.internetShortcut()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.item()", { UTType.item } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.item()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.item()", { UTType.item } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.item()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.javaScript()", { UTType.javaScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.javaScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.javaScript()", { UTType.javaScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.javaScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.jpeg()", { UTType.jpeg } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.jpeg()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.jpeg()", { UTType.jpeg } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.jpeg()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.jpegxl()", { UTType.jpegxl } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.jpegxl()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.jpegxl()", { UTType.jpegxl } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.jpegxl()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.json()", { UTType.json } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.json()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.json()", { UTType.json } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.json()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть720(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.linkPresentationMetadata()", { UTType.linkPresentationMetadata } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.linkPresentationMetadata()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.linkPresentationMetadata()", { UTType.linkPresentationMetadata } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.linkPresentationMetadata()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.livePhoto()", { UTType.livePhoto } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.livePhoto()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.livePhoto()", { UTType.livePhoto } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.livePhoto()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.log()", { UTType.log } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.log()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.log()", { UTType.log } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.log()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.m3uPlaylist()", { UTType.m3uPlaylist } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.m3uPlaylist()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.m3uPlaylist()", { UTType.m3uPlaylist } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.m3uPlaylist()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть768(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.makefile()", { UTType.makefile } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.makefile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.makefile()", { UTType.makefile } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.makefile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.markdown()", { UTType.markdown } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.markdown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.markdown()", { UTType.markdown } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.markdown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.message()", { UTType.message } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.message()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.message()", { UTType.message } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.message()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.midi()", { UTType.midi } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.midi()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.midi()", { UTType.midi } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.midi()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mountPoint()", { UTType.mountPoint } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mountPoint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mountPoint()", { UTType.mountPoint } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mountPoint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть816(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.movie()", { UTType.movie } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.movie()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.movie()", { UTType.movie } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.movie()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mp3()", { UTType.mp3 } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mp3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mp3()", { UTType.mp3 } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mp3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg()", { UTType.mpeg } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg()", { UTType.mpeg } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg2TransportStream()", { UTType.mpeg2TransportStream } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg2TransportStream()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg2TransportStream()", { UTType.mpeg2TransportStream } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg2TransportStream()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть864(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg2Video()", { UTType.mpeg2Video } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg2Video()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg2Video()", { UTType.mpeg2Video } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg2Video()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg4Audio()", { UTType.mpeg4Audio } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg4Audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg4Audio()", { UTType.mpeg4Audio } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg4Audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg4Movie()", { UTType.mpeg4Movie } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg4Movie()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.mpeg4Movie()", { UTType.mpeg4Movie } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.mpeg4Movie()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.objectiveCPlusPlusSource()", { UTType.objectiveCPlusPlusSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.objectiveCPlusPlusSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.objectiveCPlusPlusSource()", { UTType.objectiveCPlusPlusSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.objectiveCPlusPlusSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть912(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.objectiveCSource()", { UTType.objectiveCSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.objectiveCSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.objectiveCSource()", { UTType.objectiveCSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.objectiveCSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.osaScript()", { UTType.osaScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.osaScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.osaScript()", { UTType.osaScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.osaScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.osaScriptBundle()", { UTType.osaScriptBundle } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.osaScriptBundle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.osaScriptBundle()", { UTType.osaScriptBundle } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.osaScriptBundle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.package()", { UTType.package } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.package()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.package()", { UTType.package } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.package()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.pdf()", { UTType.pdf } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.pdf()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.pdf()", { UTType.pdf } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.pdf()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть960(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.perlScript()", { UTType.perlScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.perlScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.perlScript()", { UTType.perlScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.perlScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.phpScript()", { UTType.phpScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.phpScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.phpScript()", { UTType.phpScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.phpScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.pkcs12()", { UTType.pkcs12 } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.pkcs12()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.pkcs12()", { UTType.pkcs12 } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.pkcs12()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.plainText()", { UTType.plainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.plainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.plainText()", { UTType.plainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.plainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
}
@MainActor func часть1008(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.playlist()", { UTType.playlist } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.playlist()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.playlist()", { UTType.playlist } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.playlist()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.pluginBundle()", { UTType.pluginBundle } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.pluginBundle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.pluginBundle()", { UTType.pluginBundle } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.pluginBundle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 15.2, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.png()", { UTType.png } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.png()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.2, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.png()", { UTType.png } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.png()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.presentation()", { UTType.presentation } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.presentation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.presentation()", { UTType.presentation } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.presentation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1056(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.propertyList()", { UTType.propertyList } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.propertyList()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.propertyList()", { UTType.propertyList } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.propertyList()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.pythonScript()", { UTType.pythonScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.pythonScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.pythonScript()", { UTType.pythonScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.pythonScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.quickLookGenerator()", { UTType.quickLookGenerator } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.quickLookGenerator()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.quickLookGenerator()", { UTType.quickLookGenerator } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.quickLookGenerator()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.quickTimeMovie()", { UTType.quickTimeMovie } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.quickTimeMovie()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.quickTimeMovie()", { UTType.quickTimeMovie } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.quickTimeMovie()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.rawImage()", { UTType.rawImage } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.rawImage()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.rawImage()", { UTType.rawImage } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.rawImage()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1104(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.realityFile()", { UTType.realityFile } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.realityFile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.realityFile()", { UTType.realityFile } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.realityFile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.resolvable()", { UTType.resolvable } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.resolvable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.resolvable()", { UTType.resolvable } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.resolvable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.rtf()", { UTType.rtf } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.rtf()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.rtf()", { UTType.rtf } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.rtf()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.rtfd()", { UTType.rtfd } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.rtfd()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.rtfd()", { UTType.rtfd } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.rtfd()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
}
@MainActor func часть1152(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.rubyScript()", { UTType.rubyScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.rubyScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.rubyScript()", { UTType.rubyScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.rubyScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.sceneKitScene()", { UTType.sceneKitScene } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.sceneKitScene()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.sceneKitScene()", { UTType.sceneKitScene } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.sceneKitScene()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.script()", { UTType.script } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.script()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.script()", { UTType.script } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.script()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.shellScript()", { UTType.shellScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.shellScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.shellScript()", { UTType.shellScript } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.shellScript()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.sourceCode()", { UTType.sourceCode } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.sourceCode()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1200(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.sourceCode()", { UTType.sourceCode } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.sourceCode()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.spotlightImporter()", { UTType.spotlightImporter } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.spotlightImporter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.spotlightImporter()", { UTType.spotlightImporter } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.spotlightImporter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.spreadsheet()", { UTType.spreadsheet } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.spreadsheet()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.spreadsheet()", { UTType.spreadsheet } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.spreadsheet()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.svg()", { UTType.svg } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.svg()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.svg()", { UTType.svg } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.svg()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.swiftSource()", { UTType.swiftSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.swiftSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.swiftSource()", { UTType.swiftSource } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.swiftSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1248(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.symbolicLink()", { UTType.symbolicLink } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.symbolicLink()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.symbolicLink()", { UTType.symbolicLink } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.symbolicLink()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.systemPreferencesPane()", { UTType.systemPreferencesPane } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.systemPreferencesPane()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.systemPreferencesPane()", { UTType.systemPreferencesPane } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.systemPreferencesPane()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.tabSeparatedText()", { UTType.tabSeparatedText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.tabSeparatedText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.tabSeparatedText()", { UTType.tabSeparatedText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.tabSeparatedText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.tarArchive()", { UTType.tarArchive } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.tarArchive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.tarArchive()", { UTType.tarArchive } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.tarArchive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1296(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.text()", { UTType.text } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.text()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.text()", { UTType.text } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.text()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.threeDContent()", { UTType.threeDContent } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.threeDContent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.threeDContent()", { UTType.threeDContent } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.threeDContent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.tiff()", { UTType.tiff } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.tiff()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.tiff()", { UTType.tiff } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.tiff()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.toDoItem()", { UTType.toDoItem } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.toDoItem()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.toDoItem()", { UTType.toDoItem } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.toDoItem()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.unixExecutable()", { UTType.unixExecutable } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.unixExecutable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.unixExecutable()", { UTType.unixExecutable } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.unixExecutable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1344(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.url()", { UTType.url } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.url()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.url()", { UTType.url } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.url()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.urlBookmarkData()", { UTType.urlBookmarkData } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.urlBookmarkData()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.urlBookmarkData()", { UTType.urlBookmarkData } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.urlBookmarkData()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.usd()", { UTType.usd } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.usd()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.usd()", { UTType.usd } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.usd()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.usdz()", { UTType.usdz } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.usdz()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.usdz()", { UTType.usdz } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.usdz()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1392(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.utf16ExternalPlainText()", { UTType.utf16ExternalPlainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.utf16ExternalPlainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.utf16ExternalPlainText()", { UTType.utf16ExternalPlainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.utf16ExternalPlainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.utf16PlainText()", { UTType.utf16PlainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.utf16PlainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.utf16PlainText()", { UTType.utf16PlainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.utf16PlainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 15.2, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.utf8PlainText()", { UTType.utf8PlainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.utf8PlainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.2, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.utf8PlainText()", { UTType.utf8PlainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.utf8PlainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.utf8TabSeparatedText()", { UTType.utf8TabSeparatedText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.utf8TabSeparatedText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.utf8TabSeparatedText()", { UTType.utf8TabSeparatedText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.utf8TabSeparatedText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1440(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.vCard()", { UTType.vCard } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.vCard()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.vCard()", { UTType.vCard } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.vCard()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.video()", { UTType.video } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.video()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.video()", { UTType.video } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.video()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.volume()", { UTType.volume } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.volume()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.volume()", { UTType.volume } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.volume()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.wav()", { UTType.wav } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.wav()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.wav()", { UTType.wav } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.wav()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.webArchive()", { UTType.webArchive } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.webArchive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.webArchive()", { UTType.webArchive } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.webArchive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1488(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.webP()", { UTType.webP } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.webP()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.webP()", { UTType.webP } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.webP()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.x509Certificate()", { UTType.x509Certificate } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.x509Certificate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.x509Certificate()", { UTType.x509Certificate } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.x509Certificate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.xml()", { UTType.xml } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.xml()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.xml()", { UTType.xml } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.xml()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.xmlPropertyList()", { UTType.xmlPropertyList } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.xmlPropertyList()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.xmlPropertyList()", { UTType.xmlPropertyList } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.xmlPropertyList()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
}
@MainActor func часть1536(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.xpcService()", { UTType.xpcService } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.xpcService()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.xpcService()", { UTType.xpcService } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.xpcService()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.yaml()", { UTType.yaml } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.yaml()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.yaml()", { UTType.yaml } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.yaml()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.zip()", { UTType.zip } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.zip()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.zip()", { UTType.zip } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.zip()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.hashValue(UTType)", { $0.hashValue } as @Sendable (UTType) -> Int)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.hashValue(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.plainText()", { UTType.plainText } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.plainText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.2, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.png()", { UTType.png } as @Sendable () -> UTType)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.png()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.==(UTType,UTType)", { $0 == $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.==(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.!=(UTType,UTType)", { $0 != $1 } as @Sendable (UTType, UTType) -> Bool)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.!=(UTType,UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.identifier(UTType)", { $0.identifier } as @Sendable (UTType) -> String)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.identifier(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTType.identifier(UTType)", { $0.identifier } as @Sendable (UTType) -> String)
    } else {
        try обработать("UniformTypeIdentifiers.UTType.identifier(UTType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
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
    try часть1200(&память)
    try часть1248(&память)
    try часть1296(&память)
    try часть1344(&память)
    try часть1392(&память)
    try часть1440(&память)
    try часть1488(&память)
    try часть1536(&память)
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
