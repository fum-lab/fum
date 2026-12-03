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
@MainActor func часть0(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int8)", { Int8(exactly: $0) } as @Sendable (Int8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int8)", { Int8(clamping: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int8)", { Int8(exactly: $0) } as @Sendable (Int8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int8)", { Int8(clamping: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int8)", { Int8(exactly: $0) } as @Sendable (Int8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int8)", { Int8(clamping: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int8)", { Int8(exactly: $0) } as @Sendable (Int8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int8)", { Int8(clamping: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int8)", { Int8(exactly: $0) } as @Sendable (Int8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int8)", { Int8(clamping: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int8)", { Int8(exactly: $0) } as @Sendable (Int8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int8)", { Int8(clamping: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int8)", { Int8(exactly: $0) } as @Sendable (Int8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int8)", { Int8(clamping: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt8)", { Int8(exactly: $0) } as @Sendable (UInt8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt8)", { Int8(clamping: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt8)", { Int8(exactly: $0) } as @Sendable (UInt8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt8)", { Int8(clamping: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt8)", { Int8(exactly: $0) } as @Sendable (UInt8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt8)", { Int8(clamping: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt8)", { Int8(exactly: $0) } as @Sendable (UInt8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt8)", { Int8(clamping: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt8)", { Int8(exactly: $0) } as @Sendable (UInt8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt8)", { Int8(clamping: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt8)", { Int8(exactly: $0) } as @Sendable (UInt8) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt8)", { Int8(clamping: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt8)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int16)", { Int8(exactly: $0) } as @Sendable (Int16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int16)", { Int8(clamping: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt16)", { Int8(exactly: $0) } as @Sendable (UInt16) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt16)", { Int8(clamping: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt16)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int32)", { Int8(exactly: $0) } as @Sendable (Int32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int32)", { Int8(clamping: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt32)", { Int8(exactly: $0) } as @Sendable (UInt32) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt32)", { Int8(clamping: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt32)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int)", { Int8(exactly: $0) } as @Sendable (Int) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int)", { Int8(clamping: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt)", { Int8(exactly: $0) } as @Sendable (UInt) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt)", { Int8(clamping: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int64)", { Int8(exactly: $0) } as @Sendable (Int64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int64)", { Int8(clamping: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt64)", { Int8(exactly: $0) } as @Sendable (UInt64) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt64)", { Int8(clamping: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt64)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int8)", { UInt8(exactly: $0) } as @Sendable (Int8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int8)", { UInt8(clamping: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int8)", { UInt8(exactly: $0) } as @Sendable (Int8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int8)", { UInt8(clamping: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int8)", { UInt8(exactly: $0) } as @Sendable (Int8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int8)", { UInt8(clamping: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int8)", { UInt8(exactly: $0) } as @Sendable (Int8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int8)", { UInt8(clamping: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int8)", { UInt8(exactly: $0) } as @Sendable (Int8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int8)", { UInt8(clamping: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt8)", { UInt8(exactly: $0) } as @Sendable (UInt8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt8)", { UInt8(clamping: $0) } as @Sendable (UInt8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt8)", { UInt8(exactly: $0) } as @Sendable (UInt8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt8)", { UInt8(clamping: $0) } as @Sendable (UInt8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt8)", { UInt8(exactly: $0) } as @Sendable (UInt8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt8)", { UInt8(clamping: $0) } as @Sendable (UInt8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt8)", { UInt8(exactly: $0) } as @Sendable (UInt8) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt8)", { UInt8(clamping: $0) } as @Sendable (UInt8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt8)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int16)", { UInt8(exactly: $0) } as @Sendable (Int16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int16)", { UInt8(clamping: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt16)", { UInt8(exactly: $0) } as @Sendable (UInt16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt16)", { UInt8(clamping: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt16)", { UInt8(exactly: $0) } as @Sendable (UInt16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt16)", { UInt8(clamping: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt16)", { UInt8(exactly: $0) } as @Sendable (UInt16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt16)", { UInt8(clamping: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt16)", { UInt8(exactly: $0) } as @Sendable (UInt16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt16)", { UInt8(clamping: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt16)", { UInt8(exactly: $0) } as @Sendable (UInt16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt16)", { UInt8(clamping: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt16)", { UInt8(exactly: $0) } as @Sendable (UInt16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt16)", { UInt8(clamping: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt16)", { UInt8(exactly: $0) } as @Sendable (UInt16) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt16)", { UInt8(clamping: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt16)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int32)", { UInt8(exactly: $0) } as @Sendable (Int32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int32)", { UInt8(clamping: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt32)", { UInt8(exactly: $0) } as @Sendable (UInt32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt32)", { UInt8(clamping: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt32)", { UInt8(exactly: $0) } as @Sendable (UInt32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt32)", { UInt8(clamping: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt32)", { UInt8(exactly: $0) } as @Sendable (UInt32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt32)", { UInt8(clamping: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt32)", { UInt8(exactly: $0) } as @Sendable (UInt32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt32)", { UInt8(clamping: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt32)", { UInt8(exactly: $0) } as @Sendable (UInt32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt32)", { UInt8(clamping: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt32)", { UInt8(exactly: $0) } as @Sendable (UInt32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt32)", { UInt8(clamping: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt32)", { UInt8(exactly: $0) } as @Sendable (UInt32) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt32)", { UInt8(clamping: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt32)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int)", { UInt8(exactly: $0) } as @Sendable (Int) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int)", { UInt8(clamping: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt)", { UInt8(exactly: $0) } as @Sendable (UInt) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt)", { UInt8(clamping: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt)", { UInt8(exactly: $0) } as @Sendable (UInt) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt)", { UInt8(clamping: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt)", { UInt8(exactly: $0) } as @Sendable (UInt) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt)", { UInt8(clamping: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt)", { UInt8(exactly: $0) } as @Sendable (UInt) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt)", { UInt8(clamping: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt)", { UInt8(exactly: $0) } as @Sendable (UInt) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt)", { UInt8(clamping: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt)", { UInt8(exactly: $0) } as @Sendable (UInt) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt)", { UInt8(clamping: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt)", { UInt8(exactly: $0) } as @Sendable (UInt) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt)", { UInt8(clamping: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt)", { UInt8(exactly: $0) } as @Sendable (UInt) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt)", { UInt8(clamping: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть720(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int64)", { UInt8(exactly: $0) } as @Sendable (Int64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int64)", { UInt8(clamping: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt64)", { UInt8(exactly: $0) } as @Sendable (UInt64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt64)", { UInt8(clamping: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt64)", { UInt8(exactly: $0) } as @Sendable (UInt64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt64)", { UInt8(clamping: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt64)", { UInt8(exactly: $0) } as @Sendable (UInt64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt64)", { UInt8(clamping: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt64)", { UInt8(exactly: $0) } as @Sendable (UInt64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt64)", { UInt8(clamping: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt64)", { UInt8(exactly: $0) } as @Sendable (UInt64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt64)", { UInt8(clamping: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt64)", { UInt8(exactly: $0) } as @Sendable (UInt64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt64)", { UInt8(clamping: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt64)", { UInt8(exactly: $0) } as @Sendable (UInt64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt64)", { UInt8(clamping: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt64)", { UInt8(exactly: $0) } as @Sendable (UInt64) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt64)", { UInt8(clamping: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt64)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть768(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть816(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int8)", { Int16(exactly: $0) } as @Sendable (Int8) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int8)", { Int16(clamping: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int8)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int8)", { Int16(exactly: $0) } as @Sendable (Int8) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int8)", { Int16(clamping: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int8)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int8)", { Int16(exactly: $0) } as @Sendable (Int8) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int8)", { Int16(clamping: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int8)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int8)", { Int16(exactly: $0) } as @Sendable (Int8) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int8)", { Int16(clamping: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int8)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int8)", { Int16(exactly: $0) } as @Sendable (Int8) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int8)", { Int16(clamping: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int8)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt8)", { Int16(exactly: $0) } as @Sendable (UInt8) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt8)", { Int16(clamping: $0) } as @Sendable (UInt8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt8)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt8)", { Int16(exactly: $0) } as @Sendable (UInt8) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt8)", { Int16(clamping: $0) } as @Sendable (UInt8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt8)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt8)", { Int16(exactly: $0) } as @Sendable (UInt8) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt8)", { Int16(clamping: $0) } as @Sendable (UInt8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt8)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int16)", { Int16(exactly: $0) } as @Sendable (Int16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int16)", { Int16(clamping: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int16)", { Int16(exactly: $0) } as @Sendable (Int16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int16)", { Int16(clamping: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int16)", { Int16(exactly: $0) } as @Sendable (Int16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int16)", { Int16(clamping: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int16)", { Int16(exactly: $0) } as @Sendable (Int16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int16)", { Int16(clamping: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int16)", { Int16(exactly: $0) } as @Sendable (Int16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int16)", { Int16(clamping: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть864(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int16)", { Int16(exactly: $0) } as @Sendable (Int16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int16)", { Int16(clamping: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int16)", { Int16(exactly: $0) } as @Sendable (Int16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int16)", { Int16(clamping: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt16)", { Int16(exactly: $0) } as @Sendable (UInt16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt16)", { Int16(clamping: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt16)", { Int16(exactly: $0) } as @Sendable (UInt16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt16)", { Int16(clamping: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt16)", { Int16(exactly: $0) } as @Sendable (UInt16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt16)", { Int16(clamping: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt16)", { Int16(exactly: $0) } as @Sendable (UInt16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt16)", { Int16(clamping: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt16)", { Int16(exactly: $0) } as @Sendable (UInt16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt16)", { Int16(clamping: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt16)", { Int16(exactly: $0) } as @Sendable (UInt16) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt16)", { Int16(clamping: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt16)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть912(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int32)", { Int16(exactly: $0) } as @Sendable (Int32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int32)", { Int16(clamping: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть960(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt32)", { Int16(exactly: $0) } as @Sendable (UInt32) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt32)", { Int16(clamping: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt32)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1008(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int)", { Int16(exactly: $0) } as @Sendable (Int) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int)", { Int16(clamping: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt)", { Int16(exactly: $0) } as @Sendable (UInt) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt)", { Int16(clamping: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1056(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1104(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int64)", { Int16(exactly: $0) } as @Sendable (Int64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int64)", { Int16(clamping: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt64)", { Int16(exactly: $0) } as @Sendable (UInt64) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt64)", { Int16(clamping: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt64)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1152(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1200(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int8)", { UInt16(exactly: $0) } as @Sendable (Int8) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int8)", { UInt16(clamping: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int8)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int8)", { UInt16(exactly: $0) } as @Sendable (Int8) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int8)", { UInt16(clamping: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int8)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int8)", { UInt16(exactly: $0) } as @Sendable (Int8) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int8)", { UInt16(clamping: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int8)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int8)", { UInt16(exactly: $0) } as @Sendable (Int8) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int8)", { UInt16(clamping: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int8)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int8)", { UInt16(exactly: $0) } as @Sendable (Int8) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int8)", { UInt16(clamping: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int8)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt8)", { UInt16(exactly: $0) } as @Sendable (UInt8) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt8)", { UInt16(clamping: $0) } as @Sendable (UInt8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt8)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt8)", { UInt16(exactly: $0) } as @Sendable (UInt8) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt8)", { UInt16(clamping: $0) } as @Sendable (UInt8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt8)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1248(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt8)", { UInt16(exactly: $0) } as @Sendable (UInt8) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt8)", { UInt16(clamping: $0) } as @Sendable (UInt8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt8)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int16)", { UInt16(exactly: $0) } as @Sendable (Int16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int16)", { UInt16(clamping: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int16)", { UInt16(exactly: $0) } as @Sendable (Int16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int16)", { UInt16(clamping: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int16)", { UInt16(exactly: $0) } as @Sendable (Int16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int16)", { UInt16(clamping: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int16)", { UInt16(exactly: $0) } as @Sendable (Int16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int16)", { UInt16(clamping: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int16)", { UInt16(exactly: $0) } as @Sendable (Int16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int16)", { UInt16(clamping: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt16)", { UInt16(exactly: $0) } as @Sendable (UInt16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt16)", { UInt16(clamping: $0) } as @Sendable (UInt16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt16)", { UInt16(exactly: $0) } as @Sendable (UInt16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt16)", { UInt16(clamping: $0) } as @Sendable (UInt16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt16)", { UInt16(exactly: $0) } as @Sendable (UInt16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt16)", { UInt16(clamping: $0) } as @Sendable (UInt16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt16)", { UInt16(exactly: $0) } as @Sendable (UInt16) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt16)", { UInt16(clamping: $0) } as @Sendable (UInt16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt16)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1296(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int32)", { UInt16(exactly: $0) } as @Sendable (Int32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int32)", { UInt16(clamping: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt32)", { UInt16(exactly: $0) } as @Sendable (UInt32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt32)", { UInt16(clamping: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt32)", { UInt16(exactly: $0) } as @Sendable (UInt32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt32)", { UInt16(clamping: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt32)", { UInt16(exactly: $0) } as @Sendable (UInt32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt32)", { UInt16(clamping: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt32)", { UInt16(exactly: $0) } as @Sendable (UInt32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt32)", { UInt16(clamping: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt32)", { UInt16(exactly: $0) } as @Sendable (UInt32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt32)", { UInt16(clamping: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt32)", { UInt16(exactly: $0) } as @Sendable (UInt32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt32)", { UInt16(clamping: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt32)", { UInt16(exactly: $0) } as @Sendable (UInt32) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt32)", { UInt16(clamping: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt32)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1344(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int)", { UInt16(exactly: $0) } as @Sendable (Int) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int)", { UInt16(clamping: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt)", { UInt16(exactly: $0) } as @Sendable (UInt) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt)", { UInt16(clamping: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt)", { UInt16(exactly: $0) } as @Sendable (UInt) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt)", { UInt16(clamping: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt)", { UInt16(exactly: $0) } as @Sendable (UInt) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt)", { UInt16(clamping: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt)", { UInt16(exactly: $0) } as @Sendable (UInt) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt)", { UInt16(clamping: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt)", { UInt16(exactly: $0) } as @Sendable (UInt) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt)", { UInt16(clamping: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1392(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt)", { UInt16(exactly: $0) } as @Sendable (UInt) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt)", { UInt16(clamping: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt)", { UInt16(exactly: $0) } as @Sendable (UInt) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt)", { UInt16(clamping: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt)", { UInt16(exactly: $0) } as @Sendable (UInt) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt)", { UInt16(clamping: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1440(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int64)", { UInt16(exactly: $0) } as @Sendable (Int64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int64)", { UInt16(clamping: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt64)", { UInt16(exactly: $0) } as @Sendable (UInt64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt64)", { UInt16(clamping: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt64)", { UInt16(exactly: $0) } as @Sendable (UInt64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt64)", { UInt16(clamping: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt64)", { UInt16(exactly: $0) } as @Sendable (UInt64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt64)", { UInt16(clamping: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt64)", { UInt16(exactly: $0) } as @Sendable (UInt64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt64)", { UInt16(clamping: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt64)", { UInt16(exactly: $0) } as @Sendable (UInt64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt64)", { UInt16(clamping: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt64)", { UInt16(exactly: $0) } as @Sendable (UInt64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt64)", { UInt16(clamping: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt64)", { UInt16(exactly: $0) } as @Sendable (UInt64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt64)", { UInt16(clamping: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt64)", { UInt16(exactly: $0) } as @Sendable (UInt64) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt64)", { UInt16(clamping: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt64)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1488(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int8)", { Int32(exactly: $0) } as @Sendable (Int8) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int8)", { Int32(clamping: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int8)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1536(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int8)", { Int32(exactly: $0) } as @Sendable (Int8) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int8)", { Int32(clamping: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int8)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int8)", { Int32(exactly: $0) } as @Sendable (Int8) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int8)", { Int32(clamping: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int8)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int8)", { Int32(exactly: $0) } as @Sendable (Int8) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int8)", { Int32(clamping: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int8)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int8)", { Int32(exactly: $0) } as @Sendable (Int8) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int8)", { Int32(clamping: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int8)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt8)", { Int32(exactly: $0) } as @Sendable (UInt8) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt8)", { Int32(clamping: $0) } as @Sendable (UInt8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt8)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt8)", { Int32(exactly: $0) } as @Sendable (UInt8) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt8)", { Int32(clamping: $0) } as @Sendable (UInt8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt8)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt8)", { Int32(exactly: $0) } as @Sendable (UInt8) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt8)", { Int32(clamping: $0) } as @Sendable (UInt8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt8)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int16)", { Int32(exactly: $0) } as @Sendable (Int16) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int16)", { Int32(clamping: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int16)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int16)", { Int32(exactly: $0) } as @Sendable (Int16) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int16)", { Int32(clamping: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int16)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int16)", { Int32(exactly: $0) } as @Sendable (Int16) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int16)", { Int32(clamping: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int16)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int16)", { Int32(exactly: $0) } as @Sendable (Int16) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int16)", { Int32(clamping: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int16)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int16)", { Int32(exactly: $0) } as @Sendable (Int16) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int16)", { Int32(clamping: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int16)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt16)", { Int32(exactly: $0) } as @Sendable (UInt16) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt16)", { Int32(clamping: $0) } as @Sendable (UInt16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt16)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt16)", { Int32(exactly: $0) } as @Sendable (UInt16) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt16)", { Int32(clamping: $0) } as @Sendable (UInt16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt16)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt16)", { Int32(exactly: $0) } as @Sendable (UInt16) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt16)", { Int32(clamping: $0) } as @Sendable (UInt16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt16)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int32)", { Int32(exactly: $0) } as @Sendable (Int32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int32)", { Int32(clamping: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1584(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int32)", { Int32(exactly: $0) } as @Sendable (Int32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int32)", { Int32(clamping: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int32)", { Int32(exactly: $0) } as @Sendable (Int32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int32)", { Int32(clamping: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int32)", { Int32(exactly: $0) } as @Sendable (Int32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int32)", { Int32(clamping: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int32)", { Int32(exactly: $0) } as @Sendable (Int32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int32)", { Int32(clamping: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int32)", { Int32(exactly: $0) } as @Sendable (Int32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int32)", { Int32(clamping: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int32)", { Int32(exactly: $0) } as @Sendable (Int32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int32)", { Int32(clamping: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt32)", { Int32(exactly: $0) } as @Sendable (UInt32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt32)", { Int32(clamping: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt32)", { Int32(exactly: $0) } as @Sendable (UInt32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt32)", { Int32(clamping: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt32)", { Int32(exactly: $0) } as @Sendable (UInt32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt32)", { Int32(clamping: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt32)", { Int32(exactly: $0) } as @Sendable (UInt32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt32)", { Int32(clamping: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt32)", { Int32(exactly: $0) } as @Sendable (UInt32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt32)", { Int32(clamping: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt32)", { Int32(exactly: $0) } as @Sendable (UInt32) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt32)", { Int32(clamping: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt32)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1632(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int)", { Int32(exactly: $0) } as @Sendable (Int) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int)", { Int32(clamping: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1680(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt)", { Int32(exactly: $0) } as @Sendable (UInt) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt)", { Int32(clamping: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1728(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int64)", { Int32(exactly: $0) } as @Sendable (Int64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int64)", { Int32(clamping: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1776(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt64)", { Int32(exactly: $0) } as @Sendable (UInt64) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt64)", { Int32(clamping: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt64)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1824(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1872(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int8)", { UInt32(exactly: $0) } as @Sendable (Int8) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int8)", { UInt32(clamping: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int8)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int8)", { UInt32(exactly: $0) } as @Sendable (Int8) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int8)", { UInt32(clamping: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int8)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int8)", { UInt32(exactly: $0) } as @Sendable (Int8) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int8)", { UInt32(clamping: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int8)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int8)", { UInt32(exactly: $0) } as @Sendable (Int8) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int8)", { UInt32(clamping: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int8)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int8)", { UInt32(exactly: $0) } as @Sendable (Int8) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int8)", { UInt32(clamping: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int8)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt8)", { UInt32(exactly: $0) } as @Sendable (UInt8) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt8)", { UInt32(clamping: $0) } as @Sendable (UInt8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt8)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt8)", { UInt32(exactly: $0) } as @Sendable (UInt8) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt8)", { UInt32(clamping: $0) } as @Sendable (UInt8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt8)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt8)", { UInt32(exactly: $0) } as @Sendable (UInt8) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt8)", { UInt32(clamping: $0) } as @Sendable (UInt8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt8)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int16)", { UInt32(exactly: $0) } as @Sendable (Int16) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int16)", { UInt32(clamping: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int16)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int16)", { UInt32(exactly: $0) } as @Sendable (Int16) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int16)", { UInt32(clamping: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int16)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int16)", { UInt32(exactly: $0) } as @Sendable (Int16) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int16)", { UInt32(clamping: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int16)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int16)", { UInt32(exactly: $0) } as @Sendable (Int16) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int16)", { UInt32(clamping: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int16)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int16)", { UInt32(exactly: $0) } as @Sendable (Int16) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int16)", { UInt32(clamping: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int16)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1920(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt16)", { UInt32(exactly: $0) } as @Sendable (UInt16) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt16)", { UInt32(clamping: $0) } as @Sendable (UInt16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt16)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt16)", { UInt32(exactly: $0) } as @Sendable (UInt16) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt16)", { UInt32(clamping: $0) } as @Sendable (UInt16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt16)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt16)", { UInt32(exactly: $0) } as @Sendable (UInt16) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt16)", { UInt32(clamping: $0) } as @Sendable (UInt16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt16)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int32)", { UInt32(exactly: $0) } as @Sendable (Int32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int32)", { UInt32(clamping: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int32)", { UInt32(exactly: $0) } as @Sendable (Int32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int32)", { UInt32(clamping: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int32)", { UInt32(exactly: $0) } as @Sendable (Int32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int32)", { UInt32(clamping: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int32)", { UInt32(exactly: $0) } as @Sendable (Int32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int32)", { UInt32(clamping: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int32)", { UInt32(exactly: $0) } as @Sendable (Int32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int32)", { UInt32(clamping: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt32)", { UInt32(exactly: $0) } as @Sendable (UInt32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt32)", { UInt32(clamping: $0) } as @Sendable (UInt32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt32)", { UInt32(exactly: $0) } as @Sendable (UInt32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt32)", { UInt32(clamping: $0) } as @Sendable (UInt32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt32)", { UInt32(exactly: $0) } as @Sendable (UInt32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt32)", { UInt32(clamping: $0) } as @Sendable (UInt32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt32)", { UInt32(exactly: $0) } as @Sendable (UInt32) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt32)", { UInt32(clamping: $0) } as @Sendable (UInt32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt32)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1968(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int)", { UInt32(exactly: $0) } as @Sendable (Int) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int)", { UInt32(clamping: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt)", { UInt32(exactly: $0) } as @Sendable (UInt) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt)", { UInt32(clamping: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt)", { UInt32(exactly: $0) } as @Sendable (UInt) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt)", { UInt32(clamping: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt)", { UInt32(exactly: $0) } as @Sendable (UInt) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt)", { UInt32(clamping: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt)", { UInt32(exactly: $0) } as @Sendable (UInt) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt)", { UInt32(clamping: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt)", { UInt32(exactly: $0) } as @Sendable (UInt) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt)", { UInt32(clamping: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt)", { UInt32(exactly: $0) } as @Sendable (UInt) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt)", { UInt32(clamping: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2016(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt)", { UInt32(exactly: $0) } as @Sendable (UInt) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt)", { UInt32(clamping: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt)", { UInt32(exactly: $0) } as @Sendable (UInt) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt)", { UInt32(clamping: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int64)", { UInt32(exactly: $0) } as @Sendable (Int64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int64)", { UInt32(clamping: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2064(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt64)", { UInt32(exactly: $0) } as @Sendable (UInt64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt64)", { UInt32(clamping: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt64)", { UInt32(exactly: $0) } as @Sendable (UInt64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt64)", { UInt32(clamping: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt64)", { UInt32(exactly: $0) } as @Sendable (UInt64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt64)", { UInt32(clamping: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt64)", { UInt32(exactly: $0) } as @Sendable (UInt64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt64)", { UInt32(clamping: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt64)", { UInt32(exactly: $0) } as @Sendable (UInt64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt64)", { UInt32(clamping: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt64)", { UInt32(exactly: $0) } as @Sendable (UInt64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt64)", { UInt32(clamping: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt64)", { UInt32(exactly: $0) } as @Sendable (UInt64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt64)", { UInt32(clamping: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt64)", { UInt32(exactly: $0) } as @Sendable (UInt64) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt64)", { UInt32(clamping: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt64)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2112(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int8)", { Int(exactly: $0) } as @Sendable (Int8) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int8)", { Int(clamping: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int8)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int8)", { Int(exactly: $0) } as @Sendable (Int8) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int8)", { Int(clamping: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int8)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2160(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int8)", { Int(exactly: $0) } as @Sendable (Int8) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int8)", { Int(clamping: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int8)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int8)", { Int(exactly: $0) } as @Sendable (Int8) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int8)", { Int(clamping: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int8)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int8)", { Int(exactly: $0) } as @Sendable (Int8) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int8)", { Int(clamping: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int8)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt8)", { Int(exactly: $0) } as @Sendable (UInt8) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt8)", { Int(clamping: $0) } as @Sendable (UInt8) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt8)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt8)", { Int(exactly: $0) } as @Sendable (UInt8) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt8)", { Int(clamping: $0) } as @Sendable (UInt8) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt8)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt8)", { Int(exactly: $0) } as @Sendable (UInt8) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt8)", { Int(clamping: $0) } as @Sendable (UInt8) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt8)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int16)", { Int(exactly: $0) } as @Sendable (Int16) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int16)", { Int(clamping: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int16)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int16)", { Int(exactly: $0) } as @Sendable (Int16) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int16)", { Int(clamping: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int16)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int16)", { Int(exactly: $0) } as @Sendable (Int16) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int16)", { Int(clamping: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int16)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int16)", { Int(exactly: $0) } as @Sendable (Int16) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int16)", { Int(clamping: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int16)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int16)", { Int(exactly: $0) } as @Sendable (Int16) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int16)", { Int(clamping: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int16)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt16)", { Int(exactly: $0) } as @Sendable (UInt16) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt16)", { Int(clamping: $0) } as @Sendable (UInt16) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt16)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt16)", { Int(exactly: $0) } as @Sendable (UInt16) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt16)", { Int(clamping: $0) } as @Sendable (UInt16) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt16)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt16)", { Int(exactly: $0) } as @Sendable (UInt16) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt16)", { Int(clamping: $0) } as @Sendable (UInt16) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt16)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int32)", { Int(exactly: $0) } as @Sendable (Int32) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int32)", { Int(clamping: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int32)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int32)", { Int(exactly: $0) } as @Sendable (Int32) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int32)", { Int(clamping: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int32)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2208(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int32)", { Int(exactly: $0) } as @Sendable (Int32) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int32)", { Int(clamping: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int32)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int32)", { Int(exactly: $0) } as @Sendable (Int32) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int32)", { Int(clamping: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int32)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int32)", { Int(exactly: $0) } as @Sendable (Int32) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int32)", { Int(clamping: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int32)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt32)", { Int(exactly: $0) } as @Sendable (UInt32) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt32)", { Int(clamping: $0) } as @Sendable (UInt32) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt32)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt32)", { Int(exactly: $0) } as @Sendable (UInt32) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt32)", { Int(clamping: $0) } as @Sendable (UInt32) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt32)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt32)", { Int(exactly: $0) } as @Sendable (UInt32) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt32)", { Int(clamping: $0) } as @Sendable (UInt32) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt32)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int)", { Int(exactly: $0) } as @Sendable (Int) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int)", { Int(clamping: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt)", { Int(exactly: $0) } as @Sendable (UInt) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt)", { Int(clamping: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2256(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt)", { Int(exactly: $0) } as @Sendable (UInt) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt)", { Int(clamping: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt)", { Int(exactly: $0) } as @Sendable (UInt) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt)", { Int(clamping: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt)", { Int(exactly: $0) } as @Sendable (UInt) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt)", { Int(clamping: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt)", { Int(exactly: $0) } as @Sendable (UInt) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt)", { Int(clamping: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt)", { Int(exactly: $0) } as @Sendable (UInt) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt)", { Int(clamping: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt)", { Int(exactly: $0) } as @Sendable (UInt) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt)", { Int(clamping: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int64)", { Int(exactly: $0) } as @Sendable (Int64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int64)", { Int(clamping: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int64)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt64)", { Int(exactly: $0) } as @Sendable (UInt64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt64)", { Int(clamping: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt64)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2304(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt64)", { Int(exactly: $0) } as @Sendable (UInt64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt64)", { Int(clamping: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt64)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt64)", { Int(exactly: $0) } as @Sendable (UInt64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt64)", { Int(clamping: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt64)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt64)", { Int(exactly: $0) } as @Sendable (UInt64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt64)", { Int(clamping: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt64)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt64)", { Int(exactly: $0) } as @Sendable (UInt64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt64)", { Int(clamping: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt64)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt64)", { Int(exactly: $0) } as @Sendable (UInt64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt64)", { Int(clamping: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt64)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt64)", { Int(exactly: $0) } as @Sendable (UInt64) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt64)", { Int(clamping: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt64)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2352(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2400(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int8)", { UInt(exactly: $0) } as @Sendable (Int8) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int8)", { UInt(clamping: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int8)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int8)", { UInt(exactly: $0) } as @Sendable (Int8) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int8)", { UInt(clamping: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int8)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int8)", { UInt(exactly: $0) } as @Sendable (Int8) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int8)", { UInt(clamping: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int8)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int8)", { UInt(exactly: $0) } as @Sendable (Int8) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int8)", { UInt(clamping: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int8)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int8)", { UInt(exactly: $0) } as @Sendable (Int8) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int8)", { UInt(clamping: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int8)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt8)", { UInt(exactly: $0) } as @Sendable (UInt8) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt8)", { UInt(clamping: $0) } as @Sendable (UInt8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt8)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt8)", { UInt(exactly: $0) } as @Sendable (UInt8) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt8)", { UInt(clamping: $0) } as @Sendable (UInt8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt8)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt8)", { UInt(exactly: $0) } as @Sendable (UInt8) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt8)", { UInt(clamping: $0) } as @Sendable (UInt8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt8)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int16)", { UInt(exactly: $0) } as @Sendable (Int16) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int16)", { UInt(clamping: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int16)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int16)", { UInt(exactly: $0) } as @Sendable (Int16) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int16)", { UInt(clamping: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int16)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int16)", { UInt(exactly: $0) } as @Sendable (Int16) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int16)", { UInt(clamping: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int16)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int16)", { UInt(exactly: $0) } as @Sendable (Int16) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int16)", { UInt(clamping: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int16)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int16)", { UInt(exactly: $0) } as @Sendable (Int16) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int16)", { UInt(clamping: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int16)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2448(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt16)", { UInt(exactly: $0) } as @Sendable (UInt16) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt16)", { UInt(clamping: $0) } as @Sendable (UInt16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt16)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt16)", { UInt(exactly: $0) } as @Sendable (UInt16) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt16)", { UInt(clamping: $0) } as @Sendable (UInt16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt16)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt16)", { UInt(exactly: $0) } as @Sendable (UInt16) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt16)", { UInt(clamping: $0) } as @Sendable (UInt16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt16)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int32)", { UInt(exactly: $0) } as @Sendable (Int32) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int32)", { UInt(clamping: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int32)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int32)", { UInt(exactly: $0) } as @Sendable (Int32) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int32)", { UInt(clamping: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int32)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int32)", { UInt(exactly: $0) } as @Sendable (Int32) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int32)", { UInt(clamping: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int32)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int32)", { UInt(exactly: $0) } as @Sendable (Int32) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int32)", { UInt(clamping: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int32)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int32)", { UInt(exactly: $0) } as @Sendable (Int32) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int32)", { UInt(clamping: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int32)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt32)", { UInt(exactly: $0) } as @Sendable (UInt32) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt32)", { UInt(clamping: $0) } as @Sendable (UInt32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt32)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt32)", { UInt(exactly: $0) } as @Sendable (UInt32) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt32)", { UInt(clamping: $0) } as @Sendable (UInt32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt32)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt32)", { UInt(exactly: $0) } as @Sendable (UInt32) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt32)", { UInt(clamping: $0) } as @Sendable (UInt32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt32)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int)", { UInt(exactly: $0) } as @Sendable (Int) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int)", { UInt(clamping: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int)", { UInt(exactly: $0) } as @Sendable (Int) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int)", { UInt(clamping: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int)", { UInt(exactly: $0) } as @Sendable (Int) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int)", { UInt(clamping: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int)", { UInt(exactly: $0) } as @Sendable (Int) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int)", { UInt(clamping: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int)", { UInt(exactly: $0) } as @Sendable (Int) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int)", { UInt(clamping: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2496(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int)", { UInt(exactly: $0) } as @Sendable (Int) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int)", { UInt(clamping: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int)", { UInt(exactly: $0) } as @Sendable (Int) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int)", { UInt(clamping: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt)", { UInt(exactly: $0) } as @Sendable (UInt) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt)", { UInt(clamping: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt)", { UInt(exactly: $0) } as @Sendable (UInt) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt)", { UInt(clamping: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt)", { UInt(exactly: $0) } as @Sendable (UInt) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt)", { UInt(clamping: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt)", { UInt(exactly: $0) } as @Sendable (UInt) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt)", { UInt(clamping: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt)", { UInt(exactly: $0) } as @Sendable (UInt) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt)", { UInt(clamping: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int64)", { UInt(exactly: $0) } as @Sendable (Int64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int64)", { UInt(clamping: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int64)", { UInt(exactly: $0) } as @Sendable (Int64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int64)", { UInt(clamping: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int64)", { UInt(exactly: $0) } as @Sendable (Int64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int64)", { UInt(clamping: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int64)", { UInt(exactly: $0) } as @Sendable (Int64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int64)", { UInt(clamping: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int64)", { UInt(exactly: $0) } as @Sendable (Int64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int64)", { UInt(clamping: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int64)", { UInt(exactly: $0) } as @Sendable (Int64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int64)", { UInt(clamping: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int64)", { UInt(exactly: $0) } as @Sendable (Int64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int64)", { UInt(clamping: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt64)", { UInt(exactly: $0) } as @Sendable (UInt64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt64)", { UInt(clamping: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt64)", { UInt(exactly: $0) } as @Sendable (UInt64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt64)", { UInt(clamping: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2544(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt64)", { UInt(exactly: $0) } as @Sendable (UInt64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt64)", { UInt(clamping: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt64)", { UInt(exactly: $0) } as @Sendable (UInt64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt64)", { UInt(clamping: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt64)", { UInt(exactly: $0) } as @Sendable (UInt64) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt64)", { UInt(clamping: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt64)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2592(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int8)", { Int64(exactly: $0) } as @Sendable (Int8) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int8)", { Int64(clamping: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int8)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int8)", { Int64(exactly: $0) } as @Sendable (Int8) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int8)", { Int64(clamping: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int8)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int8)", { Int64(exactly: $0) } as @Sendable (Int8) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int8)", { Int64(clamping: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int8)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int8)", { Int64(exactly: $0) } as @Sendable (Int8) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int8)", { Int64(clamping: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int8)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int8)", { Int64(exactly: $0) } as @Sendable (Int8) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int8)", { Int64(clamping: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int8)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt8)", { Int64(exactly: $0) } as @Sendable (UInt8) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt8)", { Int64(clamping: $0) } as @Sendable (UInt8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt8)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt8)", { Int64(exactly: $0) } as @Sendable (UInt8) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt8)", { Int64(clamping: $0) } as @Sendable (UInt8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt8)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2640(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt8)", { Int64(exactly: $0) } as @Sendable (UInt8) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt8)", { Int64(clamping: $0) } as @Sendable (UInt8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt8)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int16)", { Int64(exactly: $0) } as @Sendable (Int16) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int16)", { Int64(clamping: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int16)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int16)", { Int64(exactly: $0) } as @Sendable (Int16) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int16)", { Int64(clamping: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int16)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int16)", { Int64(exactly: $0) } as @Sendable (Int16) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int16)", { Int64(clamping: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int16)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int16)", { Int64(exactly: $0) } as @Sendable (Int16) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int16)", { Int64(clamping: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int16)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int16)", { Int64(exactly: $0) } as @Sendable (Int16) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int16)", { Int64(clamping: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int16)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt16)", { Int64(exactly: $0) } as @Sendable (UInt16) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt16)", { Int64(clamping: $0) } as @Sendable (UInt16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt16)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt16)", { Int64(exactly: $0) } as @Sendable (UInt16) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt16)", { Int64(clamping: $0) } as @Sendable (UInt16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt16)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt16)", { Int64(exactly: $0) } as @Sendable (UInt16) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt16)", { Int64(clamping: $0) } as @Sendable (UInt16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt16)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int32)", { Int64(exactly: $0) } as @Sendable (Int32) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int32)", { Int64(clamping: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int32)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int32)", { Int64(exactly: $0) } as @Sendable (Int32) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int32)", { Int64(clamping: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int32)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int32)", { Int64(exactly: $0) } as @Sendable (Int32) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int32)", { Int64(clamping: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int32)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int32)", { Int64(exactly: $0) } as @Sendable (Int32) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int32)", { Int64(clamping: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int32)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int32)", { Int64(exactly: $0) } as @Sendable (Int32) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int32)", { Int64(clamping: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int32)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt32)", { Int64(exactly: $0) } as @Sendable (UInt32) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt32)", { Int64(clamping: $0) } as @Sendable (UInt32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt32)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt32)", { Int64(exactly: $0) } as @Sendable (UInt32) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt32)", { Int64(clamping: $0) } as @Sendable (UInt32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt32)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2688(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt32)", { Int64(exactly: $0) } as @Sendable (UInt32) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt32)", { Int64(clamping: $0) } as @Sendable (UInt32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt32)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int)", { Int64(exactly: $0) } as @Sendable (Int) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int)", { Int64(clamping: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt)", { Int64(exactly: $0) } as @Sendable (UInt) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt)", { Int64(clamping: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt)", { Int64(exactly: $0) } as @Sendable (UInt) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt)", { Int64(clamping: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt)", { Int64(exactly: $0) } as @Sendable (UInt) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt)", { Int64(clamping: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt)", { Int64(exactly: $0) } as @Sendable (UInt) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt)", { Int64(clamping: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt)", { Int64(exactly: $0) } as @Sendable (UInt) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt)", { Int64(clamping: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt)", { Int64(exactly: $0) } as @Sendable (UInt) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt)", { Int64(clamping: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2736(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt)", { Int64(exactly: $0) } as @Sendable (UInt) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt)", { Int64(clamping: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int64)", { Int64(exactly: $0) } as @Sendable (Int64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int64)", { Int64(clamping: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt64)", { Int64(exactly: $0) } as @Sendable (UInt64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt64)", { Int64(clamping: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt64)", { Int64(exactly: $0) } as @Sendable (UInt64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt64)", { Int64(clamping: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt64)", { Int64(exactly: $0) } as @Sendable (UInt64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt64)", { Int64(clamping: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt64)", { Int64(exactly: $0) } as @Sendable (UInt64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt64)", { Int64(clamping: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt64)", { Int64(exactly: $0) } as @Sendable (UInt64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt64)", { Int64(clamping: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt64)", { Int64(exactly: $0) } as @Sendable (UInt64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt64)", { Int64(clamping: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2784(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt64)", { Int64(exactly: $0) } as @Sendable (UInt64) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt64)", { Int64(clamping: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt64)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2832(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int8)", { UInt64(exactly: $0) } as @Sendable (Int8) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int8)", { UInt64(clamping: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int8)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int8)", { UInt64(exactly: $0) } as @Sendable (Int8) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int8)", { UInt64(clamping: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int8)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2880(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int8)", { UInt64(exactly: $0) } as @Sendable (Int8) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int8)", { UInt64(clamping: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int8)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int8)", { UInt64(exactly: $0) } as @Sendable (Int8) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int8)", { UInt64(clamping: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int8)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int8)", { UInt64(exactly: $0) } as @Sendable (Int8) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int8)", { UInt64(clamping: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int8)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt8)", { UInt64(exactly: $0) } as @Sendable (UInt8) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt8)", { UInt64(clamping: $0) } as @Sendable (UInt8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt8)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt8)", { UInt64(exactly: $0) } as @Sendable (UInt8) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt8)", { UInt64(clamping: $0) } as @Sendable (UInt8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt8)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt8)", { UInt64(exactly: $0) } as @Sendable (UInt8) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt8)", { UInt64(clamping: $0) } as @Sendable (UInt8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt8)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int16)", { UInt64(exactly: $0) } as @Sendable (Int16) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int16)", { UInt64(clamping: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int16)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int16)", { UInt64(exactly: $0) } as @Sendable (Int16) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int16)", { UInt64(clamping: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int16)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int16)", { UInt64(exactly: $0) } as @Sendable (Int16) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int16)", { UInt64(clamping: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int16)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int16)", { UInt64(exactly: $0) } as @Sendable (Int16) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int16)", { UInt64(clamping: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int16)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int16)", { UInt64(exactly: $0) } as @Sendable (Int16) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int16)", { UInt64(clamping: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int16)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt16)", { UInt64(exactly: $0) } as @Sendable (UInt16) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt16)", { UInt64(clamping: $0) } as @Sendable (UInt16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt16)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt16)", { UInt64(exactly: $0) } as @Sendable (UInt16) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt16)", { UInt64(clamping: $0) } as @Sendable (UInt16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt16)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt16)", { UInt64(exactly: $0) } as @Sendable (UInt16) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt16)", { UInt64(clamping: $0) } as @Sendable (UInt16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt16)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int32)", { UInt64(exactly: $0) } as @Sendable (Int32) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int32)", { UInt64(clamping: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int32)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int32)", { UInt64(exactly: $0) } as @Sendable (Int32) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int32)", { UInt64(clamping: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int32)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2928(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int32)", { UInt64(exactly: $0) } as @Sendable (Int32) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int32)", { UInt64(clamping: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int32)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int32)", { UInt64(exactly: $0) } as @Sendable (Int32) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int32)", { UInt64(clamping: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int32)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int32)", { UInt64(exactly: $0) } as @Sendable (Int32) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int32)", { UInt64(clamping: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int32)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt32)", { UInt64(exactly: $0) } as @Sendable (UInt32) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt32)", { UInt64(clamping: $0) } as @Sendable (UInt32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt32)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt32)", { UInt64(exactly: $0) } as @Sendable (UInt32) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt32)", { UInt64(clamping: $0) } as @Sendable (UInt32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt32)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt32)", { UInt64(exactly: $0) } as @Sendable (UInt32) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt32)", { UInt64(clamping: $0) } as @Sendable (UInt32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt32)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int)", { UInt64(exactly: $0) } as @Sendable (Int) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int)", { UInt64(clamping: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int)", { UInt64(exactly: $0) } as @Sendable (Int) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int)", { UInt64(clamping: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int)", { UInt64(exactly: $0) } as @Sendable (Int) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int)", { UInt64(clamping: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int)", { UInt64(exactly: $0) } as @Sendable (Int) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int)", { UInt64(clamping: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int)", { UInt64(exactly: $0) } as @Sendable (Int) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int)", { UInt64(clamping: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int)", { UInt64(exactly: $0) } as @Sendable (Int) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int)", { UInt64(clamping: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int)", { UInt64(exactly: $0) } as @Sendable (Int) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int)", { UInt64(clamping: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt)", { UInt64(exactly: $0) } as @Sendable (UInt) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt)", { UInt64(clamping: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt)", { UInt64(exactly: $0) } as @Sendable (UInt) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt)", { UInt64(clamping: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt)", { UInt64(exactly: $0) } as @Sendable (UInt) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt)", { UInt64(clamping: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2976(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt)", { UInt64(exactly: $0) } as @Sendable (UInt) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt)", { UInt64(clamping: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt)", { UInt64(exactly: $0) } as @Sendable (UInt) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt)", { UInt64(clamping: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int64)", { UInt64(exactly: $0) } as @Sendable (Int64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int64)", { UInt64(clamping: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int64)", { UInt64(exactly: $0) } as @Sendable (Int64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int64)", { UInt64(clamping: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int64)", { UInt64(exactly: $0) } as @Sendable (Int64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int64)", { UInt64(clamping: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int64)", { UInt64(exactly: $0) } as @Sendable (Int64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int64)", { UInt64(clamping: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int64)", { UInt64(exactly: $0) } as @Sendable (Int64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int64)", { UInt64(clamping: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int64)", { UInt64(exactly: $0) } as @Sendable (Int64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int64)", { UInt64(clamping: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int64)", { UInt64(exactly: $0) } as @Sendable (Int64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int64)", { UInt64(clamping: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt64)", { UInt64(exactly: $0) } as @Sendable (UInt64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt64)", { UInt64(clamping: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt64)", { UInt64(exactly: $0) } as @Sendable (UInt64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt64)", { UInt64(clamping: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt64)", { UInt64(exactly: $0) } as @Sendable (UInt64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt64)", { UInt64(clamping: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt64)", { UInt64(exactly: $0) } as @Sendable (UInt64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt64)", { UInt64(clamping: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt64)", { UInt64(exactly: $0) } as @Sendable (UInt64) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt64)", { UInt64(clamping: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt64)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3024(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3072(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int8)", { Int128(exactly: $0) } as @Sendable (Int8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int8)", { Int128(clamping: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int8)", { Int128(exactly: $0) } as @Sendable (Int8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int8)", { Int128(clamping: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int8)", { Int128(exactly: $0) } as @Sendable (Int8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int8)", { Int128(clamping: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int8)", { Int128(exactly: $0) } as @Sendable (Int8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int8)", { Int128(clamping: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int8)", { Int128(exactly: $0) } as @Sendable (Int8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int8)", { Int128(clamping: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt8)", { Int128(exactly: $0) } as @Sendable (UInt8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt8)", { Int128(clamping: $0) } as @Sendable (UInt8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt8)", { Int128(exactly: $0) } as @Sendable (UInt8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt8)", { Int128(clamping: $0) } as @Sendable (UInt8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt8)", { Int128(exactly: $0) } as @Sendable (UInt8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt8)", { Int128(clamping: $0) } as @Sendable (UInt8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int16)", { Int128(exactly: $0) } as @Sendable (Int16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int16)", { Int128(clamping: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int16)", { Int128(exactly: $0) } as @Sendable (Int16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int16)", { Int128(clamping: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int16)", { Int128(exactly: $0) } as @Sendable (Int16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int16)", { Int128(clamping: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int16)", { Int128(exactly: $0) } as @Sendable (Int16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int16)", { Int128(clamping: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3120(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int16)", { Int128(exactly: $0) } as @Sendable (Int16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int16)", { Int128(clamping: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt16)", { Int128(exactly: $0) } as @Sendable (UInt16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt16)", { Int128(clamping: $0) } as @Sendable (UInt16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt16)", { Int128(exactly: $0) } as @Sendable (UInt16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt16)", { Int128(clamping: $0) } as @Sendable (UInt16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt16)", { Int128(exactly: $0) } as @Sendable (UInt16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt16)", { Int128(clamping: $0) } as @Sendable (UInt16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int32)", { Int128(exactly: $0) } as @Sendable (Int32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int32)", { Int128(clamping: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int32)", { Int128(exactly: $0) } as @Sendable (Int32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int32)", { Int128(clamping: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int32)", { Int128(exactly: $0) } as @Sendable (Int32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int32)", { Int128(clamping: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int32)", { Int128(exactly: $0) } as @Sendable (Int32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int32)", { Int128(clamping: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int32)", { Int128(exactly: $0) } as @Sendable (Int32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int32)", { Int128(clamping: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt32)", { Int128(exactly: $0) } as @Sendable (UInt32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt32)", { Int128(clamping: $0) } as @Sendable (UInt32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt32)", { Int128(exactly: $0) } as @Sendable (UInt32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt32)", { Int128(clamping: $0) } as @Sendable (UInt32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt32)", { Int128(exactly: $0) } as @Sendable (UInt32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt32)", { Int128(clamping: $0) } as @Sendable (UInt32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int)", { Int128(exactly: $0) } as @Sendable (Int) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int)", { Int128(clamping: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int)", { Int128(exactly: $0) } as @Sendable (Int) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int)", { Int128(clamping: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int)", { Int128(exactly: $0) } as @Sendable (Int) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int)", { Int128(clamping: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int)", { Int128(exactly: $0) } as @Sendable (Int) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int)", { Int128(clamping: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3168(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int)", { Int128(exactly: $0) } as @Sendable (Int) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int)", { Int128(clamping: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int)", { Int128(exactly: $0) } as @Sendable (Int) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int)", { Int128(clamping: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int)", { Int128(exactly: $0) } as @Sendable (Int) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int)", { Int128(clamping: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt)", { Int128(exactly: $0) } as @Sendable (UInt) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt)", { Int128(clamping: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt)", { Int128(exactly: $0) } as @Sendable (UInt) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt)", { Int128(clamping: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt)", { Int128(exactly: $0) } as @Sendable (UInt) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt)", { Int128(clamping: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt)", { Int128(exactly: $0) } as @Sendable (UInt) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt)", { Int128(clamping: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int64)", { Int128(exactly: $0) } as @Sendable (Int64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int64)", { Int128(clamping: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int64)", { Int128(exactly: $0) } as @Sendable (Int64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int64)", { Int128(clamping: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int64)", { Int128(exactly: $0) } as @Sendable (Int64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int64)", { Int128(clamping: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int64)", { Int128(exactly: $0) } as @Sendable (Int64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int64)", { Int128(clamping: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int64)", { Int128(exactly: $0) } as @Sendable (Int64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int64)", { Int128(clamping: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int64)", { Int128(exactly: $0) } as @Sendable (Int64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int64)", { Int128(clamping: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int64)", { Int128(exactly: $0) } as @Sendable (Int64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int64)", { Int128(clamping: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt64)", { Int128(exactly: $0) } as @Sendable (UInt64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt64)", { Int128(clamping: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt64)", { Int128(exactly: $0) } as @Sendable (UInt64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt64)", { Int128(clamping: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3216(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt64)", { Int128(exactly: $0) } as @Sendable (UInt64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt64)", { Int128(clamping: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt64)", { Int128(exactly: $0) } as @Sendable (UInt64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt64)", { Int128(clamping: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt128)", { Int128(exactly: $0) } as @Sendable (UInt128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt128)", { Int128(clamping: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt128)", { Int128(exactly: $0) } as @Sendable (UInt128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt128)", { Int128(clamping: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt128)", { Int128(exactly: $0) } as @Sendable (UInt128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt128)", { Int128(clamping: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt128)", { Int128(exactly: $0) } as @Sendable (UInt128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt128)", { Int128(clamping: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt128)", { Int128(exactly: $0) } as @Sendable (UInt128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt128)", { Int128(clamping: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3264(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt128)", { Int128(exactly: $0) } as @Sendable (UInt128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt128)", { Int128(clamping: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt128)", { Int128(exactly: $0) } as @Sendable (UInt128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt128)", { Int128(clamping: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int8)", { UInt128(exactly: $0) } as @Sendable (Int8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int8)", { UInt128(clamping: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int8)", { UInt128(exactly: $0) } as @Sendable (Int8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int8)", { UInt128(clamping: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int8)", { UInt128(exactly: $0) } as @Sendable (Int8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int8)", { UInt128(clamping: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int8)", { UInt128(exactly: $0) } as @Sendable (Int8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int8)", { UInt128(clamping: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int8)", { UInt128(exactly: $0) } as @Sendable (Int8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int8)", { UInt128(clamping: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt8)", { UInt128(exactly: $0) } as @Sendable (UInt8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt8)", { UInt128(clamping: $0) } as @Sendable (UInt8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt8)", { UInt128(exactly: $0) } as @Sendable (UInt8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt8)", { UInt128(clamping: $0) } as @Sendable (UInt8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt8)", { UInt128(exactly: $0) } as @Sendable (UInt8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt8)", { UInt128(clamping: $0) } as @Sendable (UInt8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int16)", { UInt128(exactly: $0) } as @Sendable (Int16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int16)", { UInt128(clamping: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int16)", { UInt128(exactly: $0) } as @Sendable (Int16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int16)", { UInt128(clamping: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int16)", { UInt128(exactly: $0) } as @Sendable (Int16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int16)", { UInt128(clamping: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int16)", { UInt128(exactly: $0) } as @Sendable (Int16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int16)", { UInt128(clamping: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int16)", { UInt128(exactly: $0) } as @Sendable (Int16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int16)", { UInt128(clamping: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt16)", { UInt128(exactly: $0) } as @Sendable (UInt16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt16)", { UInt128(clamping: $0) } as @Sendable (UInt16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3312(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt16)", { UInt128(exactly: $0) } as @Sendable (UInt16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt16)", { UInt128(clamping: $0) } as @Sendable (UInt16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt16)", { UInt128(exactly: $0) } as @Sendable (UInt16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt16)", { UInt128(clamping: $0) } as @Sendable (UInt16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int32)", { UInt128(exactly: $0) } as @Sendable (Int32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int32)", { UInt128(clamping: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int32)", { UInt128(exactly: $0) } as @Sendable (Int32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int32)", { UInt128(clamping: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int32)", { UInt128(exactly: $0) } as @Sendable (Int32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int32)", { UInt128(clamping: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int32)", { UInt128(exactly: $0) } as @Sendable (Int32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int32)", { UInt128(clamping: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int32)", { UInt128(exactly: $0) } as @Sendable (Int32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int32)", { UInt128(clamping: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt32)", { UInt128(exactly: $0) } as @Sendable (UInt32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt32)", { UInt128(clamping: $0) } as @Sendable (UInt32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt32)", { UInt128(exactly: $0) } as @Sendable (UInt32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt32)", { UInt128(clamping: $0) } as @Sendable (UInt32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt32)", { UInt128(exactly: $0) } as @Sendable (UInt32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt32)", { UInt128(clamping: $0) } as @Sendable (UInt32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int)", { UInt128(exactly: $0) } as @Sendable (Int) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int)", { UInt128(clamping: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int)", { UInt128(exactly: $0) } as @Sendable (Int) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int)", { UInt128(clamping: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int)", { UInt128(exactly: $0) } as @Sendable (Int) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int)", { UInt128(clamping: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int)", { UInt128(exactly: $0) } as @Sendable (Int) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int)", { UInt128(clamping: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int)", { UInt128(exactly: $0) } as @Sendable (Int) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int)", { UInt128(clamping: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int)", { UInt128(exactly: $0) } as @Sendable (Int) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int)", { UInt128(clamping: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3360(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int)", { UInt128(exactly: $0) } as @Sendable (Int) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int)", { UInt128(clamping: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt)", { UInt128(exactly: $0) } as @Sendable (UInt) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt)", { UInt128(clamping: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt)", { UInt128(exactly: $0) } as @Sendable (UInt) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt)", { UInt128(clamping: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt)", { UInt128(exactly: $0) } as @Sendable (UInt) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt)", { UInt128(clamping: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt)", { UInt128(exactly: $0) } as @Sendable (UInt) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt)", { UInt128(clamping: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int64)", { UInt128(exactly: $0) } as @Sendable (Int64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int64)", { UInt128(clamping: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int64)", { UInt128(exactly: $0) } as @Sendable (Int64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int64)", { UInt128(clamping: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int64)", { UInt128(exactly: $0) } as @Sendable (Int64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int64)", { UInt128(clamping: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int64)", { UInt128(exactly: $0) } as @Sendable (Int64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int64)", { UInt128(clamping: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int64)", { UInt128(exactly: $0) } as @Sendable (Int64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int64)", { UInt128(clamping: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int64)", { UInt128(exactly: $0) } as @Sendable (Int64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int64)", { UInt128(clamping: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int64)", { UInt128(exactly: $0) } as @Sendable (Int64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int64)", { UInt128(clamping: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt64)", { UInt128(exactly: $0) } as @Sendable (UInt64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt64)", { UInt128(clamping: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt64)", { UInt128(exactly: $0) } as @Sendable (UInt64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt64)", { UInt128(clamping: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt64)", { UInt128(exactly: $0) } as @Sendable (UInt64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt64)", { UInt128(clamping: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt64)", { UInt128(exactly: $0) } as @Sendable (UInt64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt64)", { UInt128(clamping: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3408(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int128)", { UInt128(exactly: $0) } as @Sendable (Int128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int128)", { UInt128(clamping: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int128)", { UInt128(exactly: $0) } as @Sendable (Int128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int128)", { UInt128(clamping: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int128)", { UInt128(exactly: $0) } as @Sendable (Int128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int128)", { UInt128(clamping: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int128)", { UInt128(exactly: $0) } as @Sendable (Int128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int128)", { UInt128(clamping: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int128)", { UInt128(exactly: $0) } as @Sendable (Int128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int128)", { UInt128(clamping: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int128)", { UInt128(exactly: $0) } as @Sendable (Int128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int128)", { UInt128(clamping: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int128)", { UInt128(exactly: $0) } as @Sendable (Int128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int128)", { UInt128(clamping: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt128)", { UInt128(exactly: $0) } as @Sendable (UInt128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt128)", { UInt128(clamping: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt128)", { UInt128(exactly: $0) } as @Sendable (UInt128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt128)", { UInt128(clamping: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt128)", { UInt128(exactly: $0) } as @Sendable (UInt128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt128)", { UInt128(clamping: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt128)", { UInt128(exactly: $0) } as @Sendable (UInt128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt128)", { UInt128(clamping: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt128)", { UInt128(exactly: $0) } as @Sendable (UInt128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt128)", { UInt128(clamping: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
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
    try часть1584(&память)
    try часть1632(&память)
    try часть1680(&память)
    try часть1728(&память)
    try часть1776(&память)
    try часть1824(&память)
    try часть1872(&память)
    try часть1920(&память)
    try часть1968(&память)
    try часть2016(&память)
    try часть2064(&память)
    try часть2112(&память)
    try часть2160(&память)
    try часть2208(&память)
    try часть2256(&память)
    try часть2304(&память)
    try часть2352(&память)
    try часть2400(&память)
    try часть2448(&память)
    try часть2496(&память)
    try часть2544(&память)
    try часть2592(&память)
    try часть2640(&память)
    try часть2688(&память)
    try часть2736(&память)
    try часть2784(&память)
    try часть2832(&память)
    try часть2880(&память)
    try часть2928(&память)
    try часть2976(&память)
    try часть3024(&память)
    try часть3072(&память)
    try часть3120(&память)
    try часть3168(&память)
    try часть3216(&память)
    try часть3264(&память)
    try часть3312(&память)
    try часть3360(&память)
    try часть3408(&память)
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
