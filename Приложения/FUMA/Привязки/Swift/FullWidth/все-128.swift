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
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Function.parse<Int128>(radix:Int)", { base in guard (2...36).contains(base) else { throw POSIXError(.EINVAL) }; return ФункцияAPI { Int128($0, radix: base) } } as @MainActor @Sendable (Int) throws -> ФункцияAPI<String, Int128?>)
    } else {
        try обработать("FUMA.Function.parse<Int128>(radix:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Function.parse<UInt128>(radix:Int)", { base in guard (2...36).contains(base) else { throw POSIXError(.EINVAL) }; return ФункцияAPI { UInt128($0, radix: base) } } as @MainActor @Sendable (Int) throws -> ФункцияAPI<String, UInt128?>)
    } else {
        try обработать("FUMA.Function.parse<UInt128>(radix:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.high((high: Int128, low: UInt128))", { $0.0 } as @MainActor @Sendable ((high: Int128, low: UInt128)) -> Int128)
    } else {
        try обработать("FUMA.Tuple.high((high: Int128, low: UInt128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.high((high: UInt128, low: UInt128))", { $0.0 } as @MainActor @Sendable ((high: UInt128, low: UInt128)) -> UInt128)
    } else {
        try обработать("FUMA.Tuple.high((high: UInt128, low: UInt128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.low((high: Int128, low: UInt128))", { $0.1 } as @MainActor @Sendable ((high: Int128, low: UInt128)) -> UInt128)
    } else {
        try обработать("FUMA.Tuple.low((high: Int128, low: UInt128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.low((high: UInt128, low: UInt128))", { $0.1 } as @MainActor @Sendable ((high: UInt128, low: UInt128)) -> UInt128)
    } else {
        try обработать("FUMA.Tuple.low((high: UInt128, low: UInt128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.overflow((partialValue: Int128, overflow: Bool))", { $0.1 } as @MainActor @Sendable ((partialValue: Int128, overflow: Bool)) -> Bool)
    } else {
        try обработать("FUMA.Tuple.overflow((partialValue: Int128, overflow: Bool))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.overflow((partialValue: UInt128, overflow: Bool))", { $0.1 } as @MainActor @Sendable ((partialValue: UInt128, overflow: Bool)) -> Bool)
    } else {
        try обработать("FUMA.Tuple.overflow((partialValue: UInt128, overflow: Bool))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.partialValue((partialValue: Int128, overflow: Bool))", { $0.0 } as @MainActor @Sendable ((partialValue: Int128, overflow: Bool)) -> Int128)
    } else {
        try обработать("FUMA.Tuple.partialValue((partialValue: Int128, overflow: Bool))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.partialValue((partialValue: UInt128, overflow: Bool))", { $0.0 } as @MainActor @Sendable ((partialValue: UInt128, overflow: Bool)) -> UInt128)
    } else {
        try обработать("FUMA.Tuple.partialValue((partialValue: UInt128, overflow: Bool))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.quotient((quotient: Int128, remainder: Int128))", { $0.0 } as @MainActor @Sendable ((quotient: Int128, remainder: Int128)) -> Int128)
    } else {
        try обработать("FUMA.Tuple.quotient((quotient: Int128, remainder: Int128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.quotient((quotient: UInt128, remainder: UInt128))", { $0.0 } as @MainActor @Sendable ((quotient: UInt128, remainder: UInt128)) -> UInt128)
    } else {
        try обработать("FUMA.Tuple.quotient((quotient: UInt128, remainder: UInt128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.remainder((quotient: Int128, remainder: Int128))", { $0.1 } as @MainActor @Sendable ((quotient: Int128, remainder: Int128)) -> Int128)
    } else {
        try обработать("FUMA.Tuple.remainder((quotient: Int128, remainder: Int128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "FUMA.Tuple.remainder((quotient: UInt128, remainder: UInt128))", { $0.1 } as @MainActor @Sendable ((quotient: UInt128, remainder: UInt128)) -> UInt128)
    } else {
        try обработать("FUMA.Tuple.remainder((quotient: UInt128, remainder: UInt128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Dictionary.compactMapValues([Int:String],String->Int128?)", { try $0.compactMapValues($1.вызов) } as @MainActor @Sendable ([Int:String], ФункцияAPI<String, Int128?>) throws -> [Int:Int128])
    } else {
        try обработать("Swift.Dictionary.compactMapValues([Int:String],String->Int128?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Dictionary.compactMapValues([Int:String],String->UInt128?)", { try $0.compactMapValues($1.вызов) } as @MainActor @Sendable ([Int:String], ФункцияAPI<String, UInt128?>) throws -> [Int:UInt128])
    } else {
        try обработать("Swift.Dictionary.compactMapValues([Int:String],String->UInt128?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Dictionary.compactMapValues([String:String],String->Int128?)", { try $0.compactMapValues($1.вызов) } as @MainActor @Sendable ([String:String], ФункцияAPI<String, Int128?>) throws -> [String:Int128])
    } else {
        try обработать("Swift.Dictionary.compactMapValues([String:String],String->Int128?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Dictionary.compactMapValues([String:String],String->UInt128?)", { try $0.compactMapValues($1.вызов) } as @MainActor @Sendable ([String:String], ФункцияAPI<String, UInt128?>) throws -> [String:UInt128])
    } else {
        try обработать("Swift.Dictionary.compactMapValues([String:String],String->UInt128?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Duration.attoseconds(Duration)", { $0.attoseconds } as @Sendable (Duration) -> Int128)
    } else {
        try обработать("Swift.Duration.attoseconds(Duration)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Duration.init(attoseconds:Int128)", { Duration(attoseconds: $0) } as @Sendable (Int128) -> Duration)
    } else {
        try обработать("Swift.Duration.init(attoseconds:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:Int128)", { Int(clamping: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int.init(clamping:UInt128)", { Int(clamping: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:Int128)", { Int(exactly: $0) } as @Sendable (Int128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int.init(exactly:UInt128)", { Int(exactly: $0) } as @Sendable (UInt128) -> Int?)
    } else {
        try обработать("Swift.Int.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:Int128)", { Int(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int.init(truncatingIfNeeded:UInt128)", { Int(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.Int.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.!=(Int128,Int128)", { $0 != $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.!=(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.%(Int128,Int128)", { $0 % $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.%(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.%=(Int128,Int128) mutating", { $0 %= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.%=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&(Int128,Int128)", { $0 & $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&*(Int128,Int128)", { $0 &* $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&*(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.&*=(Int128,Int128) mutating", { $0 &*= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.&*=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&+(Int128,Int128)", { $0 &+ $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&+(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.&+=(Int128,Int128) mutating", { $0 &+= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.&+=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&-(Int128,Int128)", { $0 &- $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&-(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.&-=(Int128,Int128) mutating", { $0 &-= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.&-=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&<<(Int128,Int128)", { $0 &<< $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&<<(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.&<<=(Int128,Int128) mutating", { $0 &<<= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.&<<=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.&=(Int128,Int128) mutating", { $0 &= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.&=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&>>(Int128,Int128)", { $0 &>> $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&>>(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.&>>=(Int128,Int128) mutating", { $0 &>>= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.&>>=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.*(Int128,Int128)", { $0 * $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.*(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.*=(Int128,Int128) mutating", { $0 *= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.*=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.+(Int128)", { +$0 } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.+(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.+(Int128,Int128)", { $0 + $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.+(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.+=(Int128,Int128) mutating", { $0 += $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.+=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.-(Int128)", { -$0 } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.-(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.-(Int128,Int128)", { $0 - $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.-(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.-=(Int128,Int128) mutating", { $0 -= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.-=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128./(Int128,Int128)", { $0 / $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128./(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128./=(Int128,Int128) mutating", { $0 /= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128./=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.<(Int128,Int128)", { $0 < $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.<(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.<=(Int128,Int128)", { $0 <= $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.<=(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.==(Int128,Int128)", { $0 == $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.==(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.>(Int128,Int128)", { $0 > $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.>(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.>=(Int128,Int128)", { $0 >= $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.>=(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.^(Int128,Int128)", { $0 ^ $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.^(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.^=(Int128,Int128) mutating", { $0 ^= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.^=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.addingReportingOverflow(Int128,Int128)", { $0.addingReportingOverflow($1) } as @Sendable (Int128, Int128) -> (partialValue: Int128, overflow: Bool))
    } else {
        try обработать("Swift.Int128.addingReportingOverflow(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.advanced(Int128,Int)", { $0.advanced(by: $1) } as @Sendable (Int128, Int) -> Int128)
    } else {
        try обработать("Swift.Int128.advanced(Int128,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.bigEndian(Int128)", { $0.bigEndian } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.bigEndian(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.bitWidth()", { Int128.bitWidth } as @Sendable () -> Int)
    } else {
        try обработать("Swift.Int128.bitWidth()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.bitWidth(Int128)", { $0.bitWidth } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.bitWidth(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.byteSwapped(Int128)", { $0.byteSwapped } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.byteSwapped(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.customMirror(Int128)", { $0.customMirror } as @MainActor @Sendable (Int128) -> Mirror)
    } else {
        try обработать("Swift.Int128.customMirror(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.description(Int128)", { $0.description } as @Sendable (Int128) -> String)
    } else {
        try обработать("Swift.Int128.description(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.distance(Int128,Int128)", { $0.distance(to: $1) } as @Sendable (Int128, Int128) -> Int)
    } else {
        try обработать("Swift.Int128.distance(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.dividedReportingOverflow(Int128,Int128)", { $0.dividedReportingOverflow(by: $1) } as @Sendable (Int128, Int128) -> (partialValue: Int128, overflow: Bool))
    } else {
        try обработать("Swift.Int128.dividedReportingOverflow(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.dividingFullWidth(Int128,(high: Int128, low: UInt128))", { guard $0 != 0 else { throw POSIXError(.EDOM) }; let minus = $1.high < 0; let bits = UInt128(truncatingIfNeeded: $1.high); let high = minus ? (~bits &+ ($1.low == 0 ? 1 : 0)) : bits; let low = minus ? (0 &- $1.low) : $1.low; let limit = Int128.min.magnitude + (minus != ($0 < 0) ? 1 : 0); let bound = limit.multipliedFullWidth(by: $0.magnitude); guard high < bound.high || (high == bound.high && low < bound.low) else { throw POSIXError(.ERANGE) }; return $0.dividingFullWidth($1) } as @MainActor @Sendable (Int128, (high: Int128, low: UInt128)) throws -> (quotient: Int128, remainder: Int128))
    } else {
        try обработать("Swift.Int128.dividingFullWidth(Int128,(high: Int128, low: UInt128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.hashValue(Int128)", { $0.hashValue } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.hashValue(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init()", { Int128() } as @Sendable () -> Int128)
    } else {
        try обработать("Swift.Int128.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(String)", { Int128($0) } as @Sendable (String) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(String,radix:Int)", { guard (2...36).contains($1) else { throw POSIXError(.EINVAL) }; return Int128($0, radix: $1) } as @Sendable (String, Int) throws -> Int128?)
    } else {
        try обработать("Swift.Int128.init(String,radix:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(bigEndian:Int128)", { Int128(bigEndian: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(bigEndian:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(bitPattern:UInt128)", { Int128(bitPattern: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(bitPattern:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int)", { Int128(clamping: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int128)", { Int128(clamping: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int16)", { Int128(clamping: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int32)", { Int128(clamping: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int64)", { Int128(clamping: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:Int8)", { Int128(clamping: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt)", { Int128(clamping: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt128)", { Int128(clamping: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt16)", { Int128(clamping: $0) } as @Sendable (UInt16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt32)", { Int128(clamping: $0) } as @Sendable (UInt32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt64)", { Int128(clamping: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(clamping:UInt8)", { Int128(clamping: $0) } as @Sendable (UInt8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int)", { Int128(exactly: $0) } as @Sendable (Int) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int128)", { Int128(exactly: $0) } as @Sendable (Int128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int16)", { Int128(exactly: $0) } as @Sendable (Int16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int32)", { Int128(exactly: $0) } as @Sendable (Int32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int64)", { Int128(exactly: $0) } as @Sendable (Int64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:Int8)", { Int128(exactly: $0) } as @Sendable (Int8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt)", { Int128(exactly: $0) } as @Sendable (UInt) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt128)", { Int128(exactly: $0) } as @Sendable (UInt128) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt16)", { Int128(exactly: $0) } as @Sendable (UInt16) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt32)", { Int128(exactly: $0) } as @Sendable (UInt32) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt64)", { Int128(exactly: $0) } as @Sendable (UInt64) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(exactly:UInt8)", { Int128(exactly: $0) } as @Sendable (UInt8) -> Int128?)
    } else {
        try обработать("Swift.Int128.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(integerLiteral:Int128)", { Int128(integerLiteral: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(integerLiteral:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(littleEndian:Int128)", { Int128(littleEndian: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(littleEndian:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:Int8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt128)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt16)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt32)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt64)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(truncatingIfNeeded:UInt8)", { Int128(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> Int128)
    } else {
        try обработать("Swift.Int128.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.isMultiple(Int128,Int128)", { $0.isMultiple(of: $1) } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.isMultiple(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.isSigned()", { Int128.isSigned } as @Sendable () -> Bool)
    } else {
        try обработать("Swift.Int128.isSigned()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.leadingZeroBitCount(Int128)", { $0.leadingZeroBitCount } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.leadingZeroBitCount(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.littleEndian(Int128)", { $0.littleEndian } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.littleEndian(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.magnitude(Int128)", { $0.magnitude } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.Int128.magnitude(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.max()", { Int128.max } as @Sendable () -> Int128)
    } else {
        try обработать("Swift.Int128.max()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.min()", { Int128.min } as @Sendable () -> Int128)
    } else {
        try обработать("Swift.Int128.min()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.multipliedFullWidth(Int128,Int128)", { $0.multipliedFullWidth(by: $1) } as @Sendable (Int128, Int128) -> (high: Int128, low: UInt128))
    } else {
        try обработать("Swift.Int128.multipliedFullWidth(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.multipliedReportingOverflow(Int128,Int128)", { $0.multipliedReportingOverflow(by: $1) } as @Sendable (Int128, Int128) -> (partialValue: Int128, overflow: Bool))
    } else {
        try обработать("Swift.Int128.multipliedReportingOverflow(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.negate(Int128) mutating", { $0.negate() } as @Sendable (inout Int128) -> Void)
    } else {
        try обработать("Swift.Int128.negate(Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.nonzeroBitCount(Int128)", { $0.nonzeroBitCount } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.nonzeroBitCount(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.quotientAndRemainder(Int128,Int128)", { guard $1 != 0 else { throw POSIXError(.EDOM) }; guard !$0.dividedReportingOverflow(by: $1).overflow else { throw POSIXError(.ERANGE) }; return $0.quotientAndRemainder(dividingBy: $1) } as @Sendable (Int128, Int128) throws -> (quotient: Int128, remainder: Int128))
    } else {
        try обработать("Swift.Int128.quotientAndRemainder(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.remainderReportingOverflow(Int128,Int128)", { $0.remainderReportingOverflow(dividingBy: $1) } as @Sendable (Int128, Int128) -> (partialValue: Int128, overflow: Bool))
    } else {
        try обработать("Swift.Int128.remainderReportingOverflow(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.signum(Int128)", { $0.signum() } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.signum(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.subtractingReportingOverflow(Int128,Int128)", { $0.subtractingReportingOverflow($1) } as @Sendable (Int128, Int128) -> (partialValue: Int128, overflow: Bool))
    } else {
        try обработать("Swift.Int128.subtractingReportingOverflow(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.trailingZeroBitCount(Int128)", { $0.trailingZeroBitCount } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.trailingZeroBitCount(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.words(Int128)", { $0.words } as @Sendable (Int128) -> UInt128.Words)
    } else {
        try обработать("Swift.Int128.words(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.zero()", { Int128.zero } as @Sendable () -> Int128)
    } else {
        try обработать("Swift.Int128.zero()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.|(Int128,Int128)", { $0 | $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.|(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.Int128.|=(Int128,Int128) mutating", { $0 |= $1 } as @Sendable (inout Int128, Int128) -> Void)
    } else {
        try обработать("Swift.Int128.|=(Int128,Int128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.~(Int128)", { ~$0 } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.~(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:Int128)", { Int16(clamping: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int16.init(clamping:UInt128)", { Int16(clamping: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:Int128)", { Int16(exactly: $0) } as @Sendable (Int128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int16.init(exactly:UInt128)", { Int16(exactly: $0) } as @Sendable (UInt128) -> Int16?)
    } else {
        try обработать("Swift.Int16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:Int128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int16.init(truncatingIfNeeded:UInt128)", { Int16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int16)
    } else {
        try обработать("Swift.Int16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:Int128)", { Int32(clamping: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int32.init(clamping:UInt128)", { Int32(clamping: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:Int128)", { Int32(exactly: $0) } as @Sendable (Int128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int32.init(exactly:UInt128)", { Int32(exactly: $0) } as @Sendable (UInt128) -> Int32?)
    } else {
        try обработать("Swift.Int32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:Int128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int32.init(truncatingIfNeeded:UInt128)", { Int32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int32)
    } else {
        try обработать("Swift.Int32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:Int128)", { Int64(clamping: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int64.init(clamping:UInt128)", { Int64(clamping: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:Int128)", { Int64(exactly: $0) } as @Sendable (Int128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int64.init(exactly:UInt128)", { Int64(exactly: $0) } as @Sendable (UInt128) -> Int64?)
    } else {
        try обработать("Swift.Int64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:Int128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int64.init(truncatingIfNeeded:UInt128)", { Int64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int64)
    } else {
        try обработать("Swift.Int64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:Int128)", { Int8(clamping: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int8.init(clamping:UInt128)", { Int8(clamping: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:Int128)", { Int8(exactly: $0) } as @Sendable (Int128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int8.init(exactly:UInt128)", { Int8(exactly: $0) } as @Sendable (UInt128) -> Int8?)
    } else {
        try обработать("Swift.Int8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:Int128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int8.init(truncatingIfNeeded:UInt128)", { Int8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> Int8)
    } else {
        try обработать("Swift.Int8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Optional.flatMap(String?,String->Int128?)", { try $0.flatMap($1.вызов) } as @MainActor @Sendable (String?, ФункцияAPI<String, Int128?>) throws -> Int128?)
    } else {
        try обработать("Swift.Optional.flatMap(String?,String->Int128?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Optional.flatMap(String?,String->UInt128?)", { try $0.flatMap($1.вызов) } as @MainActor @Sendable (String?, ФункцияAPI<String, UInt128?>) throws -> UInt128?)
    } else {
        try обработать("Swift.Optional.flatMap(String?,String->UInt128?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Sequence.compactMap([String],String->Int128?)", { try $0.compactMap($1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, Int128?>) throws -> [Int128])
    } else {
        try обработать("Swift.Sequence.compactMap([String],String->Int128?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Sequence.compactMap([String],String->UInt128?)", { try $0.compactMap($1.вызов) } as @MainActor @Sendable ([String], ФункцияAPI<String, UInt128?>) throws -> [UInt128])
    } else {
        try обработать("Swift.Sequence.compactMap([String],String->UInt128?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:Int128)", { UInt(clamping: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt.init(clamping:UInt128)", { UInt(clamping: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:Int128)", { UInt(exactly: $0) } as @Sendable (Int128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt.init(exactly:UInt128)", { UInt(exactly: $0) } as @Sendable (UInt128) -> UInt?)
    } else {
        try обработать("Swift.UInt.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:Int128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt.init(truncatingIfNeeded:UInt128)", { UInt(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt)
    } else {
        try обработать("Swift.UInt.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.!=(UInt128,UInt128)", { $0 != $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.!=(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.%(UInt128,UInt128)", { $0 % $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.%(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.%=(UInt128,UInt128) mutating", { $0 %= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.%=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&(UInt128,UInt128)", { $0 & $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&*(UInt128,UInt128)", { $0 &* $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&*(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.&*=(UInt128,UInt128) mutating", { $0 &*= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.&*=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&+(UInt128,UInt128)", { $0 &+ $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&+(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.&+=(UInt128,UInt128) mutating", { $0 &+= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.&+=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&-(UInt128,UInt128)", { $0 &- $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&-(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.&-=(UInt128,UInt128) mutating", { $0 &-= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.&-=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&<<(UInt128,UInt128)", { $0 &<< $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&<<(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.&<<=(UInt128,UInt128) mutating", { $0 &<<= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.&<<=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.&=(UInt128,UInt128) mutating", { $0 &= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.&=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&>>(UInt128,UInt128)", { $0 &>> $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&>>(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.&>>=(UInt128,UInt128) mutating", { $0 &>>= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.&>>=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.*(UInt128,UInt128)", { $0 * $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.*(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.*=(UInt128,UInt128) mutating", { $0 *= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.*=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.+(UInt128)", { +$0 } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.+(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.+(UInt128,UInt128)", { $0 + $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.+(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.+=(UInt128,UInt128) mutating", { $0 += $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.+=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.-(UInt128,UInt128)", { $0 - $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.-(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.-=(UInt128,UInt128) mutating", { $0 -= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.-=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128./(UInt128,UInt128)", { $0 / $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128./(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128./=(UInt128,UInt128) mutating", { $0 /= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128./=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.<(UInt128,UInt128)", { $0 < $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.<(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.<=(UInt128,UInt128)", { $0 <= $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.<=(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.==(UInt128,UInt128)", { $0 == $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.==(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.>(UInt128,UInt128)", { $0 > $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.>(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.>=(UInt128,UInt128)", { $0 >= $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.>=(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.Words.count(UInt128.Words)", { $0.count } as @Sendable (UInt128.Words) -> Int)
    } else {
        try обработать("Swift.UInt128.Words.count(UInt128.Words)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.Words.endIndex(UInt128.Words)", { $0.endIndex } as @Sendable (UInt128.Words) -> Int)
    } else {
        try обработать("Swift.UInt128.Words.endIndex(UInt128.Words)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.Words.index(UInt128.Words,after:Int)", { $0.index(after: $1) } as @Sendable (UInt128.Words, Int) -> Int)
    } else {
        try обработать("Swift.UInt128.Words.index(UInt128.Words,after:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.Words.index(UInt128.Words,before:Int)", { $0.index(before: $1) } as @Sendable (UInt128.Words, Int) -> Int)
    } else {
        try обработать("Swift.UInt128.Words.index(UInt128.Words,before:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.Words.isEmpty(UInt128.Words)", { $0.isEmpty } as @Sendable (UInt128.Words) -> Bool)
    } else {
        try обработать("Swift.UInt128.Words.isEmpty(UInt128.Words)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.Words.startIndex(UInt128.Words)", { $0.startIndex } as @Sendable (UInt128.Words) -> Int)
    } else {
        try обработать("Swift.UInt128.Words.startIndex(UInt128.Words)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.Words.subscript(UInt128.Words,Int)", { $0[$1] } as @Sendable (UInt128.Words, Int) -> UInt)
    } else {
        try обработать("Swift.UInt128.Words.subscript(UInt128.Words,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.Words.underestimatedCount(UInt128.Words)", { $0.underestimatedCount } as @Sendable (UInt128.Words) -> Int)
    } else {
        try обработать("Swift.UInt128.Words.underestimatedCount(UInt128.Words)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.^(UInt128,UInt128)", { $0 ^ $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.^(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.^=(UInt128,UInt128) mutating", { $0 ^= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.^=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.addingReportingOverflow(UInt128,UInt128)", { $0.addingReportingOverflow($1) } as @Sendable (UInt128, UInt128) -> (partialValue: UInt128, overflow: Bool))
    } else {
        try обработать("Swift.UInt128.addingReportingOverflow(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.advanced(UInt128,Int)", { $0.advanced(by: $1) } as @Sendable (UInt128, Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.advanced(UInt128,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.bigEndian(UInt128)", { $0.bigEndian } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.bigEndian(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.bitWidth()", { UInt128.bitWidth } as @Sendable () -> Int)
    } else {
        try обработать("Swift.UInt128.bitWidth()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.bitWidth(UInt128)", { $0.bitWidth } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.bitWidth(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.byteSwapped(UInt128)", { $0.byteSwapped } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.byteSwapped(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.customMirror(UInt128)", { $0.customMirror } as @MainActor @Sendable (UInt128) -> Mirror)
    } else {
        try обработать("Swift.UInt128.customMirror(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.description(UInt128)", { $0.description } as @Sendable (UInt128) -> String)
    } else {
        try обработать("Swift.UInt128.description(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.distance(UInt128,UInt128)", { $0.distance(to: $1) } as @Sendable (UInt128, UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.distance(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.dividedReportingOverflow(UInt128,UInt128)", { $0.dividedReportingOverflow(by: $1) } as @Sendable (UInt128, UInt128) -> (partialValue: UInt128, overflow: Bool))
    } else {
        try обработать("Swift.UInt128.dividedReportingOverflow(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.dividingFullWidth(UInt128,(high: UInt128, low: UInt128))", { guard $0 != 0 else { throw POSIXError(.EDOM) }; guard $1.high < $0 else { throw POSIXError(.ERANGE) }; return $0.dividingFullWidth($1) } as @MainActor @Sendable (UInt128, (high: UInt128, low: UInt128)) throws -> (quotient: UInt128, remainder: UInt128))
    } else {
        try обработать("Swift.UInt128.dividingFullWidth(UInt128,(high: UInt128, low: UInt128))") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.hashValue(UInt128)", { $0.hashValue } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.hashValue(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init()", { UInt128() } as @Sendable () -> UInt128)
    } else {
        try обработать("Swift.UInt128.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(String)", { UInt128($0) } as @Sendable (String) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(String,radix:Int)", { guard (2...36).contains($1) else { throw POSIXError(.EINVAL) }; return UInt128($0, radix: $1) } as @Sendable (String, Int) throws -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(String,radix:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(bigEndian:UInt128)", { UInt128(bigEndian: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(bigEndian:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(bitPattern:Int128)", { UInt128(bitPattern: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(bitPattern:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int)", { UInt128(clamping: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int128)", { UInt128(clamping: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int16)", { UInt128(clamping: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int32)", { UInt128(clamping: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int64)", { UInt128(clamping: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:Int8)", { UInt128(clamping: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt)", { UInt128(clamping: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt128)", { UInt128(clamping: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt16)", { UInt128(clamping: $0) } as @Sendable (UInt16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt32)", { UInt128(clamping: $0) } as @Sendable (UInt32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt64)", { UInt128(clamping: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(clamping:UInt8)", { UInt128(clamping: $0) } as @Sendable (UInt8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(clamping:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int)", { UInt128(exactly: $0) } as @Sendable (Int) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int128)", { UInt128(exactly: $0) } as @Sendable (Int128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int16)", { UInt128(exactly: $0) } as @Sendable (Int16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int32)", { UInt128(exactly: $0) } as @Sendable (Int32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int64)", { UInt128(exactly: $0) } as @Sendable (Int64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:Int8)", { UInt128(exactly: $0) } as @Sendable (Int8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt)", { UInt128(exactly: $0) } as @Sendable (UInt) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt128)", { UInt128(exactly: $0) } as @Sendable (UInt128) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt16)", { UInt128(exactly: $0) } as @Sendable (UInt16) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt32)", { UInt128(exactly: $0) } as @Sendable (UInt32) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt64)", { UInt128(exactly: $0) } as @Sendable (UInt64) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(exactly:UInt8)", { UInt128(exactly: $0) } as @Sendable (UInt8) -> UInt128?)
    } else {
        try обработать("Swift.UInt128.init(exactly:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(integerLiteral:UInt128)", { UInt128(integerLiteral: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(integerLiteral:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(littleEndian:UInt128)", { UInt128(littleEndian: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(littleEndian:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:Int8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (Int8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt128)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt16)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt16) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt32)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt32) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt64)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt64) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(truncatingIfNeeded:UInt8)", { UInt128(truncatingIfNeeded: $0) } as @Sendable (UInt8) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(truncatingIfNeeded:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.isMultiple(UInt128,UInt128)", { $0.isMultiple(of: $1) } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.isMultiple(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.isSigned()", { UInt128.isSigned } as @Sendable () -> Bool)
    } else {
        try обработать("Swift.UInt128.isSigned()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.leadingZeroBitCount(UInt128)", { $0.leadingZeroBitCount } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.leadingZeroBitCount(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.littleEndian(UInt128)", { $0.littleEndian } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.littleEndian(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.magnitude(UInt128)", { $0.magnitude } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.magnitude(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.max()", { UInt128.max } as @Sendable () -> UInt128)
    } else {
        try обработать("Swift.UInt128.max()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.min()", { UInt128.min } as @Sendable () -> UInt128)
    } else {
        try обработать("Swift.UInt128.min()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.multipliedFullWidth(UInt128,UInt128)", { $0.multipliedFullWidth(by: $1) } as @Sendable (UInt128, UInt128) -> (high: UInt128, low: UInt128))
    } else {
        try обработать("Swift.UInt128.multipliedFullWidth(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.multipliedReportingOverflow(UInt128,UInt128)", { $0.multipliedReportingOverflow(by: $1) } as @Sendable (UInt128, UInt128) -> (partialValue: UInt128, overflow: Bool))
    } else {
        try обработать("Swift.UInt128.multipliedReportingOverflow(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.nonzeroBitCount(UInt128)", { $0.nonzeroBitCount } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.nonzeroBitCount(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.quotientAndRemainder(UInt128,UInt128)", { guard $1 != 0 else { throw POSIXError(.EDOM) }; guard !$0.dividedReportingOverflow(by: $1).overflow else { throw POSIXError(.ERANGE) }; return $0.quotientAndRemainder(dividingBy: $1) } as @Sendable (UInt128, UInt128) throws -> (quotient: UInt128, remainder: UInt128))
    } else {
        try обработать("Swift.UInt128.quotientAndRemainder(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.remainderReportingOverflow(UInt128,UInt128)", { $0.remainderReportingOverflow(dividingBy: $1) } as @Sendable (UInt128, UInt128) -> (partialValue: UInt128, overflow: Bool))
    } else {
        try обработать("Swift.UInt128.remainderReportingOverflow(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.signum(UInt128)", { $0.signum() } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.signum(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.subtractingReportingOverflow(UInt128,UInt128)", { $0.subtractingReportingOverflow($1) } as @Sendable (UInt128, UInt128) -> (partialValue: UInt128, overflow: Bool))
    } else {
        try обработать("Swift.UInt128.subtractingReportingOverflow(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.trailingZeroBitCount(UInt128)", { $0.trailingZeroBitCount } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.trailingZeroBitCount(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.words(UInt128)", { $0.words } as @Sendable (UInt128) -> UInt128.Words)
    } else {
        try обработать("Swift.UInt128.words(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.zero()", { UInt128.zero } as @Sendable () -> UInt128)
    } else {
        try обработать("Swift.UInt128.zero()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.|(UInt128,UInt128)", { $0 | $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.|(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнитьИзменение(&память, "Swift.UInt128.|=(UInt128,UInt128) mutating", { $0 |= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
    } else {
        try обработать("Swift.UInt128.|=(UInt128,UInt128) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.~(UInt128)", { ~$0 } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.~(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:Int128)", { UInt16(clamping: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt16.init(clamping:UInt128)", { UInt16(clamping: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:Int128)", { UInt16(exactly: $0) } as @Sendable (Int128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt16.init(exactly:UInt128)", { UInt16(exactly: $0) } as @Sendable (UInt128) -> UInt16?)
    } else {
        try обработать("Swift.UInt16.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:Int128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt16.init(truncatingIfNeeded:UInt128)", { UInt16(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt16)
    } else {
        try обработать("Swift.UInt16.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:Int128)", { UInt32(clamping: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt32.init(clamping:UInt128)", { UInt32(clamping: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:Int128)", { UInt32(exactly: $0) } as @Sendable (Int128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt32.init(exactly:UInt128)", { UInt32(exactly: $0) } as @Sendable (UInt128) -> UInt32?)
    } else {
        try обработать("Swift.UInt32.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:Int128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt32.init(truncatingIfNeeded:UInt128)", { UInt32(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt32)
    } else {
        try обработать("Swift.UInt32.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:Int128)", { UInt64(clamping: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt64.init(clamping:UInt128)", { UInt64(clamping: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:Int128)", { UInt64(exactly: $0) } as @Sendable (Int128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt64.init(exactly:UInt128)", { UInt64(exactly: $0) } as @Sendable (UInt128) -> UInt64?)
    } else {
        try обработать("Swift.UInt64.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:Int128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt64.init(truncatingIfNeeded:UInt128)", { UInt64(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt64)
    } else {
        try обработать("Swift.UInt64.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:Int128)", { UInt8(clamping: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt8.init(clamping:UInt128)", { UInt8(clamping: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(clamping:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:Int128)", { UInt8(exactly: $0) } as @Sendable (Int128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt8.init(exactly:UInt128)", { UInt8(exactly: $0) } as @Sendable (UInt128) -> UInt8?)
    } else {
        try обработать("Swift.UInt8.init(exactly:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:Int128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (Int128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt8.init(truncatingIfNeeded:UInt128)", { UInt8(truncatingIfNeeded: $0) } as @Sendable (UInt128) -> UInt8)
    } else {
        try обработать("Swift.UInt8.init(truncatingIfNeeded:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
