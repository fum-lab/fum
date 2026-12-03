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
func элементыПравки(_ текст: String) throws -> [[UInt8]] {
    guard текст.utf8.count <= 65536 else { throw POSIXError(.E2BIG) }
    return текст.map { Array(String($0).utf8) }
}

func элементыПравки(_ строки: [String]) throws -> [[UInt8]] {
    guard строки.count <= 65536 else { throw POSIXError(.E2BIG) }
    var остаток = 65536
    for строка in строки {
        let размер = строка.utf8.count
        guard размер <= остаток else { throw POSIXError(.E2BIG) }
        остаток -= размер
    }
    return строки.map { Array($0.utf8) }
}

struct ПравкаAPI<Документ, Элемент: Hashable & Sendable>: Sendable {
    private let исходник: [Элемент]
    private let начало: Int
    private let хвост: Int
    private let разность: CollectionDifference<Элемент>

    init(_ до: [Элемент], _ после: [Элемент]) throws {
        guard до.count <= 65536, после.count <= 65536 else { throw POSIXError(.E2BIG) }
        let общая = min(до.count, после.count)
        var i = 0, j = 0
        while i < общая && до[i] == после[i] { i += 1 }
        while j < общая - i && до[до.count-1-j] == после[после.count-1-j] { j += 1 }
        let a = до[i..<(до.count-j)], b = после[i..<(после.count-j)]
        guard a.isEmpty || b.isEmpty || a.count + b.count <= 2048 else { throw POSIXError(.E2BIG) }
        let разность: CollectionDifference<Элемент>
        if a.isEmpty || b.isEmpty {
            // Позиции относительно середины известны без поиска совпадающих элементов.
            let вставка = a.isEmpty
            let изменения = (вставка ? b : a).enumerated().map { k, элемент -> CollectionDifference<Элемент>.Change in
                вставка ? .insert(offset: k, element: элемент, associatedWith: nil)
                        : .remove(offset: k, element: элемент, associatedWith: nil)
            }
            guard let готовая = CollectionDifference(изменения) else { throw POSIXError(.EINVAL) }
            разность = готовая
        } else {
            разность = Array(b).difference(from: Array(a))
        }
        self.init(до, i, j, разность)
    }

    private init(_ до: [Элемент], _ i: Int, _ j: Int, _ разность: CollectionDifference<Элемент>) {
        исходник = до
        начало = i
        хвост = j
        self.разность = разность
    }

    func применить(_ текущее: [Элемент]) throws -> [Элемент] {
        guard текущее == исходник else { throw NSError(domain: "FUMA.Edit", code: 1) }
        let диапазон = начало..<(исходник.count-хвост)
        guard let замена = Array(исходник[диапазон]).applying(разность) else { throw POSIXError(.EINVAL) }
        var итог = исходник
        итог.replaceSubrange(диапазон, with: замена)
        return итог
    }

    func обратная() throws -> Self {
        Self(try применить(исходник), начало, хвост, разность.inverse())
    }

    private func позиция(_ изменение: CollectionDifference<Элемент>.Change) -> Int {
        switch изменение {
        case .insert(let i, _, _), .remove(let i, _, _): return начало + i
        }
    }

    var вставки: [Int] { разность.insertions.map(позиция) }
    var удаления: [Int] { разность.removals.map(позиция) }
    var перемещения: [[Int]] {
        разность.inferringMoves().removals.compactMap {
            guard case let .remove(i, _, j?) = $0 else { return nil }
            return [начало + i, начало + j]
        }
    }
}
struct ДиапазонТекстаAPI: Sendable {
    let source: String
    let lower: Int
    let upper: Int

    init(_ text: String, _ lower: Int, _ upper: Int) throws {
        guard lower >= 0, lower <= upper, upper <= text.count else { throw POSIXError(.ERANGE) }
        self.source = text
        self.lower = lower
        self.upper = upper
    }

    func indices(in text: String) throws -> Range<String.Index> {
        guard text.utf8.elementsEqual(source.utf8) else { throw POSIXError(.EINVAL) }
        let start = text.index(text.startIndex, offsetBy: lower)
        return start..<text.index(start, offsetBy: upper - lower)
    }

