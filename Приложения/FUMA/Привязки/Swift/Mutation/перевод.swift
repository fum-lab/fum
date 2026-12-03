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
    try выполнить(&память, "Swift.Dictionary.init<[String:Int]>()", { [String:Int]() } as @MainActor @Sendable () throws -> [String:Int])
    try выполнить(&память, "FUMA.Text.value(String)", { $0 } as @MainActor @Sendable (String) throws -> String)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int], Int, String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int], Int, String) throws -> Int?)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int],String)", { $0[$1] } as @MainActor @Sendable ([String:Int], String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int],String,Int?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int], String, Int?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int],String)", { $0[$1] } as @MainActor @Sendable ([String:Int], String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int], Int, String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int], Int, String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int], Int, String) throws -> Int?)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int],String)", { $0[$1] } as @MainActor @Sendable ([String:Int], String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int], Int, String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int],String,Int?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int], String, Int?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int],String)", { $0[$1] } as @MainActor @Sendable ([String:Int], String) throws -> Int?)
    try выполнить(&память, "FUMA.Function.or()", { return { a, b in a || b } } as @MainActor @Sendable () throws -> (@Sendable (Bool, Bool) throws -> Bool))
    try выполнить(&память, "FUMA.Function.concat<[Bool]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([Bool], [Bool]) throws -> [Bool]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:Bool]>()", { [Int:Bool]() } as @MainActor @Sendable () throws -> [Int:Bool])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Bool],Int,default:Bool)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:Bool], Int, Bool) throws -> Bool)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Bool],Int,Bool?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Bool], Int, Bool?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:Bool],Bool,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:Bool], Bool, Int) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:Bool],[Int:Bool],uniquingKeysWith:(Bool,Bool)->Bool) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:Bool], [Int:Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Bool],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Bool], Int) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Bool],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Bool], Int) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Bool],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Bool], Int) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Bool],Int,Bool?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Bool], Int, Bool?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Bool],Int,Bool?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Bool], Int, Bool?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Bool],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Bool], Int) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:Bool],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:Bool], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Bool],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Bool], Int) throws -> Bool?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[Bool]]>()", { [Int:[Bool]]() } as @MainActor @Sendable () throws -> [Int:[Bool]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Bool]],Int,default:[Bool])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[Bool]], Int, [Bool]) throws -> [Bool])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Bool]],Int,[Bool]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Bool]], Int, [Bool]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[Bool]],[Bool],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[Bool]], [Bool], Int) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Bool]],[Int:[Bool]],uniquingKeysWith:([Bool],[Bool])->[Bool]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Bool]], [Int:[Bool]], @escaping (@Sendable ([Bool], [Bool]) throws -> [Bool])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Bool]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Bool]], Int) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Bool]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Bool]], Int) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Bool]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Bool]], Int) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Bool]],Int,[Bool]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Bool]], Int, [Bool]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Bool]],Int,[Bool]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Bool]], Int, [Bool]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Bool]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Bool]], Int) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[Bool]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[Bool]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Bool]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Bool]], Int) throws -> [Bool]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:Bool]>()", { [String:Bool]() } as @MainActor @Sendable () throws -> [String:Bool])
    try выполнить(&память, "Swift.Dictionary.subscript([String:Bool],String,default:Bool)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:Bool], String, Bool) throws -> Bool)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Bool],String,Bool?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Bool], String, Bool?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Bool],Bool,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Bool], Bool, String) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:Bool],[String:Bool],uniquingKeysWith:(Bool,Bool)->Bool) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:Bool], [String:Bool], @escaping (@Sendable (Bool, Bool) throws -> Bool)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Bool],String)", { $0[$1] } as @MainActor @Sendable ([String:Bool], String) throws -> Bool?)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Bool],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Bool], String) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Bool],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Bool], String) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Bool],String,Bool?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Bool], String, Bool?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Bool],String,Bool?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Bool], String, Bool?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Bool],String)", { $0[$1] } as @MainActor @Sendable ([String:Bool], String) throws -> Bool?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:Bool],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:Bool], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Bool],String)", { $0[$1] } as @MainActor @Sendable ([String:Bool], String) throws -> Bool?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[Bool]]>()", { [String:[Bool]]() } as @MainActor @Sendable () throws -> [String:[Bool]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Bool]],String,default:[Bool])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[Bool]], String, [Bool]) throws -> [Bool])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Bool]],String,[Bool]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Bool]], String, [Bool]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[Bool]],[Bool],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[Bool]], [Bool], String) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[Bool]],[String:[Bool]],uniquingKeysWith:([Bool],[Bool])->[Bool]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[Bool]], [String:[Bool]], @escaping (@Sendable ([Bool], [Bool]) throws -> [Bool])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Bool]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Bool]], String) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Bool]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Bool]], String) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Bool]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Bool]], String) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Bool]],String,[Bool]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Bool]], String, [Bool]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Bool]],String,[Bool]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Bool]], String, [Bool]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Bool]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Bool]], String) throws -> [Bool]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[Bool]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[Bool]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Bool]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Bool]], String) throws -> [Bool]?)
    try выполнить(&память, "FUMA.Function.concat()", { return { a, b in let n = a.utf8.count; guard n <= 65536, b.utf8.count <= 65536 - n else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable (String, String) throws -> String))
    try выполнить(&память, "FUMA.Function.concat<[String]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; var left = 65536; for group in [a,b] { for s in group { let n = s.utf8.count; guard n <= left else { throw POSIXError(.E2BIG) }; left -= n } }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([String], [String]) throws -> [String]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:String]>()", { [Int:String]() } as @MainActor @Sendable () throws -> [Int:String])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:String],Int,default:String)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:String], Int, String) throws -> String)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:String],Int,String?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:String], Int, String?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:String],String,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:String], String, Int) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:String],[Int:String],uniquingKeysWith:(String,String)->String) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:String], [Int:String], @escaping (@Sendable (String, String) throws -> String)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:String],Int)", { $0[$1] } as @MainActor @Sendable ([Int:String], Int) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:String],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:String], Int) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:String],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:String], Int) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:String],Int,String?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:String], Int, String?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:String],Int,String?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:String], Int, String?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:String],Int)", { $0[$1] } as @MainActor @Sendable ([Int:String], Int) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:String],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:String], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:String],Int)", { $0[$1] } as @MainActor @Sendable ([Int:String], Int) throws -> String?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[String]]>()", { [Int:[String]]() } as @MainActor @Sendable () throws -> [Int:[String]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[String]],Int,default:[String])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[String]], Int, [String]) throws -> [String])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[String]],Int,[String]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[String]], Int, [String]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[String]],[String],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[String]], [String], Int) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[String]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[String]], Int) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[String]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[String]], Int) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[String]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[String]], Int) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[String]],Int,[String]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[String]], Int, [String]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[String]],Int,[String]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[String]], Int, [String]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[String]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[String]], Int) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[String]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[String]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[String]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[String]], Int) throws -> [String]?)
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Dictionary.init<[String:String]>()", { [String:String]() } as @MainActor @Sendable () throws -> [String:String])
    try выполнить(&память, "Swift.Dictionary.subscript([String:String],String,default:String)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:String], String, String) throws -> String)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:String],String,String?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:String], String, String?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:String],String,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:String], String, String) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:String],[String:String],uniquingKeysWith:(String,String)->String) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:String], [String:String], @escaping (@Sendable (String, String) throws -> String)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:String],String)", { $0[$1] } as @MainActor @Sendable ([String:String], String) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:String],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:String], String) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:String],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:String], String) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:String],String,String?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:String], String, String?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:String],String,String?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:String], String, String?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:String],String)", { $0[$1] } as @MainActor @Sendable ([String:String], String) throws -> String?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:String],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:String], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:String],String)", { $0[$1] } as @MainActor @Sendable ([String:String], String) throws -> String?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[String]]>()", { [String:[String]]() } as @MainActor @Sendable () throws -> [String:[String]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[String]],String,default:[String])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[String]], String, [String]) throws -> [String])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[String]],String,[String]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[String]], String, [String]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[String]],[String],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[String]], [String], String) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[String]],[String:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[String]], [String:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[String]],String)", { $0[$1] } as @MainActor @Sendable ([String:[String]], String) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[String]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[String]], String) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[String]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[String]], String) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[String]],String,[String]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[String]], String, [String]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[String]],String,[String]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[String]], String, [String]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[String]],String)", { $0[$1] } as @MainActor @Sendable ([String:[String]], String) throws -> [String]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[String]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[String]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[String]],String)", { $0[$1] } as @MainActor @Sendable ([String:[String]], String) throws -> [String]?)
    try выполнить(&память, "FUMA.Function.add<Int>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (Int, Int) throws -> Int))
    try выполнить(&память, "FUMA.Function.concat<[Int]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([Int], [Int]) throws -> [Int]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:Int]>()", { [Int:Int]() } as @MainActor @Sendable () throws -> [Int:Int])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int],Int,default:Int)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:Int], Int, Int) throws -> Int)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int],Int,Int?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int], Int, Int?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:Int],Int,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:Int], Int, Int) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:Int],[Int:Int],uniquingKeysWith:(Int,Int)->Int) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:Int], [Int:Int], @escaping (@Sendable (Int, Int) throws -> Int)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int], Int) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int], Int) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int], Int) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int],Int,Int?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int], Int, Int?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int],Int,Int?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int], Int, Int?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int], Int) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:Int],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:Int], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int], Int) throws -> Int?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[Int]]>()", { [Int:[Int]]() } as @MainActor @Sendable () throws -> [Int:[Int]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int]],Int,default:[Int])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[Int]], Int, [Int]) throws -> [Int])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int]],Int,[Int]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int]], Int, [Int]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[Int]],[Int],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[Int]], [Int], Int) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int]], Int) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int]], Int) throws -> [Int]?)
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int]], Int) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int]],Int,[Int]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int]], Int, [Int]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int]],Int,[Int]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int]], Int, [Int]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int]], Int) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[Int]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[Int]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int]], Int) throws -> [Int]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:Int]>()", { [String:Int]() } as @MainActor @Sendable () throws -> [String:Int])
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int],String,default:Int)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:Int], String, Int) throws -> Int)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int],String,Int?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int], String, Int?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int], Int, String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:Int],[String:Int],uniquingKeysWith:(Int,Int)->Int) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:Int], [String:Int], @escaping (@Sendable (Int, Int) throws -> Int)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int],String)", { $0[$1] } as @MainActor @Sendable ([String:Int], String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int], String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int], String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int],String,Int?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int], String, Int?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int],String,Int?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int], String, Int?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int],String)", { $0[$1] } as @MainActor @Sendable ([String:Int], String) throws -> Int?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:Int],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:Int], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int],String)", { $0[$1] } as @MainActor @Sendable ([String:Int], String) throws -> Int?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[Int]]>()", { [String:[Int]]() } as @MainActor @Sendable () throws -> [String:[Int]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int]],String,default:[Int])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[Int]], String, [Int]) throws -> [Int])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int]],String,[Int]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int]], String, [Int]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[Int]],[Int],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[Int]], [Int], String) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[Int]],[String:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[Int]], [String:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int]], String) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int]], String) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int]], String) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int]],String,[Int]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int]], String, [Int]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int]],String,[Int]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int]], String, [Int]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int]], String) throws -> [Int]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[Int]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[Int]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int]], String) throws -> [Int]?)
    try выполнить(&память, "FUMA.Function.add<Int8>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (Int8, Int8) throws -> Int8))
    try выполнить(&память, "FUMA.Function.concat<[Int8]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([Int8], [Int8]) throws -> [Int8]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:Int8]>()", { [Int:Int8]() } as @MainActor @Sendable () throws -> [Int:Int8])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int8],Int,default:Int8)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:Int8], Int, Int8) throws -> Int8)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int8],Int,Int8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int8], Int, Int8?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:Int8],Int8,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:Int8], Int8, Int) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:Int8],[Int:Int8],uniquingKeysWith:(Int8,Int8)->Int8) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:Int8], [Int:Int8], @escaping (@Sendable (Int8, Int8) throws -> Int8)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int8],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int8], Int) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int8],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int8], Int) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int8],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int8], Int) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int8],Int,Int8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int8], Int, Int8?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int8],Int,Int8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int8], Int, Int8?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int8],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int8], Int) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:Int8],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:Int8], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int8],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int8], Int) throws -> Int8?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[Int8]]>()", { [Int:[Int8]]() } as @MainActor @Sendable () throws -> [Int:[Int8]])
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int8]],Int,default:[Int8])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[Int8]], Int, [Int8]) throws -> [Int8])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int8]],Int,[Int8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int8]], Int, [Int8]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[Int8]],[Int8],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[Int8]], [Int8], Int) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int8]],[Int:[Int8]],uniquingKeysWith:([Int8],[Int8])->[Int8]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int8]], [Int:[Int8]], @escaping (@Sendable ([Int8], [Int8]) throws -> [Int8])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int8]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int8]], Int) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int8]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int8]], Int) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int8]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int8]], Int) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int8]],Int,[Int8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int8]], Int, [Int8]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int8]],Int,[Int8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int8]], Int, [Int8]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int8]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int8]], Int) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[Int8]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[Int8]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int8]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int8]], Int) throws -> [Int8]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:Int8]>()", { [String:Int8]() } as @MainActor @Sendable () throws -> [String:Int8])
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int8],String,default:Int8)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:Int8], String, Int8) throws -> Int8)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int8],String,Int8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int8], String, Int8?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int8],Int8,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int8], Int8, String) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:Int8],[String:Int8],uniquingKeysWith:(Int8,Int8)->Int8) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:Int8], [String:Int8], @escaping (@Sendable (Int8, Int8) throws -> Int8)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int8],String)", { $0[$1] } as @MainActor @Sendable ([String:Int8], String) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int8],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int8], String) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int8],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int8], String) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int8],String,Int8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int8], String, Int8?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int8],String,Int8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int8], String, Int8?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int8],String)", { $0[$1] } as @MainActor @Sendable ([String:Int8], String) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:Int8],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:Int8], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int8],String)", { $0[$1] } as @MainActor @Sendable ([String:Int8], String) throws -> Int8?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[Int8]]>()", { [String:[Int8]]() } as @MainActor @Sendable () throws -> [String:[Int8]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int8]],String,default:[Int8])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[Int8]], String, [Int8]) throws -> [Int8])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int8]],String,[Int8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int8]], String, [Int8]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[Int8]],[Int8],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[Int8]], [Int8], String) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[Int8]],[String:[Int8]],uniquingKeysWith:([Int8],[Int8])->[Int8]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[Int8]], [String:[Int8]], @escaping (@Sendable ([Int8], [Int8]) throws -> [Int8])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int8]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int8]], String) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int8]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int8]], String) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int8]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int8]], String) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int8]],String,[Int8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int8]], String, [Int8]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int8]],String,[Int8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int8]], String, [Int8]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int8]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int8]], String) throws -> [Int8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[Int8]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[Int8]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int8]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int8]], String) throws -> [Int8]?)
    try выполнить(&память, "FUMA.Function.add<Int16>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (Int16, Int16) throws -> Int16))
    try выполнить(&память, "FUMA.Function.concat<[Int16]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([Int16], [Int16]) throws -> [Int16]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:Int16]>()", { [Int:Int16]() } as @MainActor @Sendable () throws -> [Int:Int16])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int16],Int,default:Int16)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:Int16], Int, Int16) throws -> Int16)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int16],Int,Int16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int16], Int, Int16?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:Int16],Int16,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:Int16], Int16, Int) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:Int16],[Int:Int16],uniquingKeysWith:(Int16,Int16)->Int16) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:Int16], [Int:Int16], @escaping (@Sendable (Int16, Int16) throws -> Int16)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int16],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int16], Int) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int16],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int16], Int) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int16],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int16], Int) throws -> Int16?)
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int16],Int,Int16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int16], Int, Int16?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int16],Int,Int16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int16], Int, Int16?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int16],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int16], Int) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:Int16],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:Int16], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int16],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int16], Int) throws -> Int16?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[Int16]]>()", { [Int:[Int16]]() } as @MainActor @Sendable () throws -> [Int:[Int16]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int16]],Int,default:[Int16])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[Int16]], Int, [Int16]) throws -> [Int16])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int16]],Int,[Int16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int16]], Int, [Int16]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[Int16]],[Int16],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[Int16]], [Int16], Int) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int16]],[Int:[Int16]],uniquingKeysWith:([Int16],[Int16])->[Int16]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int16]], [Int:[Int16]], @escaping (@Sendable ([Int16], [Int16]) throws -> [Int16])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int16]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int16]], Int) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int16]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int16]], Int) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int16]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int16]], Int) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int16]],Int,[Int16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int16]], Int, [Int16]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int16]],Int,[Int16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int16]], Int, [Int16]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int16]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int16]], Int) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[Int16]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[Int16]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int16]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int16]], Int) throws -> [Int16]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:Int16]>()", { [String:Int16]() } as @MainActor @Sendable () throws -> [String:Int16])
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int16],String,default:Int16)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:Int16], String, Int16) throws -> Int16)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int16],String,Int16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int16], String, Int16?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int16],Int16,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int16], Int16, String) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:Int16],[String:Int16],uniquingKeysWith:(Int16,Int16)->Int16) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:Int16], [String:Int16], @escaping (@Sendable (Int16, Int16) throws -> Int16)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int16],String)", { $0[$1] } as @MainActor @Sendable ([String:Int16], String) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int16],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int16], String) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int16],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int16], String) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int16],String,Int16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int16], String, Int16?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int16],String,Int16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int16], String, Int16?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int16],String)", { $0[$1] } as @MainActor @Sendable ([String:Int16], String) throws -> Int16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:Int16],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:Int16], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int16],String)", { $0[$1] } as @MainActor @Sendable ([String:Int16], String) throws -> Int16?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[Int16]]>()", { [String:[Int16]]() } as @MainActor @Sendable () throws -> [String:[Int16]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int16]],String,default:[Int16])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[Int16]], String, [Int16]) throws -> [Int16])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int16]],String,[Int16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int16]], String, [Int16]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[Int16]],[Int16],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[Int16]], [Int16], String) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[Int16]],[String:[Int16]],uniquingKeysWith:([Int16],[Int16])->[Int16]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[Int16]], [String:[Int16]], @escaping (@Sendable ([Int16], [Int16]) throws -> [Int16])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int16]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int16]], String) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int16]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int16]], String) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int16]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int16]], String) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int16]],String,[Int16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int16]], String, [Int16]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int16]],String,[Int16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int16]], String, [Int16]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int16]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int16]], String) throws -> [Int16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[Int16]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[Int16]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int16]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int16]], String) throws -> [Int16]?)
    try выполнить(&память, "FUMA.Function.add<Int32>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (Int32, Int32) throws -> Int32))
    try выполнить(&память, "FUMA.Function.concat<[Int32]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([Int32], [Int32]) throws -> [Int32]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:Int32]>()", { [Int:Int32]() } as @MainActor @Sendable () throws -> [Int:Int32])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int32],Int,default:Int32)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:Int32], Int, Int32) throws -> Int32)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int32],Int,Int32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int32], Int, Int32?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:Int32],Int32,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:Int32], Int32, Int) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:Int32],[Int:Int32],uniquingKeysWith:(Int32,Int32)->Int32) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:Int32], [Int:Int32], @escaping (@Sendable (Int32, Int32) throws -> Int32)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int32],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int32], Int) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int32],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int32], Int) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int32],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int32], Int) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int32],Int,Int32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int32], Int, Int32?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int32],Int,Int32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int32], Int, Int32?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int32],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int32], Int) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:Int32],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:Int32], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int32],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int32], Int) throws -> Int32?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[Int32]]>()", { [Int:[Int32]]() } as @MainActor @Sendable () throws -> [Int:[Int32]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int32]],Int,default:[Int32])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[Int32]], Int, [Int32]) throws -> [Int32])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int32]],Int,[Int32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int32]], Int, [Int32]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[Int32]],[Int32],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[Int32]], [Int32], Int) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int32]],[Int:[Int32]],uniquingKeysWith:([Int32],[Int32])->[Int32]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int32]], [Int:[Int32]], @escaping (@Sendable ([Int32], [Int32]) throws -> [Int32])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int32]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int32]], Int) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int32]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int32]], Int) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int32]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int32]], Int) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int32]],Int,[Int32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int32]], Int, [Int32]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int32]],Int,[Int32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int32]], Int, [Int32]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int32]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int32]], Int) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[Int32]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[Int32]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int32]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int32]], Int) throws -> [Int32]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:Int32]>()", { [String:Int32]() } as @MainActor @Sendable () throws -> [String:Int32])
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int32],String,default:Int32)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:Int32], String, Int32) throws -> Int32)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int32],String,Int32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int32], String, Int32?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int32],Int32,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int32], Int32, String) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:Int32],[String:Int32],uniquingKeysWith:(Int32,Int32)->Int32) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:Int32], [String:Int32], @escaping (@Sendable (Int32, Int32) throws -> Int32)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int32],String)", { $0[$1] } as @MainActor @Sendable ([String:Int32], String) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int32],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int32], String) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int32],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int32], String) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int32],String,Int32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int32], String, Int32?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int32],String,Int32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int32], String, Int32?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int32],String)", { $0[$1] } as @MainActor @Sendable ([String:Int32], String) throws -> Int32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:Int32],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:Int32], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int32],String)", { $0[$1] } as @MainActor @Sendable ([String:Int32], String) throws -> Int32?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[Int32]]>()", { [String:[Int32]]() } as @MainActor @Sendable () throws -> [String:[Int32]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int32]],String,default:[Int32])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[Int32]], String, [Int32]) throws -> [Int32])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int32]],String,[Int32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int32]], String, [Int32]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[Int32]],[Int32],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[Int32]], [Int32], String) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[Int32]],[String:[Int32]],uniquingKeysWith:([Int32],[Int32])->[Int32]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[Int32]], [String:[Int32]], @escaping (@Sendable ([Int32], [Int32]) throws -> [Int32])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int32]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int32]], String) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int32]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int32]], String) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int32]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int32]], String) throws -> [Int32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int32]],String,[Int32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int32]], String, [Int32]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int32]],String,[Int32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int32]], String, [Int32]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int32]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int32]], String) throws -> [Int32]?)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[Int32]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[Int32]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int32]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int32]], String) throws -> [Int32]?)
    try выполнить(&память, "FUMA.Function.add<Int64>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (Int64, Int64) throws -> Int64))
    try выполнить(&память, "FUMA.Function.concat<[Int64]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([Int64], [Int64]) throws -> [Int64]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:Int64]>()", { [Int:Int64]() } as @MainActor @Sendable () throws -> [Int:Int64])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int64],Int,default:Int64)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:Int64], Int, Int64) throws -> Int64)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int64],Int,Int64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int64], Int, Int64?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:Int64],Int64,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:Int64], Int64, Int) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:Int64],[Int:Int64],uniquingKeysWith:(Int64,Int64)->Int64) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:Int64], [Int:Int64], @escaping (@Sendable (Int64, Int64) throws -> Int64)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int64],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int64], Int) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int64],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int64], Int) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:Int64],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:Int64], Int) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int64],Int,Int64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int64], Int, Int64?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:Int64],Int,Int64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:Int64], Int, Int64?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int64],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int64], Int) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:Int64],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:Int64], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:Int64],Int)", { $0[$1] } as @MainActor @Sendable ([Int:Int64], Int) throws -> Int64?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[Int64]]>()", { [Int:[Int64]]() } as @MainActor @Sendable () throws -> [Int:[Int64]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int64]],Int,default:[Int64])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[Int64]], Int, [Int64]) throws -> [Int64])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int64]],Int,[Int64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int64]], Int, [Int64]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[Int64]],[Int64],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[Int64]], [Int64], Int) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int64]],[Int:[Int64]],uniquingKeysWith:([Int64],[Int64])->[Int64]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int64]], [Int:[Int64]], @escaping (@Sendable ([Int64], [Int64]) throws -> [Int64])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int64]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int64]], Int) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int64]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int64]], Int) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[Int64]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[Int64]], Int) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int64]],Int,[Int64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int64]], Int, [Int64]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[Int64]],Int,[Int64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[Int64]], Int, [Int64]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int64]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int64]], Int) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[Int64]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[Int64]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[Int64]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[Int64]], Int) throws -> [Int64]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:Int64]>()", { [String:Int64]() } as @MainActor @Sendable () throws -> [String:Int64])
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int64],String,default:Int64)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:Int64], String, Int64) throws -> Int64)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int64],String,Int64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int64], String, Int64?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:Int64],Int64,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:Int64], Int64, String) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:Int64],[String:Int64],uniquingKeysWith:(Int64,Int64)->Int64) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:Int64], [String:Int64], @escaping (@Sendable (Int64, Int64) throws -> Int64)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int64],String)", { $0[$1] } as @MainActor @Sendable ([String:Int64], String) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int64],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int64], String) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:Int64],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:Int64], String) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int64],String,Int64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int64], String, Int64?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:Int64],String,Int64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:Int64], String, Int64?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int64],String)", { $0[$1] } as @MainActor @Sendable ([String:Int64], String) throws -> Int64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:Int64],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:Int64], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int64],String)", { $0[$1] } as @MainActor @Sendable ([String:Int64], String) throws -> Int64?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[Int64]]>()", { [String:[Int64]]() } as @MainActor @Sendable () throws -> [String:[Int64]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int64]],String,default:[Int64])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[Int64]], String, [Int64]) throws -> [Int64])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int64]],String,[Int64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int64]], String, [Int64]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[Int64]],[Int64],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[Int64]], [Int64], String) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[Int64]],[String:[Int64]],uniquingKeysWith:([Int64],[Int64])->[Int64]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[Int64]], [String:[Int64]], @escaping (@Sendable ([Int64], [Int64]) throws -> [Int64])) throws -> Void)
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int64]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int64]], String) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int64]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int64]], String) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[Int64]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[Int64]], String) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int64]],String,[Int64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int64]], String, [Int64]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[Int64]],String,[Int64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[Int64]], String, [Int64]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int64]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int64]], String) throws -> [Int64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[Int64]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[Int64]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[Int64]],String)", { $0[$1] } as @MainActor @Sendable ([String:[Int64]], String) throws -> [Int64]?)
    try выполнить(&память, "FUMA.Function.add<UInt>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (UInt, UInt) throws -> UInt))
    try выполнить(&память, "FUMA.Function.concat<[UInt]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([UInt], [UInt]) throws -> [UInt]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:UInt]>()", { [Int:UInt]() } as @MainActor @Sendable () throws -> [Int:UInt])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt],Int,default:UInt)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:UInt], Int, UInt) throws -> UInt)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt],Int,UInt?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt], Int, UInt?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:UInt],UInt,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:UInt], UInt, Int) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:UInt],[Int:UInt],uniquingKeysWith:(UInt,UInt)->UInt) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:UInt], [Int:UInt], @escaping (@Sendable (UInt, UInt) throws -> UInt)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt], Int) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt], Int) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt], Int) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt],Int,UInt?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt], Int, UInt?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt],Int,UInt?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt], Int, UInt?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt], Int) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:UInt],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:UInt], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt], Int) throws -> UInt?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[UInt]]>()", { [Int:[UInt]]() } as @MainActor @Sendable () throws -> [Int:[UInt]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt]],Int,default:[UInt])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[UInt]], Int, [UInt]) throws -> [UInt])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt]],Int,[UInt]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt]], Int, [UInt]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[UInt]],[UInt],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[UInt]], [UInt], Int) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[UInt]],[Int:[UInt]],uniquingKeysWith:([UInt],[UInt])->[UInt]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[UInt]], [Int:[UInt]], @escaping (@Sendable ([UInt], [UInt]) throws -> [UInt])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt]], Int) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt]], Int) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt]], Int) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt]],Int,[UInt]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt]], Int, [UInt]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt]],Int,[UInt]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt]], Int, [UInt]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt]], Int) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[UInt]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[UInt]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt]], Int) throws -> [UInt]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:UInt]>()", { [String:UInt]() } as @MainActor @Sendable () throws -> [String:UInt])
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt],String,default:UInt)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:UInt], String, UInt) throws -> UInt)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt],String,UInt?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt], String, UInt?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:UInt],UInt,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:UInt], UInt, String) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:UInt],[String:UInt],uniquingKeysWith:(UInt,UInt)->UInt) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:UInt], [String:UInt], @escaping (@Sendable (UInt, UInt) throws -> UInt)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt], String) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt], String) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt], String) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt],String,UInt?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt], String, UInt?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt],String,UInt?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt], String, UInt?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt], String) throws -> UInt?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:UInt],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:UInt], Bool) throws -> Void)
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt], String) throws -> UInt?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[UInt]]>()", { [String:[UInt]]() } as @MainActor @Sendable () throws -> [String:[UInt]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt]],String,default:[UInt])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[UInt]], String, [UInt]) throws -> [UInt])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt]],String,[UInt]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt]], String, [UInt]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[UInt]],[UInt],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[UInt]], [UInt], String) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[UInt]],[String:[UInt]],uniquingKeysWith:([UInt],[UInt])->[UInt]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[UInt]], [String:[UInt]], @escaping (@Sendable ([UInt], [UInt]) throws -> [UInt])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt]], String) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt]], String) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt]], String) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt]],String,[UInt]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt]], String, [UInt]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt]],String,[UInt]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt]], String, [UInt]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt]], String) throws -> [UInt]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[UInt]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[UInt]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt]], String) throws -> [UInt]?)
    try выполнить(&память, "FUMA.Function.add<UInt8>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (UInt8, UInt8) throws -> UInt8))
    try выполнить(&память, "FUMA.Function.concat<[UInt8]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([UInt8], [UInt8]) throws -> [UInt8]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:UInt8]>()", { [Int:UInt8]() } as @MainActor @Sendable () throws -> [Int:UInt8])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt8],Int,default:UInt8)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:UInt8], Int, UInt8) throws -> UInt8)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt8],Int,UInt8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt8], Int, UInt8?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:UInt8],UInt8,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:UInt8], UInt8, Int) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:UInt8],[Int:UInt8],uniquingKeysWith:(UInt8,UInt8)->UInt8) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:UInt8], [Int:UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> UInt8)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt8],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt8], Int) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt8],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt8], Int) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt8],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt8], Int) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt8],Int,UInt8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt8], Int, UInt8?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt8],Int,UInt8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt8], Int, UInt8?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt8],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt8], Int) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:UInt8],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:UInt8], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt8],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt8], Int) throws -> UInt8?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[UInt8]]>()", { [Int:[UInt8]]() } as @MainActor @Sendable () throws -> [Int:[UInt8]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt8]],Int,default:[UInt8])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[UInt8]], Int, [UInt8]) throws -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt8]],Int,[UInt8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt8]], Int, [UInt8]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[UInt8]],[UInt8],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[UInt8]], [UInt8], Int) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[UInt8]],[Int:[UInt8]],uniquingKeysWith:([UInt8],[UInt8])->[UInt8]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[UInt8]], [Int:[UInt8]], @escaping (@Sendable ([UInt8], [UInt8]) throws -> [UInt8])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt8]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt8]], Int) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt8]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt8]], Int) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt8]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt8]], Int) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt8]],Int,[UInt8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt8]], Int, [UInt8]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt8]],Int,[UInt8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt8]], Int, [UInt8]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt8]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt8]], Int) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[UInt8]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[UInt8]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt8]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt8]], Int) throws -> [UInt8]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:UInt8]>()", { [String:UInt8]() } as @MainActor @Sendable () throws -> [String:UInt8])
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt8],String,default:UInt8)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:UInt8], String, UInt8) throws -> UInt8)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt8],String,UInt8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt8], String, UInt8?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:UInt8],UInt8,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:UInt8], UInt8, String) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:UInt8],[String:UInt8],uniquingKeysWith:(UInt8,UInt8)->UInt8) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:UInt8], [String:UInt8], @escaping (@Sendable (UInt8, UInt8) throws -> UInt8)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt8],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt8], String) throws -> UInt8?)
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt8],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt8], String) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt8],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt8], String) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt8],String,UInt8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt8], String, UInt8?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt8],String,UInt8?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt8], String, UInt8?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt8],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt8], String) throws -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:UInt8],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:UInt8], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt8],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt8], String) throws -> UInt8?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[UInt8]]>()", { [String:[UInt8]]() } as @MainActor @Sendable () throws -> [String:[UInt8]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt8]],String,default:[UInt8])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[UInt8]], String, [UInt8]) throws -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt8]],String,[UInt8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt8]], String, [UInt8]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[UInt8]],[UInt8],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[UInt8]], [UInt8], String) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[UInt8]],[String:[UInt8]],uniquingKeysWith:([UInt8],[UInt8])->[UInt8]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[UInt8]], [String:[UInt8]], @escaping (@Sendable ([UInt8], [UInt8]) throws -> [UInt8])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt8]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt8]], String) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt8]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt8]], String) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt8]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt8]], String) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt8]],String,[UInt8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt8]], String, [UInt8]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt8]],String,[UInt8]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt8]], String, [UInt8]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt8]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt8]], String) throws -> [UInt8]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[UInt8]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[UInt8]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt8]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt8]], String) throws -> [UInt8]?)
    try выполнить(&память, "FUMA.Function.add<UInt16>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (UInt16, UInt16) throws -> UInt16))
    try выполнить(&память, "FUMA.Function.concat<[UInt16]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([UInt16], [UInt16]) throws -> [UInt16]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:UInt16]>()", { [Int:UInt16]() } as @MainActor @Sendable () throws -> [Int:UInt16])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt16],Int,default:UInt16)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:UInt16], Int, UInt16) throws -> UInt16)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt16],Int,UInt16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt16], Int, UInt16?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:UInt16],UInt16,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:UInt16], UInt16, Int) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:UInt16],[Int:UInt16],uniquingKeysWith:(UInt16,UInt16)->UInt16) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:UInt16], [Int:UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> UInt16)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt16],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt16], Int) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt16],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt16], Int) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt16],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt16], Int) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt16],Int,UInt16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt16], Int, UInt16?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt16],Int,UInt16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt16], Int, UInt16?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt16],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt16], Int) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:UInt16],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:UInt16], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt16],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt16], Int) throws -> UInt16?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[UInt16]]>()", { [Int:[UInt16]]() } as @MainActor @Sendable () throws -> [Int:[UInt16]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt16]],Int,default:[UInt16])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[UInt16]], Int, [UInt16]) throws -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt16]],Int,[UInt16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt16]], Int, [UInt16]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[UInt16]],[UInt16],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[UInt16]], [UInt16], Int) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[UInt16]],[Int:[UInt16]],uniquingKeysWith:([UInt16],[UInt16])->[UInt16]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[UInt16]], [Int:[UInt16]], @escaping (@Sendable ([UInt16], [UInt16]) throws -> [UInt16])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt16]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt16]], Int) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt16]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt16]], Int) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt16]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt16]], Int) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt16]],Int,[UInt16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt16]], Int, [UInt16]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt16]],Int,[UInt16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt16]], Int, [UInt16]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt16]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt16]], Int) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[UInt16]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[UInt16]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt16]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt16]], Int) throws -> [UInt16]?)
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Dictionary.init<[String:UInt16]>()", { [String:UInt16]() } as @MainActor @Sendable () throws -> [String:UInt16])
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt16],String,default:UInt16)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:UInt16], String, UInt16) throws -> UInt16)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt16],String,UInt16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt16], String, UInt16?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:UInt16],UInt16,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:UInt16], UInt16, String) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:UInt16],[String:UInt16],uniquingKeysWith:(UInt16,UInt16)->UInt16) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:UInt16], [String:UInt16], @escaping (@Sendable (UInt16, UInt16) throws -> UInt16)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt16],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt16], String) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt16],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt16], String) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt16],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt16], String) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt16],String,UInt16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt16], String, UInt16?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt16],String,UInt16?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt16], String, UInt16?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt16],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt16], String) throws -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:UInt16],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:UInt16], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt16],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt16], String) throws -> UInt16?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[UInt16]]>()", { [String:[UInt16]]() } as @MainActor @Sendable () throws -> [String:[UInt16]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt16]],String,default:[UInt16])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[UInt16]], String, [UInt16]) throws -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt16]],String,[UInt16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt16]], String, [UInt16]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[UInt16]],[UInt16],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[UInt16]], [UInt16], String) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[UInt16]],[String:[UInt16]],uniquingKeysWith:([UInt16],[UInt16])->[UInt16]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[UInt16]], [String:[UInt16]], @escaping (@Sendable ([UInt16], [UInt16]) throws -> [UInt16])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt16]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt16]], String) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt16]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt16]], String) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt16]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt16]], String) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt16]],String,[UInt16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt16]], String, [UInt16]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt16]],String,[UInt16]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt16]], String, [UInt16]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt16]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt16]], String) throws -> [UInt16]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[UInt16]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[UInt16]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt16]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt16]], String) throws -> [UInt16]?)
    try выполнить(&память, "FUMA.Function.add<UInt32>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (UInt32, UInt32) throws -> UInt32))
    try выполнить(&память, "FUMA.Function.concat<[UInt32]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([UInt32], [UInt32]) throws -> [UInt32]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:UInt32]>()", { [Int:UInt32]() } as @MainActor @Sendable () throws -> [Int:UInt32])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt32],Int,default:UInt32)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:UInt32], Int, UInt32) throws -> UInt32)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt32],Int,UInt32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt32], Int, UInt32?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:UInt32],UInt32,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:UInt32], UInt32, Int) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:UInt32],[Int:UInt32],uniquingKeysWith:(UInt32,UInt32)->UInt32) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:UInt32], [Int:UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> UInt32)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt32],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt32], Int) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt32],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt32], Int) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt32],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt32], Int) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt32],Int,UInt32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt32], Int, UInt32?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt32],Int,UInt32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt32], Int, UInt32?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt32],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt32], Int) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:UInt32],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:UInt32], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt32],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt32], Int) throws -> UInt32?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[UInt32]]>()", { [Int:[UInt32]]() } as @MainActor @Sendable () throws -> [Int:[UInt32]])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt32]],Int,default:[UInt32])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[UInt32]], Int, [UInt32]) throws -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt32]],Int,[UInt32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt32]], Int, [UInt32]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[UInt32]],[UInt32],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[UInt32]], [UInt32], Int) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[UInt32]],[Int:[UInt32]],uniquingKeysWith:([UInt32],[UInt32])->[UInt32]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[UInt32]], [Int:[UInt32]], @escaping (@Sendable ([UInt32], [UInt32]) throws -> [UInt32])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt32]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt32]], Int) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt32]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt32]], Int) throws -> [UInt32]?)
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt32]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt32]], Int) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt32]],Int,[UInt32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt32]], Int, [UInt32]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt32]],Int,[UInt32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt32]], Int, [UInt32]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt32]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt32]], Int) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[UInt32]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[UInt32]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt32]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt32]], Int) throws -> [UInt32]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:UInt32]>()", { [String:UInt32]() } as @MainActor @Sendable () throws -> [String:UInt32])
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt32],String,default:UInt32)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:UInt32], String, UInt32) throws -> UInt32)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt32],String,UInt32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt32], String, UInt32?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:UInt32],UInt32,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:UInt32], UInt32, String) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:UInt32],[String:UInt32],uniquingKeysWith:(UInt32,UInt32)->UInt32) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:UInt32], [String:UInt32], @escaping (@Sendable (UInt32, UInt32) throws -> UInt32)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt32],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt32], String) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt32],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt32], String) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt32],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt32], String) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt32],String,UInt32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt32], String, UInt32?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt32],String,UInt32?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt32], String, UInt32?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt32],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt32], String) throws -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:UInt32],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:UInt32], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt32],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt32], String) throws -> UInt32?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[UInt32]]>()", { [String:[UInt32]]() } as @MainActor @Sendable () throws -> [String:[UInt32]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt32]],String,default:[UInt32])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[UInt32]], String, [UInt32]) throws -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt32]],String,[UInt32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt32]], String, [UInt32]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[UInt32]],[UInt32],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[UInt32]], [UInt32], String) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[UInt32]],[String:[UInt32]],uniquingKeysWith:([UInt32],[UInt32])->[UInt32]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[UInt32]], [String:[UInt32]], @escaping (@Sendable ([UInt32], [UInt32]) throws -> [UInt32])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt32]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt32]], String) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt32]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt32]], String) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt32]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt32]], String) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt32]],String,[UInt32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt32]], String, [UInt32]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt32]],String,[UInt32]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt32]], String, [UInt32]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt32]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt32]], String) throws -> [UInt32]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[UInt32]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[UInt32]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt32]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt32]], String) throws -> [UInt32]?)
    try выполнить(&память, "FUMA.Function.add<UInt64>()", { return { a, b in let r = a.addingReportingOverflow(b); guard !r.overflow else { throw POSIXError(.ERANGE) }; return r.partialValue } } as @MainActor @Sendable () throws -> (@Sendable (UInt64, UInt64) throws -> UInt64))
    try выполнить(&память, "FUMA.Function.concat<[UInt64]>()", { return { a, b in guard a.count <= 65536, b.count <= 65536 - a.count else { throw POSIXError(.E2BIG) }; return a + b } } as @MainActor @Sendable () throws -> (@Sendable ([UInt64], [UInt64]) throws -> [UInt64]))
    try выполнить(&память, "Swift.Dictionary.init<[Int:UInt64]>()", { [Int:UInt64]() } as @MainActor @Sendable () throws -> [Int:UInt64])
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt64],Int,default:UInt64)", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:UInt64], Int, UInt64) throws -> UInt64)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt64],Int,UInt64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt64], Int, UInt64?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:UInt64],UInt64,forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:UInt64], UInt64, Int) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:UInt64],[Int:UInt64],uniquingKeysWith:(UInt64,UInt64)->UInt64) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:UInt64], [Int:UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> UInt64)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt64],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt64], Int) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt64],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt64], Int) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:UInt64],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:UInt64], Int) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt64],Int,UInt64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt64], Int, UInt64?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:UInt64],Int,UInt64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:UInt64], Int, UInt64?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt64],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt64], Int) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:UInt64],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:UInt64], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:UInt64],Int)", { $0[$1] } as @MainActor @Sendable ([Int:UInt64], Int) throws -> UInt64?)
    try выполнить(&память, "Swift.Dictionary.init<[Int:[UInt64]]>()", { [Int:[UInt64]]() } as @MainActor @Sendable () throws -> [Int:[UInt64]])
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt64]],Int,default:[UInt64])", { $0[$1, default: $2] } as @MainActor @Sendable ([Int:[UInt64]], Int, [UInt64]) throws -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt64]],Int,[UInt64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt64]], Int, [UInt64]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([Int:[UInt64]],[UInt64],forKey:Int) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [Int:[UInt64]], [UInt64], Int) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[UInt64]],[Int:[UInt64]],uniquingKeysWith:([UInt64],[UInt64])->[UInt64]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[UInt64]], [Int:[UInt64]], @escaping (@Sendable ([UInt64], [UInt64]) throws -> [UInt64])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt64]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt64]], Int) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt64]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt64]], Int) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([Int:[UInt64]],forKey:Int) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [Int:[UInt64]], Int) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt64]],Int,[UInt64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt64]], Int, [UInt64]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([Int:[UInt64]],Int,[UInt64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [Int:[UInt64]], Int, [UInt64]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt64]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt64]], Int) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([Int:[UInt64]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [Int:[UInt64]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([Int:[UInt64]],Int)", { $0[$1] } as @MainActor @Sendable ([Int:[UInt64]], Int) throws -> [UInt64]?)
    try выполнить(&память, "Swift.Dictionary.init<[String:UInt64]>()", { [String:UInt64]() } as @MainActor @Sendable () throws -> [String:UInt64])
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt64],String,default:UInt64)", { $0[$1, default: $2] } as @MainActor @Sendable ([String:UInt64], String, UInt64) throws -> UInt64)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt64],String,UInt64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt64], String, UInt64?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:UInt64],UInt64,forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:UInt64], UInt64, String) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:UInt64],[String:UInt64],uniquingKeysWith:(UInt64,UInt64)->UInt64) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:UInt64], [String:UInt64], @escaping (@Sendable (UInt64, UInt64) throws -> UInt64)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt64],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt64], String) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt64],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt64], String) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:UInt64],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:UInt64], String) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt64],String,UInt64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt64], String, UInt64?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:UInt64],String,UInt64?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:UInt64], String, UInt64?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt64],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt64], String) throws -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:UInt64],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:UInt64], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:UInt64],String)", { $0[$1] } as @MainActor @Sendable ([String:UInt64], String) throws -> UInt64?)
    try выполнить(&память, "Swift.Dictionary.init<[String:[UInt64]]>()", { [String:[UInt64]]() } as @MainActor @Sendable () throws -> [String:[UInt64]])
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt64]],String,default:[UInt64])", { $0[$1, default: $2] } as @MainActor @Sendable ([String:[UInt64]], String, [UInt64]) throws -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt64]],String,[UInt64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt64]], String, [UInt64]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.updateValue([String:[UInt64]],[UInt64],forKey:String) mutating", { $0.updateValue($1, forKey: $2) } as @MainActor @Sendable (inout [String:[UInt64]], [UInt64], String) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:[UInt64]],[String:[UInt64]],uniquingKeysWith:([UInt64],[UInt64])->[UInt64]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:[UInt64]], [String:[UInt64]], @escaping (@Sendable ([UInt64], [UInt64]) throws -> [UInt64])) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt64]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt64]], String) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt64]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt64]], String) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeValue([String:[UInt64]],forKey:String) mutating", { $0.removeValue(forKey: $1) } as @MainActor @Sendable (inout [String:[UInt64]], String) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt64]],String,[UInt64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt64]], String, [UInt64]?) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.subscript([String:[UInt64]],String,[UInt64]?) set", { $0[$1] = $2 } as @MainActor @Sendable (inout [String:[UInt64]], String, [UInt64]?) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt64]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt64]], String) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.removeAll([String:[UInt64]],keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout [String:[UInt64]], Bool) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:[UInt64]],String)", { $0[$1] } as @MainActor @Sendable ([String:[UInt64]], String) throws -> [UInt64]?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:Int8],[String:Int8],uniquingKeysWith:(Int8,Int8)->Int8) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:Int8], [String:Int8], @escaping (@Sendable (Int8, Int8) throws -> Int8)) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([String:Int8],[String:Int8],uniquingKeysWith:(Int8,Int8)->Int8) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [String:Int8], [String:Int8], @escaping (@Sendable (Int8, Int8) throws -> Int8)) throws -> Void)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int8],String)", { $0[$1] } as @MainActor @Sendable ([String:Int8], String) throws -> Int8?)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int8],String)", { $0[$1] } as @MainActor @Sendable ([String:Int8], String) throws -> Int8?)
    try выполнить(&память, "Swift.Dictionary.subscript([String:Int8],String)", { $0[$1] } as @MainActor @Sendable ([String:Int8], String) throws -> Int8?)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[String]],[Int:[String]],uniquingKeysWith:([String],[String])->[String]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[String]], [Int:[String]], @escaping (@Sendable ([String], [String]) throws -> [String])) throws -> Void)
    try выполнить(&память, "FUMA.Function.count<[String]>()", { ФункцияAPI { $0.count } } as @MainActor @Sendable () throws -> ФункцияAPI<[String], Int>)
    try выполнить(&память, "Swift.Dictionary.mapValues([Int:[String]],[String]->Int)", { try $0.mapValues($1.вызов) } as @MainActor @Sendable ([Int:[String]], ФункцияAPI<[String], Int>) throws -> [Int:Int])
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнитьИзменение(&память, "Swift.Dictionary.merge([Int:[Int]],[Int:[Int]],uniquingKeysWith:([Int],[Int])->[Int]) mutating", { var next = $0; try next.merge($1, uniquingKeysWith: $2); $0 = next } as @MainActor @Sendable (inout [Int:[Int]], [Int:[Int]], @escaping (@Sendable ([Int], [Int]) throws -> [Int])) throws -> Void)
    try выполнить(&память, "FUMA.Function.count<[Int]>()", { ФункцияAPI { $0.count } } as @MainActor @Sendable () throws -> ФункцияAPI<[Int], Int>)
    try выполнить(&память, "Swift.Dictionary.mapValues([Int:[Int]],[Int]->Int)", { try $0.mapValues($1.вызов) } as @MainActor @Sendable ([Int:[Int]], ФункцияAPI<[Int], Int>) throws -> [Int:Int])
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
