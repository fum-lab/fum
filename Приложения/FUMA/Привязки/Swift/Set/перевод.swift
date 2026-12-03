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
@MainActor func вызватьСПредставлением<each Вход, Выход, Вид: Encodable>(
    _ память: inout ПамятьAPI, _ имя: String, _ аргументы: [String: String],
    _ функция: @MainActor @Sendable (repeat each Вход) throws -> Выход,
    _ вид: @MainActor @Sendable (Выход) -> Вид
) throws -> String {
    if аргументы["сохранить"] != nil {
        return try память.вызвать(аргументы, функция, операция: имя)
    }
    return try память.вызвать(аргументы, { (входы: repeat each Вход) throws -> Вид in
        вид(try функция(repeat each входы))
    }, операция: имя)
}
@MainActor func часть0(_ память: inout ПамятьAPI) throws {
    try обработать("Swift.Set.init([String])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([String])", args, { Set<String>($0) } as @MainActor @Sendable ([String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.init([String])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([String])", args, { Set<String>($0) } as @MainActor @Sendable ([String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.intersection(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<String>,Set<String>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.subtracting(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<String>,Set<String>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.subtracting(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<String>,Set<String>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.symmetricDifference(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<String>,Set<String>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try обработать("Swift.Set.init([Bool])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Bool])", args, { Set<Bool>($0) } as @MainActor @Sendable ([Bool]) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try обработать("Swift.Set.init([Bool])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Bool])", args, { Set<Bool>($0) } as @MainActor @Sendable ([Bool]) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try обработать("Swift.Set.init([Bool])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Bool])", args, { Set<Bool>($0) } as @MainActor @Sendable ([Bool]) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try выполнить(&память, "Swift.Set.count(Set<Bool>)", { $0.count } as @MainActor @Sendable (Set<Bool>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<Bool>,Bool)", { $0.contains($1) } as @MainActor @Sendable (Set<Bool>, Bool) -> Bool)
    try обработать("Swift.Set.union(Set<Bool>,Set<Bool>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Bool>,Set<Bool>)", args, { $0.union($1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try обработать("Swift.Set.intersection(Set<Bool>,Set<Bool>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Bool>,Set<Bool>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try обработать("Swift.Set.subtracting(Set<Bool>,Set<Bool>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Bool>,Set<Bool>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try обработать("Swift.Set.symmetricDifference(Set<Bool>,Set<Bool>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Bool>,Set<Bool>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Bool>,of:Set<Bool>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Bool>,of:Set<Bool>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Bool>,of:Set<Bool>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Bool>,of:Set<Bool>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Bool>,with:Set<Bool>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Bool>, Set<Bool>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Bool>,Set<Bool>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Bool>, Set<Bool>) -> Void)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Bool>,Set<Bool>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Bool>, Set<Bool>) -> Void)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Bool>,Set<Bool>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Bool>, Set<Bool>) -> Void)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Bool>,Set<Bool>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Bool>, Set<Bool>) -> Void)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try обработать("Swift.Set.union(Set<Bool>,[Bool])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Bool>,[Bool])", args, { $0.union($1) } as @MainActor @Sendable (Set<Bool>, [Bool]) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try обработать("Swift.Set.intersection(Set<Bool>,[Bool])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Bool>,[Bool])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Bool>, [Bool]) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try обработать("Swift.Set.subtracting(Set<Bool>,[Bool])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Bool>,[Bool])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Bool>, [Bool]) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try обработать("Swift.Set.symmetricDifference(Set<Bool>,[Bool])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Bool>,[Bool])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Bool>, [Bool]) throws -> Set<Bool>, { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Bool>,of:[Bool])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Bool>, [Bool]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Bool>,of:[Bool])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Bool>, [Bool]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Bool>,of:[Bool])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Bool>, [Bool]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Bool>,of:[Bool])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Bool>, [Bool]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Bool>,with:[Bool])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Bool>, [Bool]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Bool>,[Bool]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Bool>, [Bool]) -> Void)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Bool>,[Bool]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Bool>, [Bool]) -> Void)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Bool>,[Bool]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Bool>, [Bool]) -> Void)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Bool>,[Bool]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Bool>, [Bool]) -> Void)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<Bool>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<Bool>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<Bool>)", { $0.isEmpty } as @MainActor @Sendable (Set<Bool>) -> Bool)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Bool>,Bool) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Bool>, Bool) -> (inserted:Bool,memberAfterInsert:Bool))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Bool))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Bool)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Bool))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Bool)) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Bool>,Bool) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Bool>, Bool) -> (inserted:Bool,memberAfterInsert:Bool))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Bool))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Bool)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Bool))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Bool)) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Bool>,with:Bool) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Bool>, Bool) -> Bool?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Bool>,with:Bool) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Bool>, Bool) -> Bool?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Bool>,Bool) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Bool>, Bool) -> Bool?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Bool>,Bool) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Bool>, Bool) -> Bool?)
    try выполнить(&память, "FUMA.Set.ordered(Set<Bool>)", { $0.sorted { !$0 && $1 } } as @MainActor @Sendable (Set<Bool>) -> [Bool])
    try обработать("Swift.Set.init([Int])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int])", args, { Set<Int>($0) } as @MainActor @Sendable ([Int]) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try обработать("Swift.Set.init([Int])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int])", args, { Set<Int>($0) } as @MainActor @Sendable ([Int]) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try обработать("Swift.Set.init([Int])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int])", args, { Set<Int>($0) } as @MainActor @Sendable ([Int]) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try выполнить(&память, "Swift.Set.count(Set<Int>)", { $0.count } as @MainActor @Sendable (Set<Int>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<Int>,Int)", { $0.contains($1) } as @MainActor @Sendable (Set<Int>, Int) -> Bool)
    try обработать("Swift.Set.union(Set<Int>,Set<Int>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int>,Set<Int>)", args, { $0.union($1) } as @MainActor @Sendable (Set<Int>, Set<Int>) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try обработать("Swift.Set.intersection(Set<Int>,Set<Int>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int>,Set<Int>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int>, Set<Int>) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try обработать("Swift.Set.subtracting(Set<Int>,Set<Int>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int>,Set<Int>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int>, Set<Int>) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int>,Set<Int>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int>,Set<Int>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int>, Set<Int>) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int>,of:Set<Int>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int>, Set<Int>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int>,of:Set<Int>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int>, Set<Int>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int>,of:Set<Int>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int>, Set<Int>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int>,of:Set<Int>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int>, Set<Int>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int>,with:Set<Int>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int>, Set<Int>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int>,Set<Int>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int>, Set<Int>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int>,Set<Int>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int>, Set<Int>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int>,Set<Int>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int>, Set<Int>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int>,Set<Int>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int>, Set<Int>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
    try обработать("Swift.Set.union(Set<Int>,[Int])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int>,[Int])", args, { $0.union($1) } as @MainActor @Sendable (Set<Int>, [Int]) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try обработать("Swift.Set.intersection(Set<Int>,[Int])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int>,[Int])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int>, [Int]) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try обработать("Swift.Set.subtracting(Set<Int>,[Int])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int>,[Int])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int>, [Int]) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int>,[Int])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int>,[Int])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int>, [Int]) throws -> Set<Int>, { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int>,of:[Int])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int>, [Int]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int>,of:[Int])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int>, [Int]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int>,of:[Int])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int>, [Int]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int>,of:[Int])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int>, [Int]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int>,with:[Int])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int>, [Int]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int>,[Int]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int>, [Int]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int>,[Int]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int>, [Int]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int>,[Int]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int>, [Int]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int>,[Int]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int>, [Int]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<Int>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<Int>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<Int>)", { $0.isEmpty } as @MainActor @Sendable (Set<Int>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int>,Int) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int>, Int) -> (inserted:Bool,memberAfterInsert:Int))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int)) -> Int)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int>,Int) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int>, Int) -> (inserted:Bool,memberAfterInsert:Int))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int)) -> Int)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int>,with:Int) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int>, Int) -> Int?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int>,with:Int) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int>, Int) -> Int?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int>,Int) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int>, Int) -> Int?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int>,Int) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int>, Int) -> Int?)
    try выполнить(&память, "Swift.Set.sorted(Set<Int>)", { $0.sorted() } as @MainActor @Sendable (Set<Int>) -> [Int])
    try обработать("Swift.Set.init([UInt])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt])", args, { Set<UInt>($0) } as @MainActor @Sendable ([UInt]) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try обработать("Swift.Set.init([UInt])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt])", args, { Set<UInt>($0) } as @MainActor @Sendable ([UInt]) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try обработать("Swift.Set.init([UInt])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt])", args, { Set<UInt>($0) } as @MainActor @Sendable ([UInt]) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try выполнить(&память, "Swift.Set.count(Set<UInt>)", { $0.count } as @MainActor @Sendable (Set<UInt>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<UInt>,UInt)", { $0.contains($1) } as @MainActor @Sendable (Set<UInt>, UInt) -> Bool)
    try обработать("Swift.Set.union(Set<UInt>,Set<UInt>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt>,Set<UInt>)", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try обработать("Swift.Set.intersection(Set<UInt>,Set<UInt>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt>,Set<UInt>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try обработать("Swift.Set.subtracting(Set<UInt>,Set<UInt>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt>,Set<UInt>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt>,Set<UInt>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt>,Set<UInt>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt>,of:Set<UInt>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt>,of:Set<UInt>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt>,of:Set<UInt>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt>,of:Set<UInt>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt>,with:Set<UInt>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt>, Set<UInt>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt>,Set<UInt>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt>, Set<UInt>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt>,Set<UInt>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt>, Set<UInt>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt>,Set<UInt>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt>, Set<UInt>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt>,Set<UInt>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt>, Set<UInt>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
    try обработать("Swift.Set.union(Set<UInt>,[UInt])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt>,[UInt])", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt>, [UInt]) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try обработать("Swift.Set.intersection(Set<UInt>,[UInt])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt>,[UInt])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt>, [UInt]) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try обработать("Swift.Set.subtracting(Set<UInt>,[UInt])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt>,[UInt])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt>, [UInt]) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt>,[UInt])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt>,[UInt])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt>, [UInt]) throws -> Set<UInt>, { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt>,of:[UInt])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt>, [UInt]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt>,of:[UInt])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt>, [UInt]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt>,of:[UInt])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt>, [UInt]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt>,of:[UInt])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt>, [UInt]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt>,with:[UInt])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt>, [UInt]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt>,[UInt]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt>, [UInt]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt>,[UInt]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt>, [UInt]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt>,[UInt]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt>, [UInt]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt>,[UInt]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt>, [UInt]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<UInt>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<UInt>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<UInt>)", { $0.isEmpty } as @MainActor @Sendable (Set<UInt>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt>,UInt) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt>, UInt) -> (inserted:Bool,memberAfterInsert:UInt))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt)) -> UInt)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt>,UInt) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt>, UInt) -> (inserted:Bool,memberAfterInsert:UInt))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt)) -> UInt)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt>,with:UInt) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt>, UInt) -> UInt?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt>,with:UInt) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt>, UInt) -> UInt?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt>,UInt) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt>, UInt) -> UInt?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt>,UInt) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt>, UInt) -> UInt?)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt>) -> [UInt])
    try обработать("Swift.Set.init([Int8])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int8])", args, { Set<Int8>($0) } as @MainActor @Sendable ([Int8]) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try обработать("Swift.Set.init([Int8])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int8])", args, { Set<Int8>($0) } as @MainActor @Sendable ([Int8]) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try обработать("Swift.Set.init([Int8])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int8])", args, { Set<Int8>($0) } as @MainActor @Sendable ([Int8]) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try выполнить(&память, "Swift.Set.count(Set<Int8>)", { $0.count } as @MainActor @Sendable (Set<Int8>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<Int8>,Int8)", { $0.contains($1) } as @MainActor @Sendable (Set<Int8>, Int8) -> Bool)
    try обработать("Swift.Set.union(Set<Int8>,Set<Int8>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int8>,Set<Int8>)", args, { $0.union($1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try обработать("Swift.Set.intersection(Set<Int8>,Set<Int8>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int8>,Set<Int8>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try обработать("Swift.Set.subtracting(Set<Int8>,Set<Int8>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int8>,Set<Int8>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int8>,Set<Int8>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int8>,Set<Int8>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int8>,of:Set<Int8>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int8>,of:Set<Int8>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int8>,of:Set<Int8>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int8>,of:Set<Int8>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int8>,with:Set<Int8>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int8>, Set<Int8>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int8>,Set<Int8>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int8>, Set<Int8>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int8>,Set<Int8>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int8>, Set<Int8>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int8>,Set<Int8>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int8>, Set<Int8>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int8>,Set<Int8>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int8>, Set<Int8>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try обработать("Swift.Set.union(Set<Int8>,[Int8])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int8>,[Int8])", args, { $0.union($1) } as @MainActor @Sendable (Set<Int8>, [Int8]) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try обработать("Swift.Set.intersection(Set<Int8>,[Int8])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int8>,[Int8])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int8>, [Int8]) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try обработать("Swift.Set.subtracting(Set<Int8>,[Int8])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int8>,[Int8])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int8>, [Int8]) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int8>,[Int8])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int8>,[Int8])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int8>, [Int8]) throws -> Set<Int8>, { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int8>,of:[Int8])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int8>, [Int8]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int8>,of:[Int8])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int8>, [Int8]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int8>,of:[Int8])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int8>, [Int8]) -> Bool)
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int8>,of:[Int8])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int8>, [Int8]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int8>,with:[Int8])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int8>, [Int8]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int8>,[Int8]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int8>, [Int8]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int8>,[Int8]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int8>, [Int8]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int8>,[Int8]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int8>, [Int8]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int8>,[Int8]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int8>, [Int8]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<Int8>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<Int8>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<Int8>)", { $0.isEmpty } as @MainActor @Sendable (Set<Int8>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int8>,Int8) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int8>, Int8) -> (inserted:Bool,memberAfterInsert:Int8))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int8))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int8)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int8))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int8)) -> Int8)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int8>,Int8) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int8>, Int8) -> (inserted:Bool,memberAfterInsert:Int8))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int8))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int8)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int8))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int8)) -> Int8)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int8>,with:Int8) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int8>, Int8) -> Int8?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int8>,with:Int8) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int8>, Int8) -> Int8?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int8>,Int8) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int8>, Int8) -> Int8?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int8>,Int8) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int8>, Int8) -> Int8?)
    try выполнить(&память, "Swift.Set.sorted(Set<Int8>)", { $0.sorted() } as @MainActor @Sendable (Set<Int8>) -> [Int8])
    try обработать("Swift.Set.init([Int16])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int16])", args, { Set<Int16>($0) } as @MainActor @Sendable ([Int16]) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try обработать("Swift.Set.init([Int16])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int16])", args, { Set<Int16>($0) } as @MainActor @Sendable ([Int16]) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try обработать("Swift.Set.init([Int16])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int16])", args, { Set<Int16>($0) } as @MainActor @Sendable ([Int16]) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try выполнить(&память, "Swift.Set.count(Set<Int16>)", { $0.count } as @MainActor @Sendable (Set<Int16>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<Int16>,Int16)", { $0.contains($1) } as @MainActor @Sendable (Set<Int16>, Int16) -> Bool)
    try обработать("Swift.Set.union(Set<Int16>,Set<Int16>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int16>,Set<Int16>)", args, { $0.union($1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try обработать("Swift.Set.intersection(Set<Int16>,Set<Int16>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int16>,Set<Int16>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try обработать("Swift.Set.subtracting(Set<Int16>,Set<Int16>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int16>,Set<Int16>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int16>,Set<Int16>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int16>,Set<Int16>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int16>,of:Set<Int16>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int16>,of:Set<Int16>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int16>,of:Set<Int16>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int16>,of:Set<Int16>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int16>,with:Set<Int16>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int16>, Set<Int16>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int16>,Set<Int16>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int16>, Set<Int16>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int16>,Set<Int16>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int16>, Set<Int16>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int16>,Set<Int16>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int16>, Set<Int16>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int16>,Set<Int16>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int16>, Set<Int16>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try обработать("Swift.Set.union(Set<Int16>,[Int16])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int16>,[Int16])", args, { $0.union($1) } as @MainActor @Sendable (Set<Int16>, [Int16]) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try обработать("Swift.Set.intersection(Set<Int16>,[Int16])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int16>,[Int16])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int16>, [Int16]) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try обработать("Swift.Set.subtracting(Set<Int16>,[Int16])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int16>,[Int16])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int16>, [Int16]) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    try обработать("Swift.Set.symmetricDifference(Set<Int16>,[Int16])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int16>,[Int16])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int16>, [Int16]) throws -> Set<Int16>, { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int16>,of:[Int16])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int16>, [Int16]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int16>,of:[Int16])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int16>, [Int16]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int16>,of:[Int16])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int16>, [Int16]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int16>,of:[Int16])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int16>, [Int16]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int16>,with:[Int16])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int16>, [Int16]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int16>,[Int16]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int16>, [Int16]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int16>,[Int16]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int16>, [Int16]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int16>,[Int16]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int16>, [Int16]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int16>,[Int16]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int16>, [Int16]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<Int16>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<Int16>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<Int16>)", { $0.isEmpty } as @MainActor @Sendable (Set<Int16>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int16>,Int16) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int16>, Int16) -> (inserted:Bool,memberAfterInsert:Int16))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int16))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int16)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int16))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int16)) -> Int16)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int16>,Int16) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int16>, Int16) -> (inserted:Bool,memberAfterInsert:Int16))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int16))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int16)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int16))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int16)) -> Int16)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int16>,with:Int16) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int16>, Int16) -> Int16?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int16>,with:Int16) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int16>, Int16) -> Int16?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int16>,Int16) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int16>, Int16) -> Int16?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int16>,Int16) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int16>, Int16) -> Int16?)
    try выполнить(&память, "Swift.Set.sorted(Set<Int16>)", { $0.sorted() } as @MainActor @Sendable (Set<Int16>) -> [Int16])
    try обработать("Swift.Set.init([Int32])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int32])", args, { Set<Int32>($0) } as @MainActor @Sendable ([Int32]) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try обработать("Swift.Set.init([Int32])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int32])", args, { Set<Int32>($0) } as @MainActor @Sendable ([Int32]) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try обработать("Swift.Set.init([Int32])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int32])", args, { Set<Int32>($0) } as @MainActor @Sendable ([Int32]) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try выполнить(&память, "Swift.Set.count(Set<Int32>)", { $0.count } as @MainActor @Sendable (Set<Int32>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<Int32>,Int32)", { $0.contains($1) } as @MainActor @Sendable (Set<Int32>, Int32) -> Bool)
    try обработать("Swift.Set.union(Set<Int32>,Set<Int32>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int32>,Set<Int32>)", args, { $0.union($1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try обработать("Swift.Set.intersection(Set<Int32>,Set<Int32>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int32>,Set<Int32>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try обработать("Swift.Set.subtracting(Set<Int32>,Set<Int32>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int32>,Set<Int32>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int32>,Set<Int32>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int32>,Set<Int32>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int32>,of:Set<Int32>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int32>,of:Set<Int32>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int32>,of:Set<Int32>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int32>,of:Set<Int32>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int32>,with:Set<Int32>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int32>, Set<Int32>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int32>,Set<Int32>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int32>, Set<Int32>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int32>,Set<Int32>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int32>, Set<Int32>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int32>,Set<Int32>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int32>, Set<Int32>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int32>,Set<Int32>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int32>, Set<Int32>) -> Void)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try обработать("Swift.Set.union(Set<Int32>,[Int32])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int32>,[Int32])", args, { $0.union($1) } as @MainActor @Sendable (Set<Int32>, [Int32]) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try обработать("Swift.Set.intersection(Set<Int32>,[Int32])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int32>,[Int32])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int32>, [Int32]) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try обработать("Swift.Set.subtracting(Set<Int32>,[Int32])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int32>,[Int32])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int32>, [Int32]) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int32>,[Int32])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int32>,[Int32])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int32>, [Int32]) throws -> Set<Int32>, { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int32>,of:[Int32])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int32>, [Int32]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int32>,of:[Int32])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int32>, [Int32]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int32>,of:[Int32])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int32>, [Int32]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int32>,of:[Int32])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int32>, [Int32]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int32>,with:[Int32])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int32>, [Int32]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int32>,[Int32]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int32>, [Int32]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int32>,[Int32]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int32>, [Int32]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int32>,[Int32]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int32>, [Int32]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int32>,[Int32]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int32>, [Int32]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<Int32>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<Int32>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<Int32>)", { $0.isEmpty } as @MainActor @Sendable (Set<Int32>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int32>,Int32) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int32>, Int32) -> (inserted:Bool,memberAfterInsert:Int32))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int32))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int32)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int32))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int32)) -> Int32)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int32>,Int32) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int32>, Int32) -> (inserted:Bool,memberAfterInsert:Int32))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int32))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int32)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int32))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int32)) -> Int32)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int32>,with:Int32) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int32>, Int32) -> Int32?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int32>,with:Int32) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int32>, Int32) -> Int32?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int32>,Int32) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int32>, Int32) -> Int32?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int32>,Int32) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int32>, Int32) -> Int32?)
    try выполнить(&память, "Swift.Set.sorted(Set<Int32>)", { $0.sorted() } as @MainActor @Sendable (Set<Int32>) -> [Int32])
    try обработать("Swift.Set.init([Int64])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int64])", args, { Set<Int64>($0) } as @MainActor @Sendable ([Int64]) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.init([Int64])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int64])", args, { Set<Int64>($0) } as @MainActor @Sendable ([Int64]) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.init([Int64])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int64])", args, { Set<Int64>($0) } as @MainActor @Sendable ([Int64]) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try выполнить(&память, "Swift.Set.count(Set<Int64>)", { $0.count } as @MainActor @Sendable (Set<Int64>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<Int64>,Int64)", { $0.contains($1) } as @MainActor @Sendable (Set<Int64>, Int64) -> Bool)
    try обработать("Swift.Set.union(Set<Int64>,Set<Int64>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int64>,Set<Int64>)", args, { $0.union($1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.intersection(Set<Int64>,Set<Int64>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int64>,Set<Int64>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.subtracting(Set<Int64>,Set<Int64>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int64>,Set<Int64>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int64>,Set<Int64>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int64>,Set<Int64>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int64>,of:Set<Int64>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int64>,of:Set<Int64>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int64>,of:Set<Int64>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int64>,of:Set<Int64>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int64>,with:Set<Int64>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int64>, Set<Int64>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int64>,Set<Int64>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int64>, Set<Int64>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int64>,Set<Int64>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int64>, Set<Int64>) -> Void)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int64>,Set<Int64>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int64>, Set<Int64>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int64>,Set<Int64>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int64>, Set<Int64>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try обработать("Swift.Set.union(Set<Int64>,[Int64])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<Int64>,[Int64])", args, { $0.union($1) } as @MainActor @Sendable (Set<Int64>, [Int64]) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.intersection(Set<Int64>,[Int64])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<Int64>,[Int64])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<Int64>, [Int64]) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.subtracting(Set<Int64>,[Int64])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<Int64>,[Int64])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<Int64>, [Int64]) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.symmetricDifference(Set<Int64>,[Int64])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<Int64>,[Int64])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<Int64>, [Int64]) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<Int64>,of:[Int64])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<Int64>, [Int64]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<Int64>,of:[Int64])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<Int64>, [Int64]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<Int64>,of:[Int64])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<Int64>, [Int64]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<Int64>,of:[Int64])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<Int64>, [Int64]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<Int64>,with:[Int64])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<Int64>, [Int64]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<Int64>,[Int64]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<Int64>, [Int64]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<Int64>,[Int64]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<Int64>, [Int64]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<Int64>,[Int64]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<Int64>, [Int64]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<Int64>,[Int64]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<Int64>, [Int64]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<Int64>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<Int64>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<Int64>)", { $0.isEmpty } as @MainActor @Sendable (Set<Int64>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int64>,Int64) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int64>, Int64) -> (inserted:Bool,memberAfterInsert:Int64))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int64))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int64)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int64))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int64)) -> Int64)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<Int64>,Int64) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<Int64>, Int64) -> (inserted:Bool,memberAfterInsert:Int64))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:Int64))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int64)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:Int64))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:Int64)) -> Int64)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int64>,with:Int64) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int64>, Int64) -> Int64?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<Int64>,with:Int64) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<Int64>, Int64) -> Int64?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int64>,Int64) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int64>, Int64) -> Int64?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<Int64>,Int64) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<Int64>, Int64) -> Int64?)
    try выполнить(&память, "Swift.Set.sorted(Set<Int64>)", { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64])
    try обработать("Swift.Set.init([UInt8])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt8])", args, { Set<UInt8>($0) } as @MainActor @Sendable ([UInt8]) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try обработать("Swift.Set.init([UInt8])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt8])", args, { Set<UInt8>($0) } as @MainActor @Sendable ([UInt8]) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try обработать("Swift.Set.init([UInt8])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt8])", args, { Set<UInt8>($0) } as @MainActor @Sendable ([UInt8]) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try выполнить(&память, "Swift.Set.count(Set<UInt8>)", { $0.count } as @MainActor @Sendable (Set<UInt8>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<UInt8>,UInt8)", { $0.contains($1) } as @MainActor @Sendable (Set<UInt8>, UInt8) -> Bool)
    try обработать("Swift.Set.union(Set<UInt8>,Set<UInt8>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt8>,Set<UInt8>)", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try обработать("Swift.Set.intersection(Set<UInt8>,Set<UInt8>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt8>,Set<UInt8>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try обработать("Swift.Set.subtracting(Set<UInt8>,Set<UInt8>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt8>,Set<UInt8>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt8>,Set<UInt8>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt8>,Set<UInt8>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt8>,of:Set<UInt8>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt8>,of:Set<UInt8>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt8>,of:Set<UInt8>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt8>,of:Set<UInt8>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) -> Bool)
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt8>,with:Set<UInt8>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt8>, Set<UInt8>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt8>,Set<UInt8>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt8>, Set<UInt8>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt8>,Set<UInt8>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt8>, Set<UInt8>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt8>,Set<UInt8>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt8>, Set<UInt8>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt8>,Set<UInt8>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt8>, Set<UInt8>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try обработать("Swift.Set.union(Set<UInt8>,[UInt8])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt8>,[UInt8])", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try обработать("Swift.Set.intersection(Set<UInt8>,[UInt8])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt8>,[UInt8])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try обработать("Swift.Set.subtracting(Set<UInt8>,[UInt8])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt8>,[UInt8])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt8>,[UInt8])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt8>,[UInt8])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) throws -> Set<UInt8>, { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt8>,of:[UInt8])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt8>,of:[UInt8])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt8>,of:[UInt8])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt8>,of:[UInt8])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt8>,with:[UInt8])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt8>, [UInt8]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt8>,[UInt8]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt8>, [UInt8]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt8>,[UInt8]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt8>, [UInt8]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt8>,[UInt8]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt8>, [UInt8]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt8>,[UInt8]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt8>, [UInt8]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<UInt8>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<UInt8>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<UInt8>)", { $0.isEmpty } as @MainActor @Sendable (Set<UInt8>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt8>,UInt8) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt8>, UInt8) -> (inserted:Bool,memberAfterInsert:UInt8))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt8))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt8)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt8))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt8)) -> UInt8)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt8>,UInt8) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt8>, UInt8) -> (inserted:Bool,memberAfterInsert:UInt8))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt8))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt8)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt8))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt8)) -> UInt8)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt8>,with:UInt8) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt8>, UInt8) -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt8>,with:UInt8) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt8>, UInt8) -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt8>,UInt8) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt8>, UInt8) -> UInt8?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt8>,UInt8) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt8>, UInt8) -> UInt8?)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt8>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt8>) -> [UInt8])
    try обработать("Swift.Set.init([UInt16])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt16])", args, { Set<UInt16>($0) } as @MainActor @Sendable ([UInt16]) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try обработать("Swift.Set.init([UInt16])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt16])", args, { Set<UInt16>($0) } as @MainActor @Sendable ([UInt16]) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try обработать("Swift.Set.init([UInt16])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt16])", args, { Set<UInt16>($0) } as @MainActor @Sendable ([UInt16]) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try выполнить(&память, "Swift.Set.count(Set<UInt16>)", { $0.count } as @MainActor @Sendable (Set<UInt16>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<UInt16>,UInt16)", { $0.contains($1) } as @MainActor @Sendable (Set<UInt16>, UInt16) -> Bool)
    try обработать("Swift.Set.union(Set<UInt16>,Set<UInt16>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt16>,Set<UInt16>)", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try обработать("Swift.Set.intersection(Set<UInt16>,Set<UInt16>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt16>,Set<UInt16>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try обработать("Swift.Set.subtracting(Set<UInt16>,Set<UInt16>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt16>,Set<UInt16>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt16>,Set<UInt16>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt16>,Set<UInt16>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt16>,of:Set<UInt16>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt16>,of:Set<UInt16>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt16>,of:Set<UInt16>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt16>,of:Set<UInt16>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt16>,with:Set<UInt16>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt16>, Set<UInt16>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt16>,Set<UInt16>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt16>, Set<UInt16>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt16>,Set<UInt16>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt16>, Set<UInt16>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt16>,Set<UInt16>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt16>, Set<UInt16>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt16>,Set<UInt16>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt16>, Set<UInt16>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try обработать("Swift.Set.union(Set<UInt16>,[UInt16])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt16>,[UInt16])", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try обработать("Swift.Set.intersection(Set<UInt16>,[UInt16])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt16>,[UInt16])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try обработать("Swift.Set.subtracting(Set<UInt16>,[UInt16])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt16>,[UInt16])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt16>,[UInt16])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt16>,[UInt16])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) throws -> Set<UInt16>, { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt16>,of:[UInt16])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt16>,of:[UInt16])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt16>,of:[UInt16])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt16>,of:[UInt16])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt16>,with:[UInt16])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt16>, [UInt16]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt16>,[UInt16]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt16>, [UInt16]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt16>,[UInt16]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt16>, [UInt16]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt16>,[UInt16]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt16>, [UInt16]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt16>,[UInt16]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt16>, [UInt16]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<UInt16>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<UInt16>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<UInt16>)", { $0.isEmpty } as @MainActor @Sendable (Set<UInt16>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt16>,UInt16) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt16>, UInt16) -> (inserted:Bool,memberAfterInsert:UInt16))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt16))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt16)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt16))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt16)) -> UInt16)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt16>,UInt16) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt16>, UInt16) -> (inserted:Bool,memberAfterInsert:UInt16))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt16))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt16)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt16))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt16)) -> UInt16)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt16>,with:UInt16) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt16>, UInt16) -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt16>,with:UInt16) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt16>, UInt16) -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt16>,UInt16) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt16>, UInt16) -> UInt16?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt16>,UInt16) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt16>, UInt16) -> UInt16?)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt16>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt16>) -> [UInt16])
    try обработать("Swift.Set.init([UInt32])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt32])", args, { Set<UInt32>($0) } as @MainActor @Sendable ([UInt32]) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try обработать("Swift.Set.init([UInt32])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt32])", args, { Set<UInt32>($0) } as @MainActor @Sendable ([UInt32]) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try обработать("Swift.Set.init([UInt32])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt32])", args, { Set<UInt32>($0) } as @MainActor @Sendable ([UInt32]) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try выполнить(&память, "Swift.Set.count(Set<UInt32>)", { $0.count } as @MainActor @Sendable (Set<UInt32>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<UInt32>,UInt32)", { $0.contains($1) } as @MainActor @Sendable (Set<UInt32>, UInt32) -> Bool)
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    try обработать("Swift.Set.union(Set<UInt32>,Set<UInt32>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt32>,Set<UInt32>)", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try обработать("Swift.Set.intersection(Set<UInt32>,Set<UInt32>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt32>,Set<UInt32>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try обработать("Swift.Set.subtracting(Set<UInt32>,Set<UInt32>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt32>,Set<UInt32>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt32>,Set<UInt32>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt32>,Set<UInt32>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt32>,of:Set<UInt32>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt32>,of:Set<UInt32>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt32>,of:Set<UInt32>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt32>,of:Set<UInt32>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt32>,with:Set<UInt32>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt32>, Set<UInt32>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt32>,Set<UInt32>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt32>, Set<UInt32>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt32>,Set<UInt32>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt32>, Set<UInt32>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt32>,Set<UInt32>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt32>, Set<UInt32>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt32>,Set<UInt32>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt32>, Set<UInt32>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try обработать("Swift.Set.union(Set<UInt32>,[UInt32])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt32>,[UInt32])", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try обработать("Swift.Set.intersection(Set<UInt32>,[UInt32])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt32>,[UInt32])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try обработать("Swift.Set.subtracting(Set<UInt32>,[UInt32])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt32>,[UInt32])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt32>,[UInt32])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt32>,[UInt32])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) throws -> Set<UInt32>, { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt32>,of:[UInt32])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt32>,of:[UInt32])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt32>,of:[UInt32])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt32>,of:[UInt32])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt32>,with:[UInt32])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt32>, [UInt32]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt32>,[UInt32]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt32>, [UInt32]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt32>,[UInt32]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt32>, [UInt32]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt32>,[UInt32]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt32>, [UInt32]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt32>,[UInt32]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt32>, [UInt32]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<UInt32>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<UInt32>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<UInt32>)", { $0.isEmpty } as @MainActor @Sendable (Set<UInt32>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt32>,UInt32) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt32>, UInt32) -> (inserted:Bool,memberAfterInsert:UInt32))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt32))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt32)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt32))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt32)) -> UInt32)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt32>,UInt32) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt32>, UInt32) -> (inserted:Bool,memberAfterInsert:UInt32))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt32))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt32)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt32))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt32)) -> UInt32)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt32>,with:UInt32) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt32>, UInt32) -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt32>,with:UInt32) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt32>, UInt32) -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt32>,UInt32) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt32>, UInt32) -> UInt32?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt32>,UInt32) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt32>, UInt32) -> UInt32?)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt32>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt32>) -> [UInt32])
    try обработать("Swift.Set.init([UInt64])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt64])", args, { Set<UInt64>($0) } as @MainActor @Sendable ([UInt64]) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    try обработать("Swift.Set.init([UInt64])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt64])", args, { Set<UInt64>($0) } as @MainActor @Sendable ([UInt64]) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try обработать("Swift.Set.init([UInt64])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt64])", args, { Set<UInt64>($0) } as @MainActor @Sendable ([UInt64]) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try выполнить(&память, "Swift.Set.count(Set<UInt64>)", { $0.count } as @MainActor @Sendable (Set<UInt64>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<UInt64>,UInt64)", { $0.contains($1) } as @MainActor @Sendable (Set<UInt64>, UInt64) -> Bool)
    try обработать("Swift.Set.union(Set<UInt64>,Set<UInt64>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt64>,Set<UInt64>)", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try обработать("Swift.Set.intersection(Set<UInt64>,Set<UInt64>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt64>,Set<UInt64>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try обработать("Swift.Set.subtracting(Set<UInt64>,Set<UInt64>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt64>,Set<UInt64>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt64>,Set<UInt64>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt64>,Set<UInt64>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt64>,of:Set<UInt64>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt64>,of:Set<UInt64>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt64>,of:Set<UInt64>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt64>,of:Set<UInt64>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt64>,with:Set<UInt64>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt64>, Set<UInt64>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt64>,Set<UInt64>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt64>, Set<UInt64>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt64>,Set<UInt64>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt64>, Set<UInt64>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt64>,Set<UInt64>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt64>, Set<UInt64>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt64>,Set<UInt64>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt64>, Set<UInt64>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try обработать("Swift.Set.union(Set<UInt64>,[UInt64])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<UInt64>,[UInt64])", args, { $0.union($1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try обработать("Swift.Set.intersection(Set<UInt64>,[UInt64])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<UInt64>,[UInt64])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try обработать("Swift.Set.subtracting(Set<UInt64>,[UInt64])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<UInt64>,[UInt64])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try обработать("Swift.Set.symmetricDifference(Set<UInt64>,[UInt64])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<UInt64>,[UInt64])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<UInt64>,of:[UInt64])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<UInt64>,of:[UInt64])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<UInt64>,of:[UInt64])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<UInt64>,of:[UInt64])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<UInt64>,with:[UInt64])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<UInt64>, [UInt64]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<UInt64>,[UInt64]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<UInt64>, [UInt64]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<UInt64>,[UInt64]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<UInt64>, [UInt64]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<UInt64>,[UInt64]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<UInt64>, [UInt64]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<UInt64>,[UInt64]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<UInt64>, [UInt64]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<UInt64>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<UInt64>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<UInt64>)", { $0.isEmpty } as @MainActor @Sendable (Set<UInt64>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt64>,UInt64) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt64>, UInt64) -> (inserted:Bool,memberAfterInsert:UInt64))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt64))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt64)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt64))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt64)) -> UInt64)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<UInt64>,UInt64) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<UInt64>, UInt64) -> (inserted:Bool,memberAfterInsert:UInt64))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:UInt64))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt64)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:UInt64))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:UInt64)) -> UInt64)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt64>,with:UInt64) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt64>, UInt64) -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<UInt64>,with:UInt64) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<UInt64>, UInt64) -> UInt64?)
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt64>,UInt64) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt64>, UInt64) -> UInt64?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<UInt64>,UInt64) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<UInt64>, UInt64) -> UInt64?)
    try выполнить(&память, "Swift.Set.sorted(Set<UInt64>)", { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64])
    try обработать("Swift.Set.init([String])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([String])", args, { Set<String>($0) } as @MainActor @Sendable ([String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.init([String])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([String])", args, { Set<String>($0) } as @MainActor @Sendable ([String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.init([String])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([String])", args, { Set<String>($0) } as @MainActor @Sendable ([String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try выполнить(&память, "Swift.Set.count(Set<String>)", { $0.count } as @MainActor @Sendable (Set<String>) -> Int)
    try выполнить(&память, "Swift.Set.contains(Set<String>,String)", { $0.contains($1) } as @MainActor @Sendable (Set<String>, String) -> Bool)
    try обработать("Swift.Set.union(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<String>,Set<String>)", args, { $0.union($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.intersection(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<String>,Set<String>)", args, { $0.intersection($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.subtracting(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<String>,Set<String>)", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.symmetricDifference(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<String>,Set<String>)", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<String>,of:Set<String>)", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<String>, Set<String>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<String>,of:Set<String>)", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<String>, Set<String>) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<String>,of:Set<String>)", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<String>, Set<String>) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<String>,of:Set<String>)", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<String>, Set<String>) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<String>,with:Set<String>)", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<String>, Set<String>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<String>,Set<String>) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<String>, Set<String>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<String>,Set<String>) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<String>, Set<String>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<String>,Set<String>) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<String>, Set<String>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<String>,Set<String>) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<String>, Set<String>) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try обработать("Swift.Set.union(Set<String>,[String])") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<String>,[String])", args, { $0.union($1) } as @MainActor @Sendable (Set<String>, [String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.intersection(Set<String>,[String])") { args in try вызватьСПредставлением(&память, "Swift.Set.intersection(Set<String>,[String])", args, { $0.intersection($1) } as @MainActor @Sendable (Set<String>, [String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.subtracting(Set<String>,[String])") { args in try вызватьСПредставлением(&память, "Swift.Set.subtracting(Set<String>,[String])", args, { $0.subtracting($1) } as @MainActor @Sendable (Set<String>, [String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try обработать("Swift.Set.symmetricDifference(Set<String>,[String])") { args in try вызватьСПредставлением(&память, "Swift.Set.symmetricDifference(Set<String>,[String])", args, { $0.symmetricDifference($1) } as @MainActor @Sendable (Set<String>, [String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try выполнить(&память, "Swift.Set.isSubset(Set<String>,of:[String])", { $0.isSubset(of: $1) } as @MainActor @Sendable (Set<String>, [String]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSubset(Set<String>,of:[String])", { $0.isStrictSubset(of: $1) } as @MainActor @Sendable (Set<String>, [String]) -> Bool)
    try выполнить(&память, "Swift.Set.isSuperset(Set<String>,of:[String])", { $0.isSuperset(of: $1) } as @MainActor @Sendable (Set<String>, [String]) -> Bool)
    try выполнить(&память, "Swift.Set.isStrictSuperset(Set<String>,of:[String])", { $0.isStrictSuperset(of: $1) } as @MainActor @Sendable (Set<String>, [String]) -> Bool)
    try выполнить(&память, "Swift.Set.isDisjoint(Set<String>,with:[String])", { $0.isDisjoint(with: $1) } as @MainActor @Sendable (Set<String>, [String]) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.subtract(Set<String>,[String]) mutating", { $0.subtract($1) } as @MainActor @Sendable (inout Set<String>, [String]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try выполнитьИзменение(&память, "Swift.Set.formSymmetricDifference(Set<String>,[String]) mutating", { $0.formSymmetricDifference($1) } as @MainActor @Sendable (inout Set<String>, [String]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try выполнитьИзменение(&память, "Swift.Set.formIntersection(Set<String>,[String]) mutating", { $0.formIntersection($1) } as @MainActor @Sendable (inout Set<String>, [String]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<String>,[String]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<String>, [String]) -> Void)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try выполнитьИзменение(&память, "Swift.Set.removeAll(Set<String>,keepingCapacity:Bool) mutating", { $0.removeAll(keepingCapacity: $1) } as @MainActor @Sendable (inout Set<String>, Bool) -> Void)
    try выполнить(&память, "Swift.Set.isEmpty(Set<String>)", { $0.isEmpty } as @MainActor @Sendable (Set<String>) -> Bool)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<String>,String) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<String>, String) -> (inserted:Bool,memberAfterInsert:String))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:String))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:String)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:String))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:String)) -> String)
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<String>,String) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<String>, String) -> (inserted:Bool,memberAfterInsert:String))
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:String))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:String)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:String))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:String)) -> String)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<String>,with:String) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<String>, String) -> String?)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<String>,with:String) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<String>, String) -> String?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<String>,String) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<String>, String) -> String?)
    try выполнитьИзменение(&память, "Swift.Set.remove(Set<String>,String) mutating", { $0.remove($1) } as @MainActor @Sendable (inout Set<String>, String) -> String?)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try обработать("Swift.Set.init([String])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([String])", args, { Set<String>($0) } as @MainActor @Sendable ([String]) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<String>,String) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<String>, String) -> (inserted:Bool,memberAfterInsert:String))
    try выполнить(&память, "FUMA.Set.inserted((inserted:Bool,memberAfterInsert:String))", { $0.inserted } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:String)) -> Bool)
    try выполнить(&память, "FUMA.Set.memberAfterInsert((inserted:Bool,memberAfterInsert:String))", { $0.memberAfterInsert } as @MainActor @Sendable ((inserted:Bool,memberAfterInsert:String)) -> String)
    try выполнитьИзменение(&память, "Swift.Set.update(Set<String>,with:String) mutating", { $0.update(with: $1) } as @MainActor @Sendable (inout Set<String>, String) -> String?)
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<String>,String) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<String>, String) -> (inserted:Bool,memberAfterInsert:String))
    try выполнитьИзменение(&память, "Swift.Set.insert(Set<String>,String) mutating", { $0.insert($1) } as @MainActor @Sendable (inout Set<String>, String) -> (inserted:Bool,memberAfterInsert:String))
    try выполнитьИзменение(&память, "Swift.Set.formUnion(Set<String>,[String]) mutating", { $0.formUnion($1) } as @MainActor @Sendable (inout Set<String>, [String]) -> Void)
    try обработать("Swift.Set.union(Set<String>,Set<String>)") { args in try вызватьСПредставлением(&память, "Swift.Set.union(Set<String>,Set<String>)", args, { $0.union($1) } as @MainActor @Sendable (Set<String>, Set<String>) throws -> Set<String>, { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String]) }
    try выполнить(&память, "Swift.Set.sorted(Set<String>)", { $0.sorted() } as @MainActor @Sendable (Set<String>) -> [String])
    try обработать("Swift.Set.init([Int64])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([Int64])", args, { Set<Int64>($0) } as @MainActor @Sendable ([Int64]) throws -> Set<Int64>, { $0.sorted() } as @MainActor @Sendable (Set<Int64>) -> [Int64]) }
    try обработать("Swift.Set.init([UInt64])") { args in try вызватьСПредставлением(&память, "Swift.Set.init([UInt64])", args, { Set<UInt64>($0) } as @MainActor @Sendable ([UInt64]) throws -> Set<UInt64>, { $0.sorted() } as @MainActor @Sendable (Set<UInt64>) -> [UInt64]) }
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