    static func leap(_ text: String, _ needle: String, _ anchor: Int, _ forward: Bool) throws -> Self {
        let n = text.count, width = needle.count
        guard width > 0 else { throw POSIXError(.EINVAL) }
        guard anchor >= -1, anchor <= n else { throw POSIXError(.ERANGE) }
        let last = n - width
        guard last >= 0, forward ? anchor < last : anchor > 0 else { throw POSIXError(.ENOENT) }
        var i = forward ? anchor + 1 : min(anchor - 1, last)
        var pos = text.index(text.startIndex, offsetBy: i)
        while true {
            if text[pos...].starts(with: needle) { return try Self(text, i, i + width) }
            if forward ? i == last : i == 0 { throw POSIXError(.ENOENT) }
            pos = forward ? text.index(after: pos) : text.index(before: pos)
            i += forward ? 1 : -1
        }
    }
}
@MainActor func часть0(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "FUMA.Text.value(String)", { $0 } as @MainActor @Sendable (String) throws -> String)
    try выполнить(&память, "FUMA.Text.value(String)", { $0 } as @MainActor @Sendable (String) throws -> String)
    try выполнить(&память, "FUMA.Text.leap(String,String,Int,Bool)", { try ДиапазонТекстаAPI.leap($0, $1, $2, $3) } as @MainActor @Sendable (String, String, Int, Bool) throws -> ДиапазонТекстаAPI)
    try выполнитьИзменение(&память, "Swift.String.replaceSubrange(String,Range<String.Index>,String) mutating", { let bounds = try $1.indices(in: $0); return $0.replaceSubrange(bounds, with: $2) } as @MainActor @Sendable (inout String, ДиапазонТекстаAPI, String) throws -> Void)
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<String>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.removals(Edit<String>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.insertions(Edit<String>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнитьИзменение(&память, "FUMA.Edit.apply(String,Edit<String>) mutating", { let parts = try $1.применить(элементыПравки($0)); $0 = String(decoding: parts.flatMap { $0 }, as: UTF8.self); return $0 } as @MainActor @Sendable (inout String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнитьИзменение(&память, "FUMA.Edit.apply(String,Edit<String>) mutating", { let parts = try $1.применить(элементыПравки($0)); $0 = String(decoding: parts.flatMap { $0 }, as: UTF8.self); return $0 } as @MainActor @Sendable (inout String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<String>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<String>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<String>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<String>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнитьИзменение(&память, "FUMA.Edit.apply(String,Edit<String>) mutating", { let parts = try $1.применить(элементыПравки($0)); $0 = String(decoding: parts.flatMap { $0 }, as: UTF8.self); return $0 } as @MainActor @Sendable (inout String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнитьИзменение(&память, "FUMA.Edit.apply(String,Edit<String>) mutating", { let parts = try $1.применить(элементыПравки($0)); $0 = String(decoding: parts.flatMap { $0 }, as: UTF8.self); return $0 } as @MainActor @Sendable (inout String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнитьИзменение(&память, "FUMA.Edit.apply(String,Edit<String>) mutating", { let parts = try $1.применить(элементыПравки($0)); $0 = String(decoding: parts.flatMap { $0 }, as: UTF8.self); return $0 } as @MainActor @Sendable (inout String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.between([Int],[Int])", { try ПравкаAPI<[Int], Int>($0, $1) } as @MainActor @Sendable ([Int], [Int]) throws -> ПравкаAPI<[Int], Int>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[Int]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[Int], Int>) throws -> ПравкаAPI<[Int], Int>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[Int]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[Int], Int>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[Int]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[Int], Int>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[Int]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[Int], Int>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([Int],Edit<[Int]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int], ПравкаAPI<[Int], Int>) throws -> [Int])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int],Edit<[Int]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int], ПравкаAPI<[Int], Int>) throws -> [Int])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int],Edit<[Int]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int], ПравкаAPI<[Int], Int>) throws -> [Int])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int],Edit<[Int]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int], ПравкаAPI<[Int], Int>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.applying([Int],Edit<[Int]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int], ПравкаAPI<[Int], Int>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.applying([Int],Edit<[Int]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int], ПравкаAPI<[Int], Int>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.between([Int8],[Int8])", { try ПравкаAPI<[Int8], Int8>($0, $1) } as @MainActor @Sendable ([Int8], [Int8]) throws -> ПравкаAPI<[Int8], Int8>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[Int8]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[Int8], Int8>) throws -> ПравкаAPI<[Int8], Int8>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[Int8]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[Int8], Int8>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[Int8]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[Int8], Int8>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[Int8]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[Int8], Int8>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([Int8],Edit<[Int8]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int8], ПравкаAPI<[Int8], Int8>) throws -> [Int8])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int8],Edit<[Int8]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int8], ПравкаAPI<[Int8], Int8>) throws -> [Int8])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int8],Edit<[Int8]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int8], ПравкаAPI<[Int8], Int8>) throws -> [Int8])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int8],Edit<[Int8]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int8], ПравкаAPI<[Int8], Int8>) throws -> [Int8])
    try выполнить(&память, "FUMA.Edit.applying([Int8],Edit<[Int8]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int8], ПравкаAPI<[Int8], Int8>) throws -> [Int8])
    try выполнить(&память, "FUMA.Edit.applying([Int8],Edit<[Int8]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int8], ПравкаAPI<[Int8], Int8>) throws -> [Int8])
    try выполнить(&память, "FUMA.Edit.between([Int16],[Int16])", { try ПравкаAPI<[Int16], Int16>($0, $1) } as @MainActor @Sendable ([Int16], [Int16]) throws -> ПравкаAPI<[Int16], Int16>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[Int16]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[Int16], Int16>) throws -> ПравкаAPI<[Int16], Int16>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[Int16]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[Int16], Int16>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[Int16]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[Int16], Int16>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[Int16]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[Int16], Int16>) throws -> [[Int]])
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "FUMA.Edit.applying([Int16],Edit<[Int16]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int16], ПравкаAPI<[Int16], Int16>) throws -> [Int16])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int16],Edit<[Int16]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int16], ПравкаAPI<[Int16], Int16>) throws -> [Int16])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int16],Edit<[Int16]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int16], ПравкаAPI<[Int16], Int16>) throws -> [Int16])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int16],Edit<[Int16]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int16], ПравкаAPI<[Int16], Int16>) throws -> [Int16])
    try выполнить(&память, "FUMA.Edit.applying([Int16],Edit<[Int16]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int16], ПравкаAPI<[Int16], Int16>) throws -> [Int16])
    try выполнить(&память, "FUMA.Edit.applying([Int16],Edit<[Int16]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int16], ПравкаAPI<[Int16], Int16>) throws -> [Int16])
    try выполнить(&память, "FUMA.Edit.between([Int32],[Int32])", { try ПравкаAPI<[Int32], Int32>($0, $1) } as @MainActor @Sendable ([Int32], [Int32]) throws -> ПравкаAPI<[Int32], Int32>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[Int32]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[Int32], Int32>) throws -> ПравкаAPI<[Int32], Int32>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[Int32]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[Int32], Int32>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[Int32]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[Int32], Int32>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[Int32]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[Int32], Int32>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([Int32],Edit<[Int32]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int32], ПравкаAPI<[Int32], Int32>) throws -> [Int32])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int32],Edit<[Int32]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int32], ПравкаAPI<[Int32], Int32>) throws -> [Int32])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int32],Edit<[Int32]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int32], ПравкаAPI<[Int32], Int32>) throws -> [Int32])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int32],Edit<[Int32]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int32], ПравкаAPI<[Int32], Int32>) throws -> [Int32])
    try выполнить(&память, "FUMA.Edit.applying([Int32],Edit<[Int32]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int32], ПравкаAPI<[Int32], Int32>) throws -> [Int32])
    try выполнить(&память, "FUMA.Edit.applying([Int32],Edit<[Int32]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int32], ПравкаAPI<[Int32], Int32>) throws -> [Int32])
    try выполнить(&память, "FUMA.Edit.between([Int64],[Int64])", { try ПравкаAPI<[Int64], Int64>($0, $1) } as @MainActor @Sendable ([Int64], [Int64]) throws -> ПравкаAPI<[Int64], Int64>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[Int64]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[Int64], Int64>) throws -> ПравкаAPI<[Int64], Int64>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[Int64]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[Int64], Int64>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[Int64]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[Int64], Int64>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[Int64]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[Int64], Int64>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([Int64],Edit<[Int64]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int64], ПравкаAPI<[Int64], Int64>) throws -> [Int64])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int64],Edit<[Int64]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int64], ПравкаAPI<[Int64], Int64>) throws -> [Int64])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int64],Edit<[Int64]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int64], ПравкаAPI<[Int64], Int64>) throws -> [Int64])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Int64],Edit<[Int64]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Int64], ПравкаAPI<[Int64], Int64>) throws -> [Int64])
    try выполнить(&память, "FUMA.Edit.applying([Int64],Edit<[Int64]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int64], ПравкаAPI<[Int64], Int64>) throws -> [Int64])
    try выполнить(&память, "FUMA.Edit.applying([Int64],Edit<[Int64]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Int64], ПравкаAPI<[Int64], Int64>) throws -> [Int64])
    try выполнить(&память, "FUMA.Edit.between([UInt],[UInt])", { try ПравкаAPI<[UInt], UInt>($0, $1) } as @MainActor @Sendable ([UInt], [UInt]) throws -> ПравкаAPI<[UInt], UInt>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[UInt]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[UInt], UInt>) throws -> ПравкаAPI<[UInt], UInt>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[UInt]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[UInt], UInt>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[UInt]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[UInt], UInt>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[UInt]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[UInt], UInt>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([UInt],Edit<[UInt]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt], ПравкаAPI<[UInt], UInt>) throws -> [UInt])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt],Edit<[UInt]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt], ПравкаAPI<[UInt], UInt>) throws -> [UInt])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt],Edit<[UInt]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt], ПравкаAPI<[UInt], UInt>) throws -> [UInt])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt],Edit<[UInt]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt], ПравкаAPI<[UInt], UInt>) throws -> [UInt])
    try выполнить(&память, "FUMA.Edit.applying([UInt],Edit<[UInt]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt], ПравкаAPI<[UInt], UInt>) throws -> [UInt])
    try выполнить(&память, "FUMA.Edit.applying([UInt],Edit<[UInt]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt], ПравкаAPI<[UInt], UInt>) throws -> [UInt])
    try выполнить(&память, "FUMA.Edit.between([UInt8],[UInt8])", { try ПравкаAPI<[UInt8], UInt8>($0, $1) } as @MainActor @Sendable ([UInt8], [UInt8]) throws -> ПравкаAPI<[UInt8], UInt8>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[UInt8]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[UInt8], UInt8>) throws -> ПравкаAPI<[UInt8], UInt8>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[UInt8]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[UInt8], UInt8>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[UInt8]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[UInt8], UInt8>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[UInt8]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[UInt8], UInt8>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([UInt8],Edit<[UInt8]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt8], ПравкаAPI<[UInt8], UInt8>) throws -> [UInt8])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt8],Edit<[UInt8]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt8], ПравкаAPI<[UInt8], UInt8>) throws -> [UInt8])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt8],Edit<[UInt8]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt8], ПравкаAPI<[UInt8], UInt8>) throws -> [UInt8])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt8],Edit<[UInt8]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt8], ПравкаAPI<[UInt8], UInt8>) throws -> [UInt8])
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "FUMA.Edit.applying([UInt8],Edit<[UInt8]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt8], ПравкаAPI<[UInt8], UInt8>) throws -> [UInt8])
    try выполнить(&память, "FUMA.Edit.applying([UInt8],Edit<[UInt8]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt8], ПравкаAPI<[UInt8], UInt8>) throws -> [UInt8])
    try выполнить(&память, "FUMA.Edit.between([UInt16],[UInt16])", { try ПравкаAPI<[UInt16], UInt16>($0, $1) } as @MainActor @Sendable ([UInt16], [UInt16]) throws -> ПравкаAPI<[UInt16], UInt16>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[UInt16]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[UInt16], UInt16>) throws -> ПравкаAPI<[UInt16], UInt16>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[UInt16]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[UInt16], UInt16>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[UInt16]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[UInt16], UInt16>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[UInt16]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[UInt16], UInt16>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([UInt16],Edit<[UInt16]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt16], ПравкаAPI<[UInt16], UInt16>) throws -> [UInt16])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt16],Edit<[UInt16]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt16], ПравкаAPI<[UInt16], UInt16>) throws -> [UInt16])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt16],Edit<[UInt16]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt16], ПравкаAPI<[UInt16], UInt16>) throws -> [UInt16])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt16],Edit<[UInt16]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt16], ПравкаAPI<[UInt16], UInt16>) throws -> [UInt16])
    try выполнить(&память, "FUMA.Edit.applying([UInt16],Edit<[UInt16]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt16], ПравкаAPI<[UInt16], UInt16>) throws -> [UInt16])
    try выполнить(&память, "FUMA.Edit.applying([UInt16],Edit<[UInt16]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt16], ПравкаAPI<[UInt16], UInt16>) throws -> [UInt16])
    try выполнить(&память, "FUMA.Edit.between([UInt32],[UInt32])", { try ПравкаAPI<[UInt32], UInt32>($0, $1) } as @MainActor @Sendable ([UInt32], [UInt32]) throws -> ПравкаAPI<[UInt32], UInt32>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[UInt32]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[UInt32], UInt32>) throws -> ПравкаAPI<[UInt32], UInt32>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[UInt32]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[UInt32], UInt32>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[UInt32]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[UInt32], UInt32>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[UInt32]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[UInt32], UInt32>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([UInt32],Edit<[UInt32]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt32], ПравкаAPI<[UInt32], UInt32>) throws -> [UInt32])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt32],Edit<[UInt32]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt32], ПравкаAPI<[UInt32], UInt32>) throws -> [UInt32])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt32],Edit<[UInt32]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt32], ПравкаAPI<[UInt32], UInt32>) throws -> [UInt32])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt32],Edit<[UInt32]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt32], ПравкаAPI<[UInt32], UInt32>) throws -> [UInt32])
    try выполнить(&память, "FUMA.Edit.applying([UInt32],Edit<[UInt32]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt32], ПравкаAPI<[UInt32], UInt32>) throws -> [UInt32])
    try выполнить(&память, "FUMA.Edit.applying([UInt32],Edit<[UInt32]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt32], ПравкаAPI<[UInt32], UInt32>) throws -> [UInt32])
    try выполнить(&память, "FUMA.Edit.between([UInt64],[UInt64])", { try ПравкаAPI<[UInt64], UInt64>($0, $1) } as @MainActor @Sendable ([UInt64], [UInt64]) throws -> ПравкаAPI<[UInt64], UInt64>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[UInt64]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[UInt64], UInt64>) throws -> ПравкаAPI<[UInt64], UInt64>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[UInt64]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[UInt64], UInt64>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[UInt64]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[UInt64], UInt64>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[UInt64]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[UInt64], UInt64>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([UInt64],Edit<[UInt64]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt64], ПравкаAPI<[UInt64], UInt64>) throws -> [UInt64])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt64],Edit<[UInt64]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt64], ПравкаAPI<[UInt64], UInt64>) throws -> [UInt64])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt64],Edit<[UInt64]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt64], ПравкаAPI<[UInt64], UInt64>) throws -> [UInt64])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([UInt64],Edit<[UInt64]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [UInt64], ПравкаAPI<[UInt64], UInt64>) throws -> [UInt64])
    try выполнить(&память, "FUMA.Edit.applying([UInt64],Edit<[UInt64]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt64], ПравкаAPI<[UInt64], UInt64>) throws -> [UInt64])
    try выполнить(&память, "FUMA.Edit.applying([UInt64],Edit<[UInt64]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([UInt64], ПравкаAPI<[UInt64], UInt64>) throws -> [UInt64])
    try выполнить(&память, "FUMA.Edit.between([String],[String])", { try ПравкаAPI<[String], [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable ([String], [String]) throws -> ПравкаAPI<[String], [UInt8]>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[String]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[String], [UInt8]>) throws -> ПравкаAPI<[String], [UInt8]>)
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[String]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[String], [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[String]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[String], [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[String]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[String], [UInt8]>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([String],Edit<[String]>)", { let parts = try $1.применить(элементыПравки($0)); return parts.map { String(decoding: $0, as: UTF8.self) } } as @MainActor @Sendable ([String], ПравкаAPI<[String], [UInt8]>) throws -> [String])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([String],Edit<[String]>) mutating", { let parts = try $1.применить(элементыПравки($0)); $0 = parts.map { String(decoding: $0, as: UTF8.self) }; return $0 } as @MainActor @Sendable (inout [String], ПравкаAPI<[String], [UInt8]>) throws -> [String])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([String],Edit<[String]>) mutating", { let parts = try $1.применить(элементыПравки($0)); $0 = parts.map { String(decoding: $0, as: UTF8.self) }; return $0 } as @MainActor @Sendable (inout [String], ПравкаAPI<[String], [UInt8]>) throws -> [String])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([String],Edit<[String]>) mutating", { let parts = try $1.применить(элементыПравки($0)); $0 = parts.map { String(decoding: $0, as: UTF8.self) }; return $0 } as @MainActor @Sendable (inout [String], ПравкаAPI<[String], [UInt8]>) throws -> [String])
    try выполнить(&память, "FUMA.Edit.applying([String],Edit<[String]>)", { let parts = try $1.применить(элементыПравки($0)); return parts.map { String(decoding: $0, as: UTF8.self) } } as @MainActor @Sendable ([String], ПравкаAPI<[String], [UInt8]>) throws -> [String])
    try выполнить(&память, "FUMA.Edit.applying([String],Edit<[String]>)", { let parts = try $1.применить(элементыПравки($0)); return parts.map { String(decoding: $0, as: UTF8.self) } } as @MainActor @Sendable ([String], ПравкаAPI<[String], [UInt8]>) throws -> [String])
    try выполнить(&память, "FUMA.Edit.between([Bool],[Bool])", { try ПравкаAPI<[Bool], Bool>($0, $1) } as @MainActor @Sendable ([Bool], [Bool]) throws -> ПравкаAPI<[Bool], Bool>)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<[Bool]>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<[Bool], Bool>) throws -> ПравкаAPI<[Bool], Bool>)
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "FUMA.Edit.insertions(Edit<[Bool]>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<[Bool], Bool>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.removals(Edit<[Bool]>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<[Bool], Bool>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<[Bool]>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<[Bool], Bool>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying([Bool],Edit<[Bool]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Bool], ПравкаAPI<[Bool], Bool>) throws -> [Bool])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Bool],Edit<[Bool]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Bool], ПравкаAPI<[Bool], Bool>) throws -> [Bool])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Bool],Edit<[Bool]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Bool], ПравкаAPI<[Bool], Bool>) throws -> [Bool])
    try выполнитьИзменение(&память, "FUMA.Edit.apply([Bool],Edit<[Bool]>) mutating", { let parts = try $1.применить($0); $0 = parts; return $0 } as @MainActor @Sendable (inout [Bool], ПравкаAPI<[Bool], Bool>) throws -> [Bool])
    try выполнить(&память, "FUMA.Edit.applying([Bool],Edit<[Bool]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Bool], ПравкаAPI<[Bool], Bool>) throws -> [Bool])
    try выполнить(&память, "FUMA.Edit.applying([Bool],Edit<[Bool]>)", { let parts = try $1.применить($0); return parts } as @MainActor @Sendable ([Bool], ПравкаAPI<[Bool], Bool>) throws -> [Bool])
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.removals(Edit<String>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.insertions(Edit<String>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<String>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<String>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.removals(Edit<String>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.insertions(Edit<String>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<String>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<String>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.removals(Edit<String>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.insertions(Edit<String>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<String>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<String>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.removals(Edit<String>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.insertions(Edit<String>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<String>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<String>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.removals(Edit<String>)", { $0.удаления } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.insertions(Edit<String>)", { $0.вставки } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [Int])
    try выполнить(&память, "FUMA.Edit.moves(Edit<String>)", { $0.перемещения } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> [[Int]])
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.inverse(Edit<String>)", { try $0.обратная() } as @MainActor @Sendable (ПравкаAPI<String, [UInt8]>) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.applying(String,Edit<String>)", { let parts = try $1.применить(элементыПравки($0)); return String(decoding: parts.flatMap { $0 }, as: UTF8.self) } as @MainActor @Sendable (String, ПравкаAPI<String, [UInt8]>) throws -> String)
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
    try выполнить(&память, "FUMA.Edit.between(String,String)", { try ПравкаAPI<String, [UInt8]>(элементыПравки($0), элементыПравки($1)) } as @MainActor @Sendable (String, String) throws -> ПравкаAPI<String, [UInt8]>)
}
do {
    var память = ПамятьAPI()
    try часть0(&память)
    try часть48(&память)
    try часть96(&память)
    try часть144(&память)
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
