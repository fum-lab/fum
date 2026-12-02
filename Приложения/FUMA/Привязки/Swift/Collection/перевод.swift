// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
import Swift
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
struct ФункцияAPI<A: Sendable, B: Sendable>: Sendable {
    let вызов: @Sendable (A) throws -> B
    private let длина: Int

    init(_ вызов: @escaping @Sendable (A) throws -> B) {
        self.init(длина: 1, вызов: вызов)
    }

    private init(длина: Int, вызов: @escaping @Sendable (A) throws -> B) {
        self.длина = длина
        self.вызов = вызов
    }

    func объединить<C>(_ правая: ФункцияAPI<A, B>,
                       через сведение: @escaping @Sendable (B, B) throws -> C) throws -> ФункцияAPI<A, C> {
        let размер = длина + правая.длина + 1
        guard размер <= 64 else { throw POSIXError(.E2BIG) }
        return ФункцияAPI<A, C>(длина: размер) { вход in
            let лево = try вызов(вход)
            let право = try правая.вызов(вход)
            return try сведение(лево, право)
        }
    }

    func затем<C>(_ другая: ФункцияAPI<B, C>) throws -> ФункцияAPI<A, C> {
        guard длина <= 64 - другая.длина else { throw POSIXError(.E2BIG) }
        return ФункцияAPI<A, C>(длина: длина + другая.длина) {
            try другая.вызов(вызов($0))
        }
    }
}
@MainActor func часть0(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "FUMA.Function.greaterThan(Int)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (Int) throws -> ФункцияAPI<Int, Bool>)
    try выполнить(&память, "FUMA.Function.order<Int>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (Int, Int) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<Int>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (Int, Int) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([Int],where:Int->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([Int],where:Int->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([Int],where:Int->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([Int],where:Int->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int],where:Int->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int],where:Int->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int],where:Int->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int],where:Int->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.prefix([Int],while:Int->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> [Int])
    try выполнить(&память, "Swift.Collection.drop([Int],while:Int->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([Int], ФункцияAPI<Int, Bool>) throws -> [Int])
    try выполнить(&память, "Swift.Collection.split([Int],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int], Int, Bool, ФункцияAPI<Int, Bool>) throws -> [[Int]])
    try выполнить(&память, "Swift.Collection.split([Int],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int], Int, Bool, ФункцияAPI<Int, Bool>) throws -> [[Int]])
    try выполнить(&память, "Swift.Collection.split([Int],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int], Int, Bool, ФункцияAPI<Int, Bool>) throws -> [[Int]])
    try выполнить(&память, "Swift.Collection.split([Int],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int], Int, Bool, ФункцияAPI<Int, Bool>) throws -> [[Int]])
    try выполнить(&память, "Swift.Collection.split([Int],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int], Int, Bool, ФункцияAPI<Int, Bool>) throws -> [[Int]])
    try выполнить(&память, "Swift.Collection.split([Int],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int], Int, Bool, ФункцияAPI<Int, Bool>) throws -> [[Int]])
    try выполнить(&память, "Swift.Sequence.min([Int],by:(Int,Int)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Int?)
    try выполнить(&память, "Swift.Sequence.max([Int],by:(Int,Int)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Int?)
    try выполнить(&память, "Swift.Sequence.max([Int],by:(Int,Int)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Int?)
    try выполнить(&память, "Swift.Sequence.starts([Int],with:[Int],by:(Int,Int)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int], [Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([Int],with:[Int],by:(Int,Int)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int], [Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int],[Int],by:(Int,Int)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int], [Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int],[Int],by:(Int,Int)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int], [Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int],[Int],by:(Int,Int)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int], [Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int],[Int],by:(Int,Int)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int], [Int], @escaping (@Sendable (Int, Int) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(Int8)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (Int8) throws -> ФункцияAPI<Int8, Bool>)
    try выполнить(&память, "FUMA.Function.order<Int8>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (Int8, Int8) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<Int8>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (Int8, Int8) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([Int8],where:Int8->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([Int8],where:Int8->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([Int8],where:Int8->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([Int8],where:Int8->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int8],where:Int8->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int8],where:Int8->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int8],where:Int8->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int8?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int8],where:Int8->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int8?)
    try выполнить(&память, "Swift.Collection.prefix([Int8],while:Int8->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> [Int8])
    try выполнить(&память, "Swift.Collection.drop([Int8],while:Int8->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> [Int8])
    try выполнить(&память, "Swift.Collection.split([Int8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int8], Int, Bool, ФункцияAPI<Int8, Bool>) throws -> [[Int8]])
    try выполнить(&память, "Swift.Collection.split([Int8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int8], Int, Bool, ФункцияAPI<Int8, Bool>) throws -> [[Int8]])
    try выполнить(&память, "Swift.Collection.split([Int8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int8], Int, Bool, ФункцияAPI<Int8, Bool>) throws -> [[Int8]])
    try выполнить(&память, "Swift.Collection.split([Int8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int8], Int, Bool, ФункцияAPI<Int8, Bool>) throws -> [[Int8]])
    try выполнить(&память, "Swift.Collection.split([Int8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int8], Int, Bool, ФункцияAPI<Int8, Bool>) throws -> [[Int8]])
    try выполнить(&память, "Swift.Collection.split([Int8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int8], Int, Bool, ФункцияAPI<Int8, Bool>) throws -> [[Int8]])
    try выполнить(&память, "Swift.Sequence.min([Int8],by:(Int8,Int8)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Int8?)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Sequence.max([Int8],by:(Int8,Int8)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Int8?)
    try выполнить(&память, "Swift.Sequence.max([Int8],by:(Int8,Int8)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Int8?)
    try выполнить(&память, "Swift.Sequence.starts([Int8],with:[Int8],by:(Int8,Int8)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int8], [Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([Int8],with:[Int8],by:(Int8,Int8)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int8], [Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int8],[Int8],by:(Int8,Int8)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int8], [Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int8],[Int8],by:(Int8,Int8)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int8], [Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int8],[Int8],by:(Int8,Int8)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int8], [Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int8],[Int8],by:(Int8,Int8)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int8], [Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(Int16)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (Int16) throws -> ФункцияAPI<Int16, Bool>)
    try выполнить(&память, "FUMA.Function.order<Int16>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (Int16, Int16) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<Int16>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (Int16, Int16) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([Int16],where:Int16->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([Int16],where:Int16->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([Int16],where:Int16->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([Int16],where:Int16->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int16],where:Int16->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int16],where:Int16->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int16],where:Int16->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> Int16?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int16],where:Int16->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> Int16?)
    try выполнить(&память, "Swift.Collection.prefix([Int16],while:Int16->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> [Int16])
    try выполнить(&память, "Swift.Collection.drop([Int16],while:Int16->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([Int16], ФункцияAPI<Int16, Bool>) throws -> [Int16])
    try выполнить(&память, "Swift.Collection.split([Int16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int16], Int, Bool, ФункцияAPI<Int16, Bool>) throws -> [[Int16]])
    try выполнить(&память, "Swift.Collection.split([Int16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int16], Int, Bool, ФункцияAPI<Int16, Bool>) throws -> [[Int16]])
    try выполнить(&память, "Swift.Collection.split([Int16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int16], Int, Bool, ФункцияAPI<Int16, Bool>) throws -> [[Int16]])
    try выполнить(&память, "Swift.Collection.split([Int16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int16], Int, Bool, ФункцияAPI<Int16, Bool>) throws -> [[Int16]])
    try выполнить(&память, "Swift.Collection.split([Int16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int16], Int, Bool, ФункцияAPI<Int16, Bool>) throws -> [[Int16]])
    try выполнить(&память, "Swift.Collection.split([Int16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int16], Int, Bool, ФункцияAPI<Int16, Bool>) throws -> [[Int16]])
    try выполнить(&память, "Swift.Sequence.min([Int16],by:(Int16,Int16)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Int16?)
    try выполнить(&память, "Swift.Sequence.max([Int16],by:(Int16,Int16)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Int16?)
    try выполнить(&память, "Swift.Sequence.max([Int16],by:(Int16,Int16)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Int16?)
    try выполнить(&память, "Swift.Sequence.starts([Int16],with:[Int16],by:(Int16,Int16)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int16], [Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([Int16],with:[Int16],by:(Int16,Int16)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int16], [Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int16],[Int16],by:(Int16,Int16)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int16], [Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int16],[Int16],by:(Int16,Int16)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int16], [Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int16],[Int16],by:(Int16,Int16)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int16], [Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int16],[Int16],by:(Int16,Int16)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int16], [Int16], @escaping (@Sendable (Int16, Int16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(Int32)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (Int32) throws -> ФункцияAPI<Int32, Bool>)
    try выполнить(&память, "FUMA.Function.order<Int32>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (Int32, Int32) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<Int32>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (Int32, Int32) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([Int32],where:Int32->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([Int32],where:Int32->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([Int32],where:Int32->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([Int32],where:Int32->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int32],where:Int32->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int32],where:Int32->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int32],where:Int32->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> Int32?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int32],where:Int32->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> Int32?)
    try выполнить(&память, "Swift.Collection.prefix([Int32],while:Int32->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> [Int32])
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Collection.drop([Int32],while:Int32->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([Int32], ФункцияAPI<Int32, Bool>) throws -> [Int32])
    try выполнить(&память, "Swift.Collection.split([Int32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int32], Int, Bool, ФункцияAPI<Int32, Bool>) throws -> [[Int32]])
    try выполнить(&память, "Swift.Collection.split([Int32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int32], Int, Bool, ФункцияAPI<Int32, Bool>) throws -> [[Int32]])
    try выполнить(&память, "Swift.Collection.split([Int32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int32], Int, Bool, ФункцияAPI<Int32, Bool>) throws -> [[Int32]])
    try выполнить(&память, "Swift.Collection.split([Int32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int32], Int, Bool, ФункцияAPI<Int32, Bool>) throws -> [[Int32]])
    try выполнить(&память, "Swift.Collection.split([Int32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int32], Int, Bool, ФункцияAPI<Int32, Bool>) throws -> [[Int32]])
    try выполнить(&память, "Swift.Collection.split([Int32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int32], Int, Bool, ФункцияAPI<Int32, Bool>) throws -> [[Int32]])
    try выполнить(&память, "Swift.Sequence.min([Int32],by:(Int32,Int32)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Int32?)
    try выполнить(&память, "Swift.Sequence.max([Int32],by:(Int32,Int32)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Int32?)
    try выполнить(&память, "Swift.Sequence.max([Int32],by:(Int32,Int32)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Int32?)
    try выполнить(&память, "Swift.Sequence.starts([Int32],with:[Int32],by:(Int32,Int32)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int32], [Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([Int32],with:[Int32],by:(Int32,Int32)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int32], [Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int32],[Int32],by:(Int32,Int32)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int32], [Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int32],[Int32],by:(Int32,Int32)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int32], [Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int32],[Int32],by:(Int32,Int32)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int32], [Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int32],[Int32],by:(Int32,Int32)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int32], [Int32], @escaping (@Sendable (Int32, Int32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(Int64)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (Int64) throws -> ФункцияAPI<Int64, Bool>)
    try выполнить(&память, "FUMA.Function.order<Int64>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (Int64, Int64) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<Int64>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (Int64, Int64) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([Int64],where:Int64->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([Int64],where:Int64->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([Int64],where:Int64->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([Int64],where:Int64->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int64],where:Int64->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int64],where:Int64->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int64],where:Int64->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> Int64?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Int64],where:Int64->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> Int64?)
    try выполнить(&память, "Swift.Collection.prefix([Int64],while:Int64->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> [Int64])
    try выполнить(&память, "Swift.Collection.drop([Int64],while:Int64->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([Int64], ФункцияAPI<Int64, Bool>) throws -> [Int64])
    try выполнить(&память, "Swift.Collection.split([Int64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int64], Int, Bool, ФункцияAPI<Int64, Bool>) throws -> [[Int64]])
    try выполнить(&память, "Swift.Collection.split([Int64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int64], Int, Bool, ФункцияAPI<Int64, Bool>) throws -> [[Int64]])
    try выполнить(&память, "Swift.Collection.split([Int64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int64], Int, Bool, ФункцияAPI<Int64, Bool>) throws -> [[Int64]])
    try выполнить(&память, "Swift.Collection.split([Int64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int64], Int, Bool, ФункцияAPI<Int64, Bool>) throws -> [[Int64]])
    try выполнить(&память, "Swift.Collection.split([Int64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int64], Int, Bool, ФункцияAPI<Int64, Bool>) throws -> [[Int64]])
    try выполнить(&память, "Swift.Collection.split([Int64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Int64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Int64], Int, Bool, ФункцияAPI<Int64, Bool>) throws -> [[Int64]])
    try выполнить(&память, "Swift.Sequence.min([Int64],by:(Int64,Int64)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Int64?)
    try выполнить(&память, "Swift.Sequence.max([Int64],by:(Int64,Int64)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Int64?)
    try выполнить(&память, "Swift.Sequence.max([Int64],by:(Int64,Int64)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Int64?)
    try выполнить(&память, "Swift.Sequence.starts([Int64],with:[Int64],by:(Int64,Int64)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int64], [Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([Int64],with:[Int64],by:(Int64,Int64)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Int64], [Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int64],[Int64],by:(Int64,Int64)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int64], [Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Int64],[Int64],by:(Int64,Int64)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Int64], [Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int64],[Int64],by:(Int64,Int64)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int64], [Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Int64],[Int64],by:(Int64,Int64)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Int64], [Int64], @escaping (@Sendable (Int64, Int64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(UInt)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (UInt) throws -> ФункцияAPI<UInt, Bool>)
    try выполнить(&память, "FUMA.Function.order<UInt>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (UInt, UInt) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<UInt>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (UInt, UInt) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([UInt],where:UInt->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> Int)
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Sequence.count([UInt],where:UInt->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt],where:UInt->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt],where:UInt->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt],where:UInt->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt],where:UInt->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt],where:UInt->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> UInt?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt],where:UInt->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> UInt?)
    try выполнить(&память, "Swift.Collection.prefix([UInt],while:UInt->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> [UInt])
    try выполнить(&память, "Swift.Collection.drop([UInt],while:UInt->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([UInt], ФункцияAPI<UInt, Bool>) throws -> [UInt])
    try выполнить(&память, "Swift.Collection.split([UInt],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt], Int, Bool, ФункцияAPI<UInt, Bool>) throws -> [[UInt]])
    try выполнить(&память, "Swift.Collection.split([UInt],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt], Int, Bool, ФункцияAPI<UInt, Bool>) throws -> [[UInt]])
    try выполнить(&память, "Swift.Collection.split([UInt],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt], Int, Bool, ФункцияAPI<UInt, Bool>) throws -> [[UInt]])
    try выполнить(&память, "Swift.Collection.split([UInt],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt], Int, Bool, ФункцияAPI<UInt, Bool>) throws -> [[UInt]])
    try выполнить(&память, "Swift.Collection.split([UInt],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt], Int, Bool, ФункцияAPI<UInt, Bool>) throws -> [[UInt]])
    try выполнить(&память, "Swift.Collection.split([UInt],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt], Int, Bool, ФункцияAPI<UInt, Bool>) throws -> [[UInt]])
    try выполнить(&память, "Swift.Sequence.min([UInt],by:(UInt,UInt)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> UInt?)
    try выполнить(&память, "Swift.Sequence.max([UInt],by:(UInt,UInt)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> UInt?)
    try выполнить(&память, "Swift.Sequence.max([UInt],by:(UInt,UInt)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> UInt?)
    try выполнить(&память, "Swift.Sequence.starts([UInt],with:[UInt],by:(UInt,UInt)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt], [UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([UInt],with:[UInt],by:(UInt,UInt)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt], [UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt],[UInt],by:(UInt,UInt)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt], [UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt],[UInt],by:(UInt,UInt)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt], [UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt],[UInt],by:(UInt,UInt)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt], [UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt],[UInt],by:(UInt,UInt)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt], [UInt], @escaping (@Sendable (UInt, UInt) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(UInt8)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (UInt8) throws -> ФункцияAPI<UInt8, Bool>)
    try выполнить(&память, "FUMA.Function.order<UInt8>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (UInt8, UInt8) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<UInt8>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (UInt8, UInt8) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([UInt8],where:UInt8->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([UInt8],where:UInt8->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt8],where:UInt8->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt8],where:UInt8->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt8],where:UInt8->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt8],where:UInt8->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt8],where:UInt8->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> UInt8?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt8],where:UInt8->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> UInt8?)
    try выполнить(&память, "Swift.Collection.prefix([UInt8],while:UInt8->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> [UInt8])
    try выполнить(&память, "Swift.Collection.drop([UInt8],while:UInt8->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([UInt8], ФункцияAPI<UInt8, Bool>) throws -> [UInt8])
    try выполнить(&память, "Swift.Collection.split([UInt8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt8], Int, Bool, ФункцияAPI<UInt8, Bool>) throws -> [[UInt8]])
    try выполнить(&память, "Swift.Collection.split([UInt8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt8], Int, Bool, ФункцияAPI<UInt8, Bool>) throws -> [[UInt8]])
    try выполнить(&память, "Swift.Collection.split([UInt8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt8], Int, Bool, ФункцияAPI<UInt8, Bool>) throws -> [[UInt8]])
    try выполнить(&память, "Swift.Collection.split([UInt8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt8], Int, Bool, ФункцияAPI<UInt8, Bool>) throws -> [[UInt8]])
    try выполнить(&память, "Swift.Collection.split([UInt8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt8], Int, Bool, ФункцияAPI<UInt8, Bool>) throws -> [[UInt8]])
    try выполнить(&память, "Swift.Collection.split([UInt8],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt8->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt8], Int, Bool, ФункцияAPI<UInt8, Bool>) throws -> [[UInt8]])
    try выполнить(&память, "Swift.Sequence.min([UInt8],by:(UInt8,UInt8)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> UInt8?)
    try выполнить(&память, "Swift.Sequence.max([UInt8],by:(UInt8,UInt8)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> UInt8?)
    try выполнить(&память, "Swift.Sequence.max([UInt8],by:(UInt8,UInt8)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> UInt8?)
    try выполнить(&память, "Swift.Sequence.starts([UInt8],with:[UInt8],by:(UInt8,UInt8)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt8], [UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([UInt8],with:[UInt8],by:(UInt8,UInt8)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt8], [UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> Bool)
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt8],[UInt8],by:(UInt8,UInt8)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt8], [UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt8],[UInt8],by:(UInt8,UInt8)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt8], [UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt8],[UInt8],by:(UInt8,UInt8)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt8], [UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt8],[UInt8],by:(UInt8,UInt8)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt8], [UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(UInt16)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (UInt16) throws -> ФункцияAPI<UInt16, Bool>)
    try выполнить(&память, "FUMA.Function.order<UInt16>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (UInt16, UInt16) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<UInt16>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (UInt16, UInt16) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([UInt16],where:UInt16->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([UInt16],where:UInt16->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt16],where:UInt16->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt16],where:UInt16->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt16],where:UInt16->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt16],where:UInt16->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt16],where:UInt16->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> UInt16?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt16],where:UInt16->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> UInt16?)
    try выполнить(&память, "Swift.Collection.prefix([UInt16],while:UInt16->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> [UInt16])
    try выполнить(&память, "Swift.Collection.drop([UInt16],while:UInt16->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([UInt16], ФункцияAPI<UInt16, Bool>) throws -> [UInt16])
    try выполнить(&память, "Swift.Collection.split([UInt16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt16], Int, Bool, ФункцияAPI<UInt16, Bool>) throws -> [[UInt16]])
    try выполнить(&память, "Swift.Collection.split([UInt16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt16], Int, Bool, ФункцияAPI<UInt16, Bool>) throws -> [[UInt16]])
    try выполнить(&память, "Swift.Collection.split([UInt16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt16], Int, Bool, ФункцияAPI<UInt16, Bool>) throws -> [[UInt16]])
    try выполнить(&память, "Swift.Collection.split([UInt16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt16], Int, Bool, ФункцияAPI<UInt16, Bool>) throws -> [[UInt16]])
    try выполнить(&память, "Swift.Collection.split([UInt16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt16], Int, Bool, ФункцияAPI<UInt16, Bool>) throws -> [[UInt16]])
    try выполнить(&память, "Swift.Collection.split([UInt16],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt16->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt16], Int, Bool, ФункцияAPI<UInt16, Bool>) throws -> [[UInt16]])
    try выполнить(&память, "Swift.Sequence.min([UInt16],by:(UInt16,UInt16)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> UInt16?)
    try выполнить(&память, "Swift.Sequence.max([UInt16],by:(UInt16,UInt16)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> UInt16?)
    try выполнить(&память, "Swift.Sequence.max([UInt16],by:(UInt16,UInt16)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> UInt16?)
    try выполнить(&память, "Swift.Sequence.starts([UInt16],with:[UInt16],by:(UInt16,UInt16)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt16], [UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([UInt16],with:[UInt16],by:(UInt16,UInt16)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt16], [UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt16],[UInt16],by:(UInt16,UInt16)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt16], [UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt16],[UInt16],by:(UInt16,UInt16)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt16], [UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt16],[UInt16],by:(UInt16,UInt16)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt16], [UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt16],[UInt16],by:(UInt16,UInt16)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt16], [UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(UInt32)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (UInt32) throws -> ФункцияAPI<UInt32, Bool>)
    try выполнить(&память, "FUMA.Function.order<UInt32>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (UInt32, UInt32) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<UInt32>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (UInt32, UInt32) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([UInt32],where:UInt32->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([UInt32],where:UInt32->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt32],where:UInt32->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt32],where:UInt32->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt32],where:UInt32->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt32],where:UInt32->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt32],where:UInt32->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> UInt32?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt32],where:UInt32->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> UInt32?)
    try выполнить(&память, "Swift.Collection.prefix([UInt32],while:UInt32->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> [UInt32])
    try выполнить(&память, "Swift.Collection.drop([UInt32],while:UInt32->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([UInt32], ФункцияAPI<UInt32, Bool>) throws -> [UInt32])
    try выполнить(&память, "Swift.Collection.split([UInt32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt32], Int, Bool, ФункцияAPI<UInt32, Bool>) throws -> [[UInt32]])
    try выполнить(&память, "Swift.Collection.split([UInt32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt32], Int, Bool, ФункцияAPI<UInt32, Bool>) throws -> [[UInt32]])
    try выполнить(&память, "Swift.Collection.split([UInt32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt32], Int, Bool, ФункцияAPI<UInt32, Bool>) throws -> [[UInt32]])
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Collection.split([UInt32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt32], Int, Bool, ФункцияAPI<UInt32, Bool>) throws -> [[UInt32]])
    try выполнить(&память, "Swift.Collection.split([UInt32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt32], Int, Bool, ФункцияAPI<UInt32, Bool>) throws -> [[UInt32]])
    try выполнить(&память, "Swift.Collection.split([UInt32],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt32->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt32], Int, Bool, ФункцияAPI<UInt32, Bool>) throws -> [[UInt32]])
    try выполнить(&память, "Swift.Sequence.min([UInt32],by:(UInt32,UInt32)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> UInt32?)
    try выполнить(&память, "Swift.Sequence.max([UInt32],by:(UInt32,UInt32)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> UInt32?)
    try выполнить(&память, "Swift.Sequence.max([UInt32],by:(UInt32,UInt32)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> UInt32?)
    try выполнить(&память, "Swift.Sequence.starts([UInt32],with:[UInt32],by:(UInt32,UInt32)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt32], [UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([UInt32],with:[UInt32],by:(UInt32,UInt32)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt32], [UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt32],[UInt32],by:(UInt32,UInt32)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt32], [UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt32],[UInt32],by:(UInt32,UInt32)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt32], [UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt32],[UInt32],by:(UInt32,UInt32)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt32], [UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt32],[UInt32],by:(UInt32,UInt32)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt32], [UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(UInt64)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (UInt64) throws -> ФункцияAPI<UInt64, Bool>)
    try выполнить(&память, "FUMA.Function.order<UInt64>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (UInt64, UInt64) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<UInt64>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (UInt64, UInt64) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([UInt64],where:UInt64->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([UInt64],where:UInt64->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt64],where:UInt64->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([UInt64],where:UInt64->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt64],where:UInt64->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([UInt64],where:UInt64->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt64],where:UInt64->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> UInt64?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([UInt64],where:UInt64->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> UInt64?)
    try выполнить(&память, "Swift.Collection.prefix([UInt64],while:UInt64->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> [UInt64])
    try выполнить(&память, "Swift.Collection.drop([UInt64],while:UInt64->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([UInt64], ФункцияAPI<UInt64, Bool>) throws -> [UInt64])
    try выполнить(&память, "Swift.Collection.split([UInt64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt64], Int, Bool, ФункцияAPI<UInt64, Bool>) throws -> [[UInt64]])
    try выполнить(&память, "Swift.Collection.split([UInt64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt64], Int, Bool, ФункцияAPI<UInt64, Bool>) throws -> [[UInt64]])
    try выполнить(&память, "Swift.Collection.split([UInt64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt64], Int, Bool, ФункцияAPI<UInt64, Bool>) throws -> [[UInt64]])
    try выполнить(&память, "Swift.Collection.split([UInt64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt64], Int, Bool, ФункцияAPI<UInt64, Bool>) throws -> [[UInt64]])
    try выполнить(&память, "Swift.Collection.split([UInt64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt64], Int, Bool, ФункцияAPI<UInt64, Bool>) throws -> [[UInt64]])
    try выполнить(&память, "Swift.Collection.split([UInt64],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:UInt64->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([UInt64], Int, Bool, ФункцияAPI<UInt64, Bool>) throws -> [[UInt64]])
    try выполнить(&память, "Swift.Sequence.min([UInt64],by:(UInt64,UInt64)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> UInt64?)
    try выполнить(&память, "Swift.Sequence.max([UInt64],by:(UInt64,UInt64)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> UInt64?)
    try выполнить(&память, "Swift.Sequence.max([UInt64],by:(UInt64,UInt64)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> UInt64?)
    try выполнить(&память, "Swift.Sequence.starts([UInt64],with:[UInt64],by:(UInt64,UInt64)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt64], [UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([UInt64],with:[UInt64],by:(UInt64,UInt64)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([UInt64], [UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt64],[UInt64],by:(UInt64,UInt64)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt64], [UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([UInt64],[UInt64],by:(UInt64,UInt64)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([UInt64], [UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt64],[UInt64],by:(UInt64,UInt64)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt64], [UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([UInt64],[UInt64],by:(UInt64,UInt64)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([UInt64], [UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.greaterThan(String)", { limit in ФункцияAPI { value in value > limit } } as @MainActor @Sendable (String) throws -> ФункцияAPI<String, Bool>)
    try выполнить(&память, "FUMA.Function.order<String>(Bool)", { ascending in { a, b in ascending ? a < b : a > b } } as @MainActor @Sendable (Bool) throws -> (@Sendable (String, String) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<String>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (String, String) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([String],where:String->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([String],where:String->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([String],where:String->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([String],where:String->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([String],where:String->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> Int?)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([String],where:String->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([String],where:String->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> String?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([String],where:String->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> String?)
    try выполнить(&память, "Swift.Collection.prefix([String],while:String->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> [String])
    try выполнить(&память, "Swift.Collection.drop([String],while:String->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> [String])
    try выполнить(&память, "Swift.Collection.split([String],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:String->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([String], Int, Bool, ФункцияAPI<String, Bool>) throws -> [[String]])
    try выполнить(&память, "Swift.Collection.split([String],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:String->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([String], Int, Bool, ФункцияAPI<String, Bool>) throws -> [[String]])
    try выполнить(&память, "Swift.Collection.split([String],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:String->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([String], Int, Bool, ФункцияAPI<String, Bool>) throws -> [[String]])
    try выполнить(&память, "Swift.Collection.split([String],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:String->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([String], Int, Bool, ФункцияAPI<String, Bool>) throws -> [[String]])
    try выполнить(&память, "Swift.Collection.split([String],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:String->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([String], Int, Bool, ФункцияAPI<String, Bool>) throws -> [[String]])
    try выполнить(&память, "Swift.Collection.split([String],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:String->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([String], Int, Bool, ФункцияAPI<String, Bool>) throws -> [[String]])
    try выполнить(&память, "Swift.Sequence.min([String],by:(String,String)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> String?)
    try выполнить(&память, "Swift.Sequence.max([String],by:(String,String)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> String?)
    try выполнить(&память, "Swift.Sequence.max([String],by:(String,String)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> String?)
    try выполнить(&память, "Swift.Sequence.starts([String],with:[String],by:(String,String)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([String], [String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([String],with:[String],by:(String,String)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([String], [String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([String],[String],by:(String,String)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([String], [String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([String],[String],by:(String,String)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([String], [String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([String],[String],by:(String,String)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([String], [String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([String],[String],by:(String,String)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([String], [String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.identity<Bool>()", { ФункцияAPI { $0 } } as @MainActor @Sendable () throws -> ФункцияAPI<Bool, Bool>)
    try выполнить(&память, "FUMA.Function.order<Bool>(Bool)", { ascending in { a, b in a != b && b == ascending } } as @MainActor @Sendable (Bool) throws -> (@Sendable (Bool, Bool) throws -> Bool))
    try выполнить(&память, "FUMA.Function.equal<Bool>()", { return { a, b in a == b } } as @MainActor @Sendable () throws -> (@Sendable (Bool, Bool) throws -> Bool))
    try выполнить(&память, "Swift.Sequence.count([Bool],where:Bool->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([Bool],where:Bool->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.firstIndex([Bool],where:Bool->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Collection.firstIndex([Bool],where:Bool->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Bool],where:Bool->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Bool],where:Bool->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Bool],where:Bool->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> Bool?)
    try выполнить(&память, "Swift.BidirectionalCollection.last([Bool],where:Bool->Bool)", { try $0.last(where: $1.вызов) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> Bool?)
    try выполнить(&память, "Swift.Collection.prefix([Bool],while:Bool->Bool)", { Array(try $0.prefix(while: $1.вызов)) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> [Bool])
    try выполнить(&память, "Swift.Collection.drop([Bool],while:Bool->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([Bool], ФункцияAPI<Bool, Bool>) throws -> [Bool])
    try выполнить(&память, "Swift.Collection.split([Bool],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Bool->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Bool], Int, Bool, ФункцияAPI<Bool, Bool>) throws -> [[Bool]])
    try выполнить(&память, "Swift.Collection.split([Bool],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Bool->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Bool], Int, Bool, ФункцияAPI<Bool, Bool>) throws -> [[Bool]])
    try выполнить(&память, "Swift.Collection.split([Bool],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Bool->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Bool], Int, Bool, ФункцияAPI<Bool, Bool>) throws -> [[Bool]])
    try выполнить(&память, "Swift.Collection.split([Bool],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Bool->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Bool], Int, Bool, ФункцияAPI<Bool, Bool>) throws -> [[Bool]])
    try выполнить(&память, "Swift.Collection.split([Bool],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Bool->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Bool], Int, Bool, ФункцияAPI<Bool, Bool>) throws -> [[Bool]])
    try выполнить(&память, "Swift.Collection.split([Bool],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:Bool->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([Bool], Int, Bool, ФункцияAPI<Bool, Bool>) throws -> [[Bool]])
    try выполнить(&память, "Swift.Sequence.min([Bool],by:(Bool,Bool)->Bool)", { try $0.min(by: $1) } as @MainActor @Sendable ([Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool?)
    try выполнить(&память, "Swift.Sequence.max([Bool],by:(Bool,Bool)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool?)
    try выполнить(&память, "Swift.Sequence.max([Bool],by:(Bool,Bool)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool?)
    try выполнить(&память, "Swift.Sequence.starts([Bool],with:[Bool],by:(Bool,Bool)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Bool], [Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.starts([Bool],with:[Bool],by:(Bool,Bool)->Bool)", { try $0.starts(with:$1, by: $2) } as @MainActor @Sendable ([Bool], [Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Bool],[Bool],by:(Bool,Bool)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Bool], [Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.elementsEqual([Bool],[Bool],by:(Bool,Bool)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([Bool], [Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Bool],[Bool],by:(Bool,Bool)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Bool], [Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "Swift.Sequence.lexicographicallyPrecedes([Bool],[Bool],by:(Bool,Bool)->Bool)", { try $0.lexicographicallyPrecedes($1, by: $2) } as @MainActor @Sendable ([Bool], [Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Bool)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "FUMA.Function.length()", { ФункцияAPI { value in value.count } } as @MainActor @Sendable () throws -> ФункцияAPI<String, Int>)
    try выполнить(&память, "FUMA.Function.then(String->Int,Int->Bool)", { try $0.затем($1) } as @MainActor @Sendable (ФункцияAPI<String, Int>, ФункцияAPI<Int, Bool>) throws -> ФункцияAPI<String, Bool>)
    try выполнить(&память, "FUMA.Function.not()", { ФункцияAPI { !$0 } } as @MainActor @Sendable () throws -> ФункцияAPI<Bool, Bool>)
    try выполнить(&память, "FUMA.Function.then(String->Bool,Bool->Bool)", { try $0.затем($1) } as @MainActor @Sendable (ФункцияAPI<String, Bool>, ФункцияAPI<Bool, Bool>) throws -> ФункцияAPI<String, Bool>)
    try выполнить(&память, "Swift.Collection.split([String],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:String->Bool)", { guard $1 >= 0 else { throw POSIXError(.EINVAL) }; return try $0.split(maxSplits: $1, omittingEmptySubsequences: $2, whereSeparator: $3.вызов).map { Array($0) } } as @MainActor @Sendable ([String], Int, Bool, ФункцияAPI<String, Bool>) throws -> [[String]])
    try выполнить(&память, "Swift.Sequence.count([String],where:String->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Bool>) throws -> Int)
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.addingReportingOverflow(Int,Int)", { $0.addingReportingOverflow($1) } as @Sendable (Int, Int) -> (partialValue: Int, overflow: Bool))
    } else {
        try обработать("Swift.Int.addingReportingOverflow(Int,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "FUMA.Tuple.partialValue((partialValue: Int, overflow: Bool))", { $0.0 } as @MainActor @Sendable ((partialValue: Int, overflow: Bool)) -> Int)
    } else {
        try обработать("FUMA.Tuple.partialValue((partialValue: Int, overflow: Bool))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Sequence.elementsEqual([String],[String],by:(String,String)->Bool)", { try $0.elementsEqual($1, by: $2) } as @MainActor @Sendable ([String], [String], @escaping (@Sendable (String, String) throws -> Bool)) throws -> Bool)
    try выполнить(&память, "FUMA.Function.scale(Int8)", { factor in ФункцияAPI { value in let r = value.multipliedReportingOverflow(by: factor); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable (Int8) throws -> ФункцияAPI<Int8, Int8>)
    try выполнить(&память, "FUMA.Function.then(Int8->Int8,Int8->Bool)", { try $0.затем($1) } as @MainActor @Sendable (ФункцияAPI<Int8, Int8>, ФункцияAPI<Int8, Bool>) throws -> ФункцияAPI<Int8, Bool>)
    try выполнить(&память, "Swift.Collection.firstIndex([Int8],where:Int8->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.BidirectionalCollection.lastIndex([Int8],where:Int8->Bool)", { try $0.lastIndex(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int?)
    try выполнить(&память, "Swift.Sequence.count([Int8],where:Int8->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Sequence.count([Int8],where:Int8->Bool)", { try $0.count(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int)
    try выполнить(&память, "Swift.Collection.drop([Int8],while:Int8->Bool)", { Array(try $0.drop(while: $1.вызов)) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> [Int8])
    try выполнить(&память, "Swift.Sequence.max([Int8],by:(Int8,Int8)->Bool)", { try $0.max(by: $1) } as @MainActor @Sendable ([Int8], @escaping (@Sendable (Int8, Int8) throws -> Bool)) throws -> Int8?)
    try выполнить(&память, "Swift.Collection.firstIndex([Int8],where:Int8->Bool)", { try $0.firstIndex(where: $1.вызов) } as @MainActor @Sendable ([Int8], ФункцияAPI<Int8, Bool>) throws -> Int?)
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
