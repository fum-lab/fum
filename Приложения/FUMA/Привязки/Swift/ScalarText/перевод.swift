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
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.surrogate()", { Unicode.GeneralCategory.surrogate } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.surrogate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.control()", { Unicode.GeneralCategory.control } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.control()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.control()", { Unicode.GeneralCategory.control } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.control()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.control()", { Unicode.GeneralCategory.control } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.control()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.control()", { Unicode.GeneralCategory.control } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.control()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.control()", { Unicode.GeneralCategory.control } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.control()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.spaceSeparator()", { Unicode.GeneralCategory.spaceSeparator } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.spaceSeparator()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherPunctuation()", { Unicode.GeneralCategory.otherPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherPunctuation()", { Unicode.GeneralCategory.otherPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.currencySymbol()", { Unicode.GeneralCategory.currencySymbol } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.currencySymbol()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherPunctuation()", { Unicode.GeneralCategory.otherPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.openPunctuation()", { Unicode.GeneralCategory.openPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.openPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.closePunctuation()", { Unicode.GeneralCategory.closePunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.closePunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.mathSymbol()", { Unicode.GeneralCategory.mathSymbol } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.mathSymbol()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.dashPunctuation()", { Unicode.GeneralCategory.dashPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.dashPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherPunctuation()", { Unicode.GeneralCategory.otherPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.decimalNumber()", { Unicode.GeneralCategory.decimalNumber } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.decimalNumber()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.!=(Unicode.NumericType,Unicode.NumericType)", { $0 != $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.!=(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.hashValue(Unicode.NumericType)", { $0.hashValue } as @Sendable (Unicode.NumericType) -> Int)
    } else {
        try обработать("Swift.Unicode.NumericType.hashValue(Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.hashValue(Unicode.NumericType)", { $0.hashValue } as @Sendable (Unicode.NumericType) -> Int)
    } else {
        try обработать("Swift.Unicode.NumericType.hashValue(Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.uppercaseLetter()", { Unicode.GeneralCategory.uppercaseLetter } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.uppercaseLetter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherPunctuation()", { Unicode.GeneralCategory.otherPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть720(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.modifierSymbol()", { Unicode.GeneralCategory.modifierSymbol } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.modifierSymbol()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть768(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.connectorPunctuation()", { Unicode.GeneralCategory.connectorPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.connectorPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть816(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.lowercaseLetter()", { Unicode.GeneralCategory.lowercaseLetter } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.lowercaseLetter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть864(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.control()", { Unicode.GeneralCategory.control } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.control()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherSymbol()", { Unicode.GeneralCategory.otherSymbol } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherSymbol()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть912(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherLetter()", { Unicode.GeneralCategory.otherLetter } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherLetter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть960(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.initialPunctuation()", { Unicode.GeneralCategory.initialPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.initialPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1008(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.format()", { Unicode.GeneralCategory.format } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.format()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1056(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherNumber()", { Unicode.GeneralCategory.otherNumber } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherNumber()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.digit()", { Unicode.NumericType.digit } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.digit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.!=(Unicode.NumericType,Unicode.NumericType)", { $0 != $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.!=(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.hashValue(Unicode.NumericType)", { $0.hashValue } as @Sendable (Unicode.NumericType) -> Int)
    } else {
        try обработать("Swift.Unicode.NumericType.hashValue(Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.hashValue(Unicode.NumericType)", { $0.hashValue } as @Sendable (Unicode.NumericType) -> Int)
    } else {
        try обработать("Swift.Unicode.NumericType.hashValue(Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1104(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.finalPunctuation()", { Unicode.GeneralCategory.finalPunctuation } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.finalPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1152(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherNumber()", { Unicode.GeneralCategory.otherNumber } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherNumber()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.numeric()", { Unicode.NumericType.numeric } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.numeric()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.!=(Unicode.NumericType,Unicode.NumericType)", { $0 != $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.!=(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.hashValue(Unicode.NumericType)", { $0.hashValue } as @Sendable (Unicode.NumericType) -> Int)
    } else {
        try обработать("Swift.Unicode.NumericType.hashValue(Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.hashValue(Unicode.NumericType)", { $0.hashValue } as @Sendable (Unicode.NumericType) -> Int)
    } else {
        try обработать("Swift.Unicode.NumericType.hashValue(Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.uppercaseLetter()", { Unicode.GeneralCategory.uppercaseLetter } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.uppercaseLetter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1200(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.titlecaseLetter()", { Unicode.GeneralCategory.titlecaseLetter } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.titlecaseLetter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1248(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.modifierLetter()", { Unicode.GeneralCategory.modifierLetter } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.modifierLetter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1296(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.nonspacingMark()", { Unicode.GeneralCategory.nonspacingMark } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.nonspacingMark()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1344(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.lowercaseLetter()", { Unicode.GeneralCategory.lowercaseLetter } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.lowercaseLetter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1392(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.enclosingMark()", { Unicode.GeneralCategory.enclosingMark } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.enclosingMark()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.spacingMark()", { Unicode.GeneralCategory.spacingMark } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.spacingMark()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1440(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.letterNumber()", { Unicode.GeneralCategory.letterNumber } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.letterNumber()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1488(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.numeric()", { Unicode.NumericType.numeric } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.numeric()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.!=(Unicode.NumericType,Unicode.NumericType)", { $0 != $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.!=(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.hashValue(Unicode.NumericType)", { $0.hashValue } as @Sendable (Unicode.NumericType) -> Int)
    } else {
        try обработать("Swift.Unicode.NumericType.hashValue(Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.hashValue(Unicode.NumericType)", { $0.hashValue } as @Sendable (Unicode.NumericType) -> Int)
    } else {
        try обработать("Swift.Unicode.NumericType.hashValue(Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.lineSeparator()", { Unicode.GeneralCategory.lineSeparator } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.lineSeparator()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1536(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.paragraphSeparator()", { Unicode.GeneralCategory.paragraphSeparator } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.paragraphSeparator()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1584(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.privateUse()", { Unicode.GeneralCategory.privateUse } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.privateUse()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
}
@MainActor func часть1632(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.otherSymbol()", { Unicode.GeneralCategory.otherSymbol } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.otherSymbol()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(UInt32)", { Unicode.Scalar($0) } as @Sendable (UInt32) -> Unicode.Scalar?)
    } else {
        try обработать("Swift.Unicode.Scalar.init(UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(Unicode.Scalar)", { Unicode.Scalar($0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)", { Unicode.Scalar(unicodeScalarLiteral: $0) } as @Sendable (Unicode.Scalar) -> Unicode.Scalar)
    } else {
        try обработать("Swift.Unicode.Scalar.init(unicodeScalarLiteral:Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.value(Unicode.Scalar)", { $0.value } as @Sendable (Unicode.Scalar) -> UInt32)
    } else {
        try обработать("Swift.Unicode.Scalar.value(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.hashValue(Unicode.Scalar)", { $0.hashValue } as @Sendable (Unicode.Scalar) -> Int)
    } else {
        try обработать("Swift.Unicode.Scalar.hashValue(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.description(Unicode.Scalar)", { $0.description } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.description(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)", { $0.debugDescription } as @Sendable (Unicode.Scalar) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)", { $0.escaped(asASCII: $1) } as @Sendable (Unicode.Scalar, Bool) -> String)
    } else {
        try обработать("Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.customMirror(Unicode.Scalar)", { $0.customMirror } as @MainActor @Sendable (Unicode.Scalar) -> Mirror)
    } else {
        try обработать("Swift.Unicode.Scalar.customMirror(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Mirror.description(Mirror)", { $0.description } as @MainActor @Sendable (Mirror) -> String)
    } else {
        try обработать("Swift.Mirror.description(Mirror)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1680(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.properties(Unicode.Scalar)", { $0.properties } as @Sendable (Unicode.Scalar) -> Unicode.Scalar.Properties)
    } else {
        try обработать("Swift.Unicode.Scalar.properties(Unicode.Scalar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)", { $0.name } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.name(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)", { $0.nameAlias } as @Sendable (Unicode.Scalar.Properties) -> String?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.nameAlias(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)", { $0.numericValue } as @Sendable (Unicode.Scalar.Properties) -> Double?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericValue(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)", { $0.generalCategory } as @Sendable (Unicode.Scalar.Properties) -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.generalCategory(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.unassigned()", { Unicode.GeneralCategory.unassigned } as @Sendable () -> Unicode.GeneralCategory)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.unassigned()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 == $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.==(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)", { $0 != $1 } as @Sendable (Unicode.GeneralCategory, Unicode.GeneralCategory) -> Bool)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.!=(Unicode.GeneralCategory,Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)", { $0.hashValue } as @Sendable (Unicode.GeneralCategory) -> Int)
    } else {
        try обработать("Swift.Unicode.GeneralCategory.hashValue(Unicode.GeneralCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)", { $0.numericType } as @Sendable (Unicode.Scalar.Properties) -> Unicode.NumericType?)
    } else {
        try обработать("Swift.Unicode.Scalar.Properties.numericType(Unicode.Scalar.Properties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.decimal()", { Unicode.NumericType.decimal } as @Sendable () -> Unicode.NumericType)
    } else {
        try обработать("Swift.Unicode.NumericType.decimal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)", { $0 == $1 } as @Sendable (Unicode.NumericType, Unicode.NumericType) -> Bool)
    } else {
        try обработать("Swift.Unicode.NumericType.==(Unicode.NumericType,Unicode.NumericType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.ASCII.Parser.init()", { Unicode.ASCII.Parser() } as @Sendable () -> Unicode.ASCII.Parser)
    } else {
        try обработать("Swift.Unicode.ASCII.Parser.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF8.init()", { Unicode.UTF8() } as @Sendable () -> Unicode.UTF8)
    } else {
        try обработать("Swift.Unicode.UTF8.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF8.ForwardParser.init()", { Unicode.UTF8.ForwardParser() } as @Sendable () -> Unicode.UTF8.ForwardParser)
    } else {
        try обработать("Swift.Unicode.UTF8.ForwardParser.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF8.ReverseParser.init()", { Unicode.UTF8.ReverseParser() } as @Sendable () -> Unicode.UTF8.ReverseParser)
    } else {
        try обработать("Swift.Unicode.UTF8.ReverseParser.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF16.init()", { Unicode.UTF16() } as @Sendable () -> Unicode.UTF16)
    } else {
        try обработать("Swift.Unicode.UTF16.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF16.ForwardParser.init()", { Unicode.UTF16.ForwardParser() } as @Sendable () -> Unicode.UTF16.ForwardParser)
    } else {
        try обработать("Swift.Unicode.UTF16.ForwardParser.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF16.ReverseParser.init()", { Unicode.UTF16.ReverseParser() } as @Sendable () -> Unicode.UTF16.ReverseParser)
    } else {
        try обработать("Swift.Unicode.UTF16.ReverseParser.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF32.Parser.init()", { Unicode.UTF32.Parser() } as @Sendable () -> Unicode.UTF32.Parser)
    } else {
        try обработать("Swift.Unicode.UTF32.Parser.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF32.init()", { Unicode.UTF32() } as @Sendable () -> Unicode.UTF32)
    } else {
        try обработать("Swift.Unicode.UTF32.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF32.init()", { Unicode.UTF32() } as @Sendable () -> Unicode.UTF32)
    } else {
        try обработать("Swift.Unicode.UTF32.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF32.==(Unicode.UTF32,Unicode.UTF32)", { $0 == $1 } as @Sendable (Unicode.UTF32, Unicode.UTF32) -> Bool)
    } else {
        try обработать("Swift.Unicode.UTF32.==(Unicode.UTF32,Unicode.UTF32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF32.!=(Unicode.UTF32,Unicode.UTF32)", { $0 != $1 } as @Sendable (Unicode.UTF32, Unicode.UTF32) -> Bool)
    } else {
        try обработать("Swift.Unicode.UTF32.!=(Unicode.UTF32,Unicode.UTF32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF32.hashValue(Unicode.UTF32)", { $0.hashValue } as @Sendable (Unicode.UTF32) -> Int)
    } else {
        try обработать("Swift.Unicode.UTF32.hashValue(Unicode.UTF32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.Unicode.UTF32.hashValue(Unicode.UTF32)", { $0.hashValue } as @Sendable (Unicode.UTF32) -> Int)
    } else {
        try обработать("Swift.Unicode.UTF32.hashValue(Unicode.UTF32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1728(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Int.==(Int,Int)", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
    try освободить(&память)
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
