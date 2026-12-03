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
    try выполнить(&память, "Swift.Int8.init()", { Int8() } as @Sendable () -> Int8)
    try выполнить(&память, "Swift.Int8.zero()", { Int8.zero } as @Sendable () -> Int8)
    try выполнить(&память, "Swift.Int8.min()", { Int8.min } as @Sendable () -> Int8)
    try выполнить(&память, "Swift.Int8.max()", { Int8.max } as @Sendable () -> Int8)
    try выполнить(&память, "Swift.Int8.bitWidth()", { Int8.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int8.isSigned()", { Int8.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.Int8.bitWidth(Int8)", { $0.bitWidth } as @Sendable (Int8) -> Int)
    try выполнить(&память, "Swift.Int8.leadingZeroBitCount(Int8)", { $0.leadingZeroBitCount } as @Sendable (Int8) -> Int)
    try выполнить(&память, "Swift.Int8.nonzeroBitCount(Int8)", { $0.nonzeroBitCount } as @Sendable (Int8) -> Int)
    try выполнить(&память, "Swift.Int8.trailingZeroBitCount(Int8)", { $0.trailingZeroBitCount } as @Sendable (Int8) -> Int)
    try выполнить(&память, "Swift.Int8.byteSwapped(Int8)", { $0.byteSwapped } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.bigEndian(Int8)", { $0.bigEndian } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.littleEndian(Int8)", { $0.littleEndian } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.init(bigEndian:Int8)", { Int8(bigEndian: $0) } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.init(littleEndian:Int8)", { Int8(littleEndian: $0) } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.init(integerLiteral:Int8)", { Int8(integerLiteral: $0) } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.init(bitPattern:UInt8)", { Int8(bitPattern: $0) } as @Sendable (UInt8) -> Int8)
    try выполнить(&память, "Swift.Int8.magnitude(Int8)", { $0.magnitude } as @Sendable (Int8) -> UInt8)
    try выполнить(&память, "Swift.Int8.signum(Int8)", { $0.signum() } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.isMultiple(Int8,Int8)", { $0.isMultiple(of: $1) } as @Sendable (Int8, Int8) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int8.advanced(Int8,Int)", { $0.advanced(by: $1) } as @Sendable (Int8, Int) -> Int8)
    } else {
        try обработать("Swift.Int8.advanced(Int8,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int8.distance(Int8,Int8)", { $0.distance(to: $1) } as @Sendable (Int8, Int8) -> Int)
    } else {
        try обработать("Swift.Int8.distance(Int8,Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int8.+(Int8)", { +$0 } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.~(Int8)", { ~$0 } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.-(Int8)", { -$0 } as @Sendable (Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.+(Int8,Int8)", { $0 + $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.-(Int8,Int8)", { $0 - $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.*(Int8,Int8)", { $0 * $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8./(Int8,Int8)", { $0 / $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.%(Int8,Int8)", { $0 % $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.&+(Int8,Int8)", { $0 &+ $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.&-(Int8,Int8)", { $0 &- $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.&*(Int8,Int8)", { $0 &* $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.&(Int8,Int8)", { $0 & $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.|(Int8,Int8)", { $0 | $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.^(Int8,Int8)", { $0 ^ $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.&<<(Int8,Int8)", { $0 &<< $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.&>>(Int8,Int8)", { $0 &>> $1 } as @Sendable (Int8, Int8) -> Int8)
    try выполнить(&память, "Swift.Int8.==(Int8,Int8)", { $0 == $1 } as @Sendable (Int8, Int8) -> Bool)
    try выполнить(&память, "Swift.Int8.!=(Int8,Int8)", { $0 != $1 } as @Sendable (Int8, Int8) -> Bool)
    try выполнить(&память, "Swift.Int8.<(Int8,Int8)", { $0 < $1 } as @Sendable (Int8, Int8) -> Bool)
    try выполнить(&память, "Swift.Int8.<=(Int8,Int8)", { $0 <= $1 } as @Sendable (Int8, Int8) -> Bool)
    try выполнить(&память, "Swift.Int8.>(Int8,Int8)", { $0 > $1 } as @Sendable (Int8, Int8) -> Bool)
    try выполнить(&память, "Swift.Int8.>=(Int8,Int8)", { $0 >= $1 } as @Sendable (Int8, Int8) -> Bool)
    try выполнить(&память, "Swift.UInt8.init()", { UInt8() } as @Sendable () -> UInt8)
    try выполнить(&память, "Swift.UInt8.zero()", { UInt8.zero } as @Sendable () -> UInt8)
    try выполнить(&память, "Swift.UInt8.min()", { UInt8.min } as @Sendable () -> UInt8)
    try выполнить(&память, "Swift.UInt8.max()", { UInt8.max } as @Sendable () -> UInt8)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.UInt8.bitWidth()", { UInt8.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.UInt8.isSigned()", { UInt8.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.UInt8.bitWidth(UInt8)", { $0.bitWidth } as @Sendable (UInt8) -> Int)
    try выполнить(&память, "Swift.UInt8.leadingZeroBitCount(UInt8)", { $0.leadingZeroBitCount } as @Sendable (UInt8) -> Int)
    try выполнить(&память, "Swift.UInt8.nonzeroBitCount(UInt8)", { $0.nonzeroBitCount } as @Sendable (UInt8) -> Int)
    try выполнить(&память, "Swift.UInt8.trailingZeroBitCount(UInt8)", { $0.trailingZeroBitCount } as @Sendable (UInt8) -> Int)
    try выполнить(&память, "Swift.UInt8.byteSwapped(UInt8)", { $0.byteSwapped } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.bigEndian(UInt8)", { $0.bigEndian } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.littleEndian(UInt8)", { $0.littleEndian } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.init(bigEndian:UInt8)", { UInt8(bigEndian: $0) } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.init(littleEndian:UInt8)", { UInt8(littleEndian: $0) } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.init(integerLiteral:UInt8)", { UInt8(integerLiteral: $0) } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.init(bitPattern:Int8)", { UInt8(bitPattern: $0) } as @Sendable (Int8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.magnitude(UInt8)", { $0.magnitude } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.signum(UInt8)", { $0.signum() } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.isMultiple(UInt8,UInt8)", { $0.isMultiple(of: $1) } as @Sendable (UInt8, UInt8) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt8.advanced(UInt8,Int)", { $0.advanced(by: $1) } as @Sendable (UInt8, Int) -> UInt8)
    } else {
        try обработать("Swift.UInt8.advanced(UInt8,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt8.distance(UInt8,UInt8)", { $0.distance(to: $1) } as @Sendable (UInt8, UInt8) -> Int)
    } else {
        try обработать("Swift.UInt8.distance(UInt8,UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.UInt8.+(UInt8)", { +$0 } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.~(UInt8)", { ~$0 } as @Sendable (UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.+(UInt8,UInt8)", { $0 + $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.-(UInt8,UInt8)", { $0 - $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.*(UInt8,UInt8)", { $0 * $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8./(UInt8,UInt8)", { $0 / $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.%(UInt8,UInt8)", { $0 % $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.&+(UInt8,UInt8)", { $0 &+ $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.&-(UInt8,UInt8)", { $0 &- $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.&*(UInt8,UInt8)", { $0 &* $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.&(UInt8,UInt8)", { $0 & $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.|(UInt8,UInt8)", { $0 | $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.^(UInt8,UInt8)", { $0 ^ $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.&<<(UInt8,UInt8)", { $0 &<< $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.&>>(UInt8,UInt8)", { $0 &>> $1 } as @Sendable (UInt8, UInt8) -> UInt8)
    try выполнить(&память, "Swift.UInt8.==(UInt8,UInt8)", { $0 == $1 } as @Sendable (UInt8, UInt8) -> Bool)
    try выполнить(&память, "Swift.UInt8.!=(UInt8,UInt8)", { $0 != $1 } as @Sendable (UInt8, UInt8) -> Bool)
    try выполнить(&память, "Swift.UInt8.<(UInt8,UInt8)", { $0 < $1 } as @Sendable (UInt8, UInt8) -> Bool)
    try выполнить(&память, "Swift.UInt8.<=(UInt8,UInt8)", { $0 <= $1 } as @Sendable (UInt8, UInt8) -> Bool)
    try выполнить(&память, "Swift.UInt8.>(UInt8,UInt8)", { $0 > $1 } as @Sendable (UInt8, UInt8) -> Bool)
    try выполнить(&память, "Swift.UInt8.>=(UInt8,UInt8)", { $0 >= $1 } as @Sendable (UInt8, UInt8) -> Bool)
    try выполнить(&память, "Swift.Int16.init()", { Int16() } as @Sendable () -> Int16)
    try выполнить(&память, "Swift.Int16.zero()", { Int16.zero } as @Sendable () -> Int16)
    try выполнить(&память, "Swift.Int16.min()", { Int16.min } as @Sendable () -> Int16)
    try выполнить(&память, "Swift.Int16.max()", { Int16.max } as @Sendable () -> Int16)
    try выполнить(&память, "Swift.Int16.bitWidth()", { Int16.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int16.isSigned()", { Int16.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.Int16.bitWidth(Int16)", { $0.bitWidth } as @Sendable (Int16) -> Int)
    try выполнить(&память, "Swift.Int16.leadingZeroBitCount(Int16)", { $0.leadingZeroBitCount } as @Sendable (Int16) -> Int)
    try выполнить(&память, "Swift.Int16.nonzeroBitCount(Int16)", { $0.nonzeroBitCount } as @Sendable (Int16) -> Int)
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int16.trailingZeroBitCount(Int16)", { $0.trailingZeroBitCount } as @Sendable (Int16) -> Int)
    try выполнить(&память, "Swift.Int16.byteSwapped(Int16)", { $0.byteSwapped } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.bigEndian(Int16)", { $0.bigEndian } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.littleEndian(Int16)", { $0.littleEndian } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.init(bigEndian:Int16)", { Int16(bigEndian: $0) } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.init(littleEndian:Int16)", { Int16(littleEndian: $0) } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.init(integerLiteral:Int16)", { Int16(integerLiteral: $0) } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.init(bitPattern:UInt16)", { Int16(bitPattern: $0) } as @Sendable (UInt16) -> Int16)
    try выполнить(&память, "Swift.Int16.magnitude(Int16)", { $0.magnitude } as @Sendable (Int16) -> UInt16)
    try выполнить(&память, "Swift.Int16.signum(Int16)", { $0.signum() } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.isMultiple(Int16,Int16)", { $0.isMultiple(of: $1) } as @Sendable (Int16, Int16) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int16.advanced(Int16,Int)", { $0.advanced(by: $1) } as @Sendable (Int16, Int) -> Int16)
    } else {
        try обработать("Swift.Int16.advanced(Int16,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int16.distance(Int16,Int16)", { $0.distance(to: $1) } as @Sendable (Int16, Int16) -> Int)
    } else {
        try обработать("Swift.Int16.distance(Int16,Int16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int16.+(Int16)", { +$0 } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.~(Int16)", { ~$0 } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.-(Int16)", { -$0 } as @Sendable (Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.+(Int16,Int16)", { $0 + $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.-(Int16,Int16)", { $0 - $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.*(Int16,Int16)", { $0 * $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16./(Int16,Int16)", { $0 / $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.%(Int16,Int16)", { $0 % $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.&+(Int16,Int16)", { $0 &+ $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.&-(Int16,Int16)", { $0 &- $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.&*(Int16,Int16)", { $0 &* $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.&(Int16,Int16)", { $0 & $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.|(Int16,Int16)", { $0 | $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.^(Int16,Int16)", { $0 ^ $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.&<<(Int16,Int16)", { $0 &<< $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.&>>(Int16,Int16)", { $0 &>> $1 } as @Sendable (Int16, Int16) -> Int16)
    try выполнить(&память, "Swift.Int16.==(Int16,Int16)", { $0 == $1 } as @Sendable (Int16, Int16) -> Bool)
    try выполнить(&память, "Swift.Int16.!=(Int16,Int16)", { $0 != $1 } as @Sendable (Int16, Int16) -> Bool)
    try выполнить(&память, "Swift.Int16.<(Int16,Int16)", { $0 < $1 } as @Sendable (Int16, Int16) -> Bool)
    try выполнить(&память, "Swift.Int16.<=(Int16,Int16)", { $0 <= $1 } as @Sendable (Int16, Int16) -> Bool)
    try выполнить(&память, "Swift.Int16.>(Int16,Int16)", { $0 > $1 } as @Sendable (Int16, Int16) -> Bool)
    try выполнить(&память, "Swift.Int16.>=(Int16,Int16)", { $0 >= $1 } as @Sendable (Int16, Int16) -> Bool)
    try выполнить(&память, "Swift.UInt16.init()", { UInt16() } as @Sendable () -> UInt16)
    try выполнить(&память, "Swift.UInt16.zero()", { UInt16.zero } as @Sendable () -> UInt16)
    try выполнить(&память, "Swift.UInt16.min()", { UInt16.min } as @Sendable () -> UInt16)
    try выполнить(&память, "Swift.UInt16.max()", { UInt16.max } as @Sendable () -> UInt16)
    try выполнить(&память, "Swift.UInt16.bitWidth()", { UInt16.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.UInt16.isSigned()", { UInt16.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.UInt16.bitWidth(UInt16)", { $0.bitWidth } as @Sendable (UInt16) -> Int)
    try выполнить(&память, "Swift.UInt16.leadingZeroBitCount(UInt16)", { $0.leadingZeroBitCount } as @Sendable (UInt16) -> Int)
    try выполнить(&память, "Swift.UInt16.nonzeroBitCount(UInt16)", { $0.nonzeroBitCount } as @Sendable (UInt16) -> Int)
    try выполнить(&память, "Swift.UInt16.trailingZeroBitCount(UInt16)", { $0.trailingZeroBitCount } as @Sendable (UInt16) -> Int)
    try выполнить(&память, "Swift.UInt16.byteSwapped(UInt16)", { $0.byteSwapped } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.bigEndian(UInt16)", { $0.bigEndian } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.littleEndian(UInt16)", { $0.littleEndian } as @Sendable (UInt16) -> UInt16)
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.UInt16.init(bigEndian:UInt16)", { UInt16(bigEndian: $0) } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.init(littleEndian:UInt16)", { UInt16(littleEndian: $0) } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.init(integerLiteral:UInt16)", { UInt16(integerLiteral: $0) } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.init(bitPattern:Int16)", { UInt16(bitPattern: $0) } as @Sendable (Int16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.magnitude(UInt16)", { $0.magnitude } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.signum(UInt16)", { $0.signum() } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.isMultiple(UInt16,UInt16)", { $0.isMultiple(of: $1) } as @Sendable (UInt16, UInt16) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt16.advanced(UInt16,Int)", { $0.advanced(by: $1) } as @Sendable (UInt16, Int) -> UInt16)
    } else {
        try обработать("Swift.UInt16.advanced(UInt16,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt16.distance(UInt16,UInt16)", { $0.distance(to: $1) } as @Sendable (UInt16, UInt16) -> Int)
    } else {
        try обработать("Swift.UInt16.distance(UInt16,UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.UInt16.+(UInt16)", { +$0 } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.~(UInt16)", { ~$0 } as @Sendable (UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.+(UInt16,UInt16)", { $0 + $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.-(UInt16,UInt16)", { $0 - $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.*(UInt16,UInt16)", { $0 * $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16./(UInt16,UInt16)", { $0 / $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.%(UInt16,UInt16)", { $0 % $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.&+(UInt16,UInt16)", { $0 &+ $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.&-(UInt16,UInt16)", { $0 &- $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.&*(UInt16,UInt16)", { $0 &* $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.&(UInt16,UInt16)", { $0 & $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.|(UInt16,UInt16)", { $0 | $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.^(UInt16,UInt16)", { $0 ^ $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.&<<(UInt16,UInt16)", { $0 &<< $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.&>>(UInt16,UInt16)", { $0 &>> $1 } as @Sendable (UInt16, UInt16) -> UInt16)
    try выполнить(&память, "Swift.UInt16.==(UInt16,UInt16)", { $0 == $1 } as @Sendable (UInt16, UInt16) -> Bool)
    try выполнить(&память, "Swift.UInt16.!=(UInt16,UInt16)", { $0 != $1 } as @Sendable (UInt16, UInt16) -> Bool)
    try выполнить(&память, "Swift.UInt16.<(UInt16,UInt16)", { $0 < $1 } as @Sendable (UInt16, UInt16) -> Bool)
    try выполнить(&память, "Swift.UInt16.<=(UInt16,UInt16)", { $0 <= $1 } as @Sendable (UInt16, UInt16) -> Bool)
    try выполнить(&память, "Swift.UInt16.>(UInt16,UInt16)", { $0 > $1 } as @Sendable (UInt16, UInt16) -> Bool)
    try выполнить(&память, "Swift.UInt16.>=(UInt16,UInt16)", { $0 >= $1 } as @Sendable (UInt16, UInt16) -> Bool)
    try выполнить(&память, "Swift.Int32.init()", { Int32() } as @Sendable () -> Int32)
    try выполнить(&память, "Swift.Int32.zero()", { Int32.zero } as @Sendable () -> Int32)
    try выполнить(&память, "Swift.Int32.min()", { Int32.min } as @Sendable () -> Int32)
    try выполнить(&память, "Swift.Int32.max()", { Int32.max } as @Sendable () -> Int32)
    try выполнить(&память, "Swift.Int32.bitWidth()", { Int32.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int32.isSigned()", { Int32.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.Int32.bitWidth(Int32)", { $0.bitWidth } as @Sendable (Int32) -> Int)
    try выполнить(&память, "Swift.Int32.leadingZeroBitCount(Int32)", { $0.leadingZeroBitCount } as @Sendable (Int32) -> Int)
    try выполнить(&память, "Swift.Int32.nonzeroBitCount(Int32)", { $0.nonzeroBitCount } as @Sendable (Int32) -> Int)
    try выполнить(&память, "Swift.Int32.trailingZeroBitCount(Int32)", { $0.trailingZeroBitCount } as @Sendable (Int32) -> Int)
    try выполнить(&память, "Swift.Int32.byteSwapped(Int32)", { $0.byteSwapped } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.bigEndian(Int32)", { $0.bigEndian } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.littleEndian(Int32)", { $0.littleEndian } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.init(bigEndian:Int32)", { Int32(bigEndian: $0) } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.init(littleEndian:Int32)", { Int32(littleEndian: $0) } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.init(integerLiteral:Int32)", { Int32(integerLiteral: $0) } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.init(bitPattern:UInt32)", { Int32(bitPattern: $0) } as @Sendable (UInt32) -> Int32)
    try выполнить(&память, "Swift.Int32.magnitude(Int32)", { $0.magnitude } as @Sendable (Int32) -> UInt32)
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int32.signum(Int32)", { $0.signum() } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.isMultiple(Int32,Int32)", { $0.isMultiple(of: $1) } as @Sendable (Int32, Int32) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int32.advanced(Int32,Int)", { $0.advanced(by: $1) } as @Sendable (Int32, Int) -> Int32)
    } else {
        try обработать("Swift.Int32.advanced(Int32,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int32.distance(Int32,Int32)", { $0.distance(to: $1) } as @Sendable (Int32, Int32) -> Int)
    } else {
        try обработать("Swift.Int32.distance(Int32,Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int32.+(Int32)", { +$0 } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.~(Int32)", { ~$0 } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.-(Int32)", { -$0 } as @Sendable (Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.+(Int32,Int32)", { $0 + $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.-(Int32,Int32)", { $0 - $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.*(Int32,Int32)", { $0 * $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32./(Int32,Int32)", { $0 / $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.%(Int32,Int32)", { $0 % $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.&+(Int32,Int32)", { $0 &+ $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.&-(Int32,Int32)", { $0 &- $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.&*(Int32,Int32)", { $0 &* $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.&(Int32,Int32)", { $0 & $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.|(Int32,Int32)", { $0 | $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.^(Int32,Int32)", { $0 ^ $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.&<<(Int32,Int32)", { $0 &<< $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.&>>(Int32,Int32)", { $0 &>> $1 } as @Sendable (Int32, Int32) -> Int32)
    try выполнить(&память, "Swift.Int32.==(Int32,Int32)", { $0 == $1 } as @Sendable (Int32, Int32) -> Bool)
    try выполнить(&память, "Swift.Int32.!=(Int32,Int32)", { $0 != $1 } as @Sendable (Int32, Int32) -> Bool)
    try выполнить(&память, "Swift.Int32.<(Int32,Int32)", { $0 < $1 } as @Sendable (Int32, Int32) -> Bool)
    try выполнить(&память, "Swift.Int32.<=(Int32,Int32)", { $0 <= $1 } as @Sendable (Int32, Int32) -> Bool)
    try выполнить(&память, "Swift.Int32.>(Int32,Int32)", { $0 > $1 } as @Sendable (Int32, Int32) -> Bool)
    try выполнить(&память, "Swift.Int32.>=(Int32,Int32)", { $0 >= $1 } as @Sendable (Int32, Int32) -> Bool)
    try выполнить(&память, "Swift.UInt32.init()", { UInt32() } as @Sendable () -> UInt32)
    try выполнить(&память, "Swift.UInt32.zero()", { UInt32.zero } as @Sendable () -> UInt32)
    try выполнить(&память, "Swift.UInt32.min()", { UInt32.min } as @Sendable () -> UInt32)
    try выполнить(&память, "Swift.UInt32.max()", { UInt32.max } as @Sendable () -> UInt32)
    try выполнить(&память, "Swift.UInt32.bitWidth()", { UInt32.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.UInt32.isSigned()", { UInt32.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.UInt32.bitWidth(UInt32)", { $0.bitWidth } as @Sendable (UInt32) -> Int)
    try выполнить(&память, "Swift.UInt32.leadingZeroBitCount(UInt32)", { $0.leadingZeroBitCount } as @Sendable (UInt32) -> Int)
    try выполнить(&память, "Swift.UInt32.nonzeroBitCount(UInt32)", { $0.nonzeroBitCount } as @Sendable (UInt32) -> Int)
    try выполнить(&память, "Swift.UInt32.trailingZeroBitCount(UInt32)", { $0.trailingZeroBitCount } as @Sendable (UInt32) -> Int)
    try выполнить(&память, "Swift.UInt32.byteSwapped(UInt32)", { $0.byteSwapped } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.bigEndian(UInt32)", { $0.bigEndian } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.littleEndian(UInt32)", { $0.littleEndian } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.init(bigEndian:UInt32)", { UInt32(bigEndian: $0) } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.init(littleEndian:UInt32)", { UInt32(littleEndian: $0) } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.init(integerLiteral:UInt32)", { UInt32(integerLiteral: $0) } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.init(bitPattern:Int32)", { UInt32(bitPattern: $0) } as @Sendable (Int32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.magnitude(UInt32)", { $0.magnitude } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.signum(UInt32)", { $0.signum() } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.isMultiple(UInt32,UInt32)", { $0.isMultiple(of: $1) } as @Sendable (UInt32, UInt32) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt32.advanced(UInt32,Int)", { $0.advanced(by: $1) } as @Sendable (UInt32, Int) -> UInt32)
    } else {
        try обработать("Swift.UInt32.advanced(UInt32,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt32.distance(UInt32,UInt32)", { $0.distance(to: $1) } as @Sendable (UInt32, UInt32) -> Int)
    } else {
        try обработать("Swift.UInt32.distance(UInt32,UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.UInt32.+(UInt32)", { +$0 } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.~(UInt32)", { ~$0 } as @Sendable (UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.+(UInt32,UInt32)", { $0 + $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.-(UInt32,UInt32)", { $0 - $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.*(UInt32,UInt32)", { $0 * $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32./(UInt32,UInt32)", { $0 / $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.%(UInt32,UInt32)", { $0 % $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.&+(UInt32,UInt32)", { $0 &+ $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.&-(UInt32,UInt32)", { $0 &- $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.&*(UInt32,UInt32)", { $0 &* $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.&(UInt32,UInt32)", { $0 & $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.|(UInt32,UInt32)", { $0 | $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.^(UInt32,UInt32)", { $0 ^ $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.&<<(UInt32,UInt32)", { $0 &<< $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.&>>(UInt32,UInt32)", { $0 &>> $1 } as @Sendable (UInt32, UInt32) -> UInt32)
    try выполнить(&память, "Swift.UInt32.==(UInt32,UInt32)", { $0 == $1 } as @Sendable (UInt32, UInt32) -> Bool)
    try выполнить(&память, "Swift.UInt32.!=(UInt32,UInt32)", { $0 != $1 } as @Sendable (UInt32, UInt32) -> Bool)
    try выполнить(&память, "Swift.UInt32.<(UInt32,UInt32)", { $0 < $1 } as @Sendable (UInt32, UInt32) -> Bool)
    try выполнить(&память, "Swift.UInt32.<=(UInt32,UInt32)", { $0 <= $1 } as @Sendable (UInt32, UInt32) -> Bool)
    try выполнить(&память, "Swift.UInt32.>(UInt32,UInt32)", { $0 > $1 } as @Sendable (UInt32, UInt32) -> Bool)
    try выполнить(&память, "Swift.UInt32.>=(UInt32,UInt32)", { $0 >= $1 } as @Sendable (UInt32, UInt32) -> Bool)
    try выполнить(&память, "Swift.Int.init()", { Int() } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int.zero()", { Int.zero } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int.min()", { Int.min } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int.max()", { Int.max } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int.bitWidth()", { Int.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int.isSigned()", { Int.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.Int.bitWidth(Int)", { $0.bitWidth } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.leadingZeroBitCount(Int)", { $0.leadingZeroBitCount } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.nonzeroBitCount(Int)", { $0.nonzeroBitCount } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.trailingZeroBitCount(Int)", { $0.trailingZeroBitCount } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.byteSwapped(Int)", { $0.byteSwapped } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.bigEndian(Int)", { $0.bigEndian } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.littleEndian(Int)", { $0.littleEndian } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.init(bigEndian:Int)", { Int(bigEndian: $0) } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.init(littleEndian:Int)", { Int(littleEndian: $0) } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.init(integerLiteral:Int)", { Int(integerLiteral: $0) } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.init(bitPattern:UInt)", { Int(bitPattern: $0) } as @Sendable (UInt) -> Int)
    try выполнить(&память, "Swift.Int.magnitude(Int)", { $0.magnitude } as @Sendable (Int) -> UInt)
    try выполнить(&память, "Swift.Int.signum(Int)", { $0.signum() } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.isMultiple(Int,Int)", { $0.isMultiple(of: $1) } as @Sendable (Int, Int) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int.advanced(Int,Int)", { $0.advanced(by: $1) } as @Sendable (Int, Int) -> Int)
    } else {
        try обработать("Swift.Int.advanced(Int,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int.distance(Int,Int)", { $0.distance(to: $1) } as @Sendable (Int, Int) -> Int)
    } else {
        try обработать("Swift.Int.distance(Int,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.+(Int)", { +$0 } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.~(Int)", { ~$0 } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.-(Int)", { -$0 } as @Sendable (Int) -> Int)
    try выполнить(&память, "Swift.Int.+(Int,Int)", { $0 + $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.-(Int,Int)", { $0 - $1 } as @Sendable (Int, Int) -> Int)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int.*(Int,Int)", { $0 * $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int./(Int,Int)", { $0 / $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.%(Int,Int)", { $0 % $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.&+(Int,Int)", { $0 &+ $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.&-(Int,Int)", { $0 &- $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.&*(Int,Int)", { $0 &* $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.&(Int,Int)", { $0 & $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.|(Int,Int)", { $0 | $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.^(Int,Int)", { $0 ^ $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.&<<(Int,Int)", { $0 &<< $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.&>>(Int,Int)", { $0 &>> $1 } as @Sendable (Int, Int) -> Int)
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try выполнить(&память, "Swift.Int.!=(Int,Int)", { $0 != $1 } as @Sendable (Int, Int) -> Bool)
    try выполнить(&память, "Swift.Int.<(Int,Int)", { $0 < $1 } as @Sendable (Int, Int) -> Bool)
    try выполнить(&память, "Swift.Int.<=(Int,Int)", { $0 <= $1 } as @Sendable (Int, Int) -> Bool)
    try выполнить(&память, "Swift.Int.>(Int,Int)", { $0 > $1 } as @Sendable (Int, Int) -> Bool)
    try выполнить(&память, "Swift.Int.>=(Int,Int)", { $0 >= $1 } as @Sendable (Int, Int) -> Bool)
    try выполнить(&память, "Swift.UInt.init()", { UInt() } as @Sendable () -> UInt)
    try выполнить(&память, "Swift.UInt.zero()", { UInt.zero } as @Sendable () -> UInt)
    try выполнить(&память, "Swift.UInt.min()", { UInt.min } as @Sendable () -> UInt)
    try выполнить(&память, "Swift.UInt.max()", { UInt.max } as @Sendable () -> UInt)
    try выполнить(&память, "Swift.UInt.bitWidth()", { UInt.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.UInt.isSigned()", { UInt.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.UInt.bitWidth(UInt)", { $0.bitWidth } as @Sendable (UInt) -> Int)
    try выполнить(&память, "Swift.UInt.leadingZeroBitCount(UInt)", { $0.leadingZeroBitCount } as @Sendable (UInt) -> Int)
    try выполнить(&память, "Swift.UInt.nonzeroBitCount(UInt)", { $0.nonzeroBitCount } as @Sendable (UInt) -> Int)
    try выполнить(&память, "Swift.UInt.trailingZeroBitCount(UInt)", { $0.trailingZeroBitCount } as @Sendable (UInt) -> Int)
    try выполнить(&память, "Swift.UInt.byteSwapped(UInt)", { $0.byteSwapped } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.bigEndian(UInt)", { $0.bigEndian } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.littleEndian(UInt)", { $0.littleEndian } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.init(bigEndian:UInt)", { UInt(bigEndian: $0) } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.init(littleEndian:UInt)", { UInt(littleEndian: $0) } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.init(integerLiteral:UInt)", { UInt(integerLiteral: $0) } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.init(bitPattern:Int)", { UInt(bitPattern: $0) } as @Sendable (Int) -> UInt)
    try выполнить(&память, "Swift.UInt.magnitude(UInt)", { $0.magnitude } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.signum(UInt)", { $0.signum() } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.isMultiple(UInt,UInt)", { $0.isMultiple(of: $1) } as @Sendable (UInt, UInt) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt.advanced(UInt,Int)", { $0.advanced(by: $1) } as @Sendable (UInt, Int) -> UInt)
    } else {
        try обработать("Swift.UInt.advanced(UInt,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt.distance(UInt,UInt)", { $0.distance(to: $1) } as @Sendable (UInt, UInt) -> Int)
    } else {
        try обработать("Swift.UInt.distance(UInt,UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.UInt.+(UInt)", { +$0 } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.~(UInt)", { ~$0 } as @Sendable (UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.+(UInt,UInt)", { $0 + $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.-(UInt,UInt)", { $0 - $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.*(UInt,UInt)", { $0 * $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt./(UInt,UInt)", { $0 / $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.%(UInt,UInt)", { $0 % $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.&+(UInt,UInt)", { $0 &+ $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.&-(UInt,UInt)", { $0 &- $1 } as @Sendable (UInt, UInt) -> UInt)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.UInt.&*(UInt,UInt)", { $0 &* $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.&(UInt,UInt)", { $0 & $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.|(UInt,UInt)", { $0 | $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.^(UInt,UInt)", { $0 ^ $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.&<<(UInt,UInt)", { $0 &<< $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.&>>(UInt,UInt)", { $0 &>> $1 } as @Sendable (UInt, UInt) -> UInt)
    try выполнить(&память, "Swift.UInt.==(UInt,UInt)", { $0 == $1 } as @Sendable (UInt, UInt) -> Bool)
    try выполнить(&память, "Swift.UInt.!=(UInt,UInt)", { $0 != $1 } as @Sendable (UInt, UInt) -> Bool)
    try выполнить(&память, "Swift.UInt.<(UInt,UInt)", { $0 < $1 } as @Sendable (UInt, UInt) -> Bool)
    try выполнить(&память, "Swift.UInt.<=(UInt,UInt)", { $0 <= $1 } as @Sendable (UInt, UInt) -> Bool)
    try выполнить(&память, "Swift.UInt.>(UInt,UInt)", { $0 > $1 } as @Sendable (UInt, UInt) -> Bool)
    try выполнить(&память, "Swift.UInt.>=(UInt,UInt)", { $0 >= $1 } as @Sendable (UInt, UInt) -> Bool)
    try выполнить(&память, "Swift.Int64.init()", { Int64() } as @Sendable () -> Int64)
    try выполнить(&память, "Swift.Int64.zero()", { Int64.zero } as @Sendable () -> Int64)
    try выполнить(&память, "Swift.Int64.min()", { Int64.min } as @Sendable () -> Int64)
    try выполнить(&память, "Swift.Int64.max()", { Int64.max } as @Sendable () -> Int64)
    try выполнить(&память, "Swift.Int64.bitWidth()", { Int64.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.Int64.isSigned()", { Int64.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.Int64.bitWidth(Int64)", { $0.bitWidth } as @Sendable (Int64) -> Int)
    try выполнить(&память, "Swift.Int64.leadingZeroBitCount(Int64)", { $0.leadingZeroBitCount } as @Sendable (Int64) -> Int)
    try выполнить(&память, "Swift.Int64.nonzeroBitCount(Int64)", { $0.nonzeroBitCount } as @Sendable (Int64) -> Int)
    try выполнить(&память, "Swift.Int64.trailingZeroBitCount(Int64)", { $0.trailingZeroBitCount } as @Sendable (Int64) -> Int)
    try выполнить(&память, "Swift.Int64.byteSwapped(Int64)", { $0.byteSwapped } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.bigEndian(Int64)", { $0.bigEndian } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.littleEndian(Int64)", { $0.littleEndian } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.init(bigEndian:Int64)", { Int64(bigEndian: $0) } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.init(littleEndian:Int64)", { Int64(littleEndian: $0) } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.init(integerLiteral:Int64)", { Int64(integerLiteral: $0) } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.init(bitPattern:UInt64)", { Int64(bitPattern: $0) } as @Sendable (UInt64) -> Int64)
    try выполнить(&память, "Swift.Int64.magnitude(Int64)", { $0.magnitude } as @Sendable (Int64) -> UInt64)
    try выполнить(&память, "Swift.Int64.signum(Int64)", { $0.signum() } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.isMultiple(Int64,Int64)", { $0.isMultiple(of: $1) } as @Sendable (Int64, Int64) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int64.advanced(Int64,Int)", { $0.advanced(by: $1) } as @Sendable (Int64, Int) -> Int64)
    } else {
        try обработать("Swift.Int64.advanced(Int64,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Int64.distance(Int64,Int64)", { $0.distance(to: $1) } as @Sendable (Int64, Int64) -> Int)
    } else {
        try обработать("Swift.Int64.distance(Int64,Int64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int64.+(Int64)", { +$0 } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.~(Int64)", { ~$0 } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.-(Int64)", { -$0 } as @Sendable (Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.+(Int64,Int64)", { $0 + $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.-(Int64,Int64)", { $0 - $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.*(Int64,Int64)", { $0 * $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64./(Int64,Int64)", { $0 / $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.%(Int64,Int64)", { $0 % $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.&+(Int64,Int64)", { $0 &+ $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.&-(Int64,Int64)", { $0 &- $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.&*(Int64,Int64)", { $0 &* $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.&(Int64,Int64)", { $0 & $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.|(Int64,Int64)", { $0 | $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.^(Int64,Int64)", { $0 ^ $1 } as @Sendable (Int64, Int64) -> Int64)
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int64.&<<(Int64,Int64)", { $0 &<< $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.&>>(Int64,Int64)", { $0 &>> $1 } as @Sendable (Int64, Int64) -> Int64)
    try выполнить(&память, "Swift.Int64.==(Int64,Int64)", { $0 == $1 } as @Sendable (Int64, Int64) -> Bool)
    try выполнить(&память, "Swift.Int64.!=(Int64,Int64)", { $0 != $1 } as @Sendable (Int64, Int64) -> Bool)
    try выполнить(&память, "Swift.Int64.<(Int64,Int64)", { $0 < $1 } as @Sendable (Int64, Int64) -> Bool)
    try выполнить(&память, "Swift.Int64.<=(Int64,Int64)", { $0 <= $1 } as @Sendable (Int64, Int64) -> Bool)
    try выполнить(&память, "Swift.Int64.>(Int64,Int64)", { $0 > $1 } as @Sendable (Int64, Int64) -> Bool)
    try выполнить(&память, "Swift.Int64.>=(Int64,Int64)", { $0 >= $1 } as @Sendable (Int64, Int64) -> Bool)
    try выполнить(&память, "Swift.UInt64.init()", { UInt64() } as @Sendable () -> UInt64)
    try выполнить(&память, "Swift.UInt64.zero()", { UInt64.zero } as @Sendable () -> UInt64)
    try выполнить(&память, "Swift.UInt64.min()", { UInt64.min } as @Sendable () -> UInt64)
    try выполнить(&память, "Swift.UInt64.max()", { UInt64.max } as @Sendable () -> UInt64)
    try выполнить(&память, "Swift.UInt64.bitWidth()", { UInt64.bitWidth } as @Sendable () -> Int)
    try выполнить(&память, "Swift.UInt64.isSigned()", { UInt64.isSigned } as @Sendable () -> Bool)
    try выполнить(&память, "Swift.UInt64.bitWidth(UInt64)", { $0.bitWidth } as @Sendable (UInt64) -> Int)
    try выполнить(&память, "Swift.UInt64.leadingZeroBitCount(UInt64)", { $0.leadingZeroBitCount } as @Sendable (UInt64) -> Int)
    try выполнить(&память, "Swift.UInt64.nonzeroBitCount(UInt64)", { $0.nonzeroBitCount } as @Sendable (UInt64) -> Int)
    try выполнить(&память, "Swift.UInt64.trailingZeroBitCount(UInt64)", { $0.trailingZeroBitCount } as @Sendable (UInt64) -> Int)
    try выполнить(&память, "Swift.UInt64.byteSwapped(UInt64)", { $0.byteSwapped } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.bigEndian(UInt64)", { $0.bigEndian } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.littleEndian(UInt64)", { $0.littleEndian } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.init(bigEndian:UInt64)", { UInt64(bigEndian: $0) } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.init(littleEndian:UInt64)", { UInt64(littleEndian: $0) } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.init(integerLiteral:UInt64)", { UInt64(integerLiteral: $0) } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.init(bitPattern:Int64)", { UInt64(bitPattern: $0) } as @Sendable (Int64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.magnitude(UInt64)", { $0.magnitude } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.signum(UInt64)", { $0.signum() } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.isMultiple(UInt64,UInt64)", { $0.isMultiple(of: $1) } as @Sendable (UInt64, UInt64) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt64.advanced(UInt64,Int)", { $0.advanced(by: $1) } as @Sendable (UInt64, Int) -> UInt64)
    } else {
        try обработать("Swift.UInt64.advanced(UInt64,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.UInt64.distance(UInt64,UInt64)", { $0.distance(to: $1) } as @Sendable (UInt64, UInt64) -> Int)
    } else {
        try обработать("Swift.UInt64.distance(UInt64,UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.UInt64.+(UInt64)", { +$0 } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.~(UInt64)", { ~$0 } as @Sendable (UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.+(UInt64,UInt64)", { $0 + $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.-(UInt64,UInt64)", { $0 - $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.*(UInt64,UInt64)", { $0 * $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64./(UInt64,UInt64)", { $0 / $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.%(UInt64,UInt64)", { $0 % $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.&+(UInt64,UInt64)", { $0 &+ $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.&-(UInt64,UInt64)", { $0 &- $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.&*(UInt64,UInt64)", { $0 &* $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.&(UInt64,UInt64)", { $0 & $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.|(UInt64,UInt64)", { $0 | $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.^(UInt64,UInt64)", { $0 ^ $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.&<<(UInt64,UInt64)", { $0 &<< $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.&>>(UInt64,UInt64)", { $0 &>> $1 } as @Sendable (UInt64, UInt64) -> UInt64)
    try выполнить(&память, "Swift.UInt64.==(UInt64,UInt64)", { $0 == $1 } as @Sendable (UInt64, UInt64) -> Bool)
    try выполнить(&память, "Swift.UInt64.!=(UInt64,UInt64)", { $0 != $1 } as @Sendable (UInt64, UInt64) -> Bool)
    try выполнить(&память, "Swift.UInt64.<(UInt64,UInt64)", { $0 < $1 } as @Sendable (UInt64, UInt64) -> Bool)
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.UInt64.<=(UInt64,UInt64)", { $0 <= $1 } as @Sendable (UInt64, UInt64) -> Bool)
    try выполнить(&память, "Swift.UInt64.>(UInt64,UInt64)", { $0 > $1 } as @Sendable (UInt64, UInt64) -> Bool)
    try выполнить(&память, "Swift.UInt64.>=(UInt64,UInt64)", { $0 >= $1 } as @Sendable (UInt64, UInt64) -> Bool)
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init()", { Int128() } as @Sendable () -> Int128)
    } else {
        try обработать("Swift.Int128.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.zero()", { Int128.zero } as @Sendable () -> Int128)
    } else {
        try обработать("Swift.Int128.zero()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.min()", { Int128.min } as @Sendable () -> Int128)
    } else {
        try обработать("Swift.Int128.min()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.max()", { Int128.max } as @Sendable () -> Int128)
    } else {
        try обработать("Swift.Int128.max()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.bitWidth()", { Int128.bitWidth } as @Sendable () -> Int)
    } else {
        try обработать("Swift.Int128.bitWidth()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.isSigned()", { Int128.isSigned } as @Sendable () -> Bool)
    } else {
        try обработать("Swift.Int128.isSigned()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.bitWidth(Int128)", { $0.bitWidth } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.bitWidth(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.leadingZeroBitCount(Int128)", { $0.leadingZeroBitCount } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.leadingZeroBitCount(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.nonzeroBitCount(Int128)", { $0.nonzeroBitCount } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.nonzeroBitCount(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.trailingZeroBitCount(Int128)", { $0.trailingZeroBitCount } as @Sendable (Int128) -> Int)
    } else {
        try обработать("Swift.Int128.trailingZeroBitCount(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.byteSwapped(Int128)", { $0.byteSwapped } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.byteSwapped(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.bigEndian(Int128)", { $0.bigEndian } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.bigEndian(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.littleEndian(Int128)", { $0.littleEndian } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.littleEndian(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(bigEndian:Int128)", { Int128(bigEndian: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(bigEndian:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(littleEndian:Int128)", { Int128(littleEndian: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(littleEndian:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(integerLiteral:Int128)", { Int128(integerLiteral: $0) } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(integerLiteral:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.init(bitPattern:UInt128)", { Int128(bitPattern: $0) } as @Sendable (UInt128) -> Int128)
    } else {
        try обработать("Swift.Int128.init(bitPattern:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.magnitude(Int128)", { $0.magnitude } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.Int128.magnitude(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.signum(Int128)", { $0.signum() } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.signum(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.isMultiple(Int128,Int128)", { $0.isMultiple(of: $1) } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.isMultiple(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.advanced(Int128,Int)", { $0.advanced(by: $1) } as @Sendable (Int128, Int) -> Int128)
    } else {
        try обработать("Swift.Int128.advanced(Int128,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.distance(Int128,Int128)", { $0.distance(to: $1) } as @Sendable (Int128, Int128) -> Int)
    } else {
        try обработать("Swift.Int128.distance(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.+(Int128)", { +$0 } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.+(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.~(Int128)", { ~$0 } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.~(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.-(Int128)", { -$0 } as @Sendable (Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.-(Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.+(Int128,Int128)", { $0 + $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.+(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.-(Int128,Int128)", { $0 - $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.-(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.*(Int128,Int128)", { $0 * $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.*(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128./(Int128,Int128)", { $0 / $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128./(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.%(Int128,Int128)", { $0 % $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.%(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&+(Int128,Int128)", { $0 &+ $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&+(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&-(Int128,Int128)", { $0 &- $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&-(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&*(Int128,Int128)", { $0 &* $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&*(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&(Int128,Int128)", { $0 & $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.|(Int128,Int128)", { $0 | $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.|(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.^(Int128,Int128)", { $0 ^ $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.^(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&<<(Int128,Int128)", { $0 &<< $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&<<(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.&>>(Int128,Int128)", { $0 &>> $1 } as @Sendable (Int128, Int128) -> Int128)
    } else {
        try обработать("Swift.Int128.&>>(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.==(Int128,Int128)", { $0 == $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.==(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.!=(Int128,Int128)", { $0 != $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.!=(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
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
        try выполнить(&память, "Swift.Int128.>(Int128,Int128)", { $0 > $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.>(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.Int128.>=(Int128,Int128)", { $0 >= $1 } as @Sendable (Int128, Int128) -> Bool)
    } else {
        try обработать("Swift.Int128.>=(Int128,Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init()", { UInt128() } as @Sendable () -> UInt128)
    } else {
        try обработать("Swift.UInt128.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.zero()", { UInt128.zero } as @Sendable () -> UInt128)
    } else {
        try обработать("Swift.UInt128.zero()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.min()", { UInt128.min } as @Sendable () -> UInt128)
    } else {
        try обработать("Swift.UInt128.min()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.max()", { UInt128.max } as @Sendable () -> UInt128)
    } else {
        try обработать("Swift.UInt128.max()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.bitWidth()", { UInt128.bitWidth } as @Sendable () -> Int)
    } else {
        try обработать("Swift.UInt128.bitWidth()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.isSigned()", { UInt128.isSigned } as @Sendable () -> Bool)
    } else {
        try обработать("Swift.UInt128.isSigned()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.bitWidth(UInt128)", { $0.bitWidth } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.bitWidth(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.leadingZeroBitCount(UInt128)", { $0.leadingZeroBitCount } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.leadingZeroBitCount(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.nonzeroBitCount(UInt128)", { $0.nonzeroBitCount } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.nonzeroBitCount(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.trailingZeroBitCount(UInt128)", { $0.trailingZeroBitCount } as @Sendable (UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.trailingZeroBitCount(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.byteSwapped(UInt128)", { $0.byteSwapped } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.byteSwapped(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.bigEndian(UInt128)", { $0.bigEndian } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.bigEndian(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.littleEndian(UInt128)", { $0.littleEndian } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.littleEndian(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(bigEndian:UInt128)", { UInt128(bigEndian: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(bigEndian:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(littleEndian:UInt128)", { UInt128(littleEndian: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(littleEndian:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(integerLiteral:UInt128)", { UInt128(integerLiteral: $0) } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(integerLiteral:UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.init(bitPattern:Int128)", { UInt128(bitPattern: $0) } as @Sendable (Int128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.init(bitPattern:Int128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.magnitude(UInt128)", { $0.magnitude } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.magnitude(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.signum(UInt128)", { $0.signum() } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.signum(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.isMultiple(UInt128,UInt128)", { $0.isMultiple(of: $1) } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.isMultiple(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.advanced(UInt128,Int)", { $0.advanced(by: $1) } as @Sendable (UInt128, Int) -> UInt128)
    } else {
        try обработать("Swift.UInt128.advanced(UInt128,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.distance(UInt128,UInt128)", { $0.distance(to: $1) } as @Sendable (UInt128, UInt128) -> Int)
    } else {
        try обработать("Swift.UInt128.distance(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.+(UInt128)", { +$0 } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.+(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.~(UInt128)", { ~$0 } as @Sendable (UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.~(UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.+(UInt128,UInt128)", { $0 + $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.+(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.-(UInt128,UInt128)", { $0 - $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.-(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.*(UInt128,UInt128)", { $0 * $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.*(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128./(UInt128,UInt128)", { $0 / $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128./(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.%(UInt128,UInt128)", { $0 % $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.%(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&+(UInt128,UInt128)", { $0 &+ $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&+(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&-(UInt128,UInt128)", { $0 &- $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&-(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&*(UInt128,UInt128)", { $0 &* $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&*(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&(UInt128,UInt128)", { $0 & $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.|(UInt128,UInt128)", { $0 | $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.|(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.^(UInt128,UInt128)", { $0 ^ $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.^(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&<<(UInt128,UInt128)", { $0 &<< $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&<<(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.&>>(UInt128,UInt128)", { $0 &>> $1 } as @Sendable (UInt128, UInt128) -> UInt128)
    } else {
        try обработать("Swift.UInt128.&>>(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.==(UInt128,UInt128)", { $0 == $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.==(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.!=(UInt128,UInt128)", { $0 != $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.!=(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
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
        try выполнить(&память, "Swift.UInt128.>(UInt128,UInt128)", { $0 > $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.>(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        try выполнить(&память, "Swift.UInt128.>=(UInt128,UInt128)", { $0 >= $1 } as @Sendable (UInt128, UInt128) -> Bool)
    } else {
        try обработать("Swift.UInt128.>=(UInt128,UInt128)") { _ in throw ПамятьAPI.Отказ.имя }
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
