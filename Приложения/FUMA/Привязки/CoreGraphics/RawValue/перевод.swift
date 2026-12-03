// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreGraphics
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
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapInfo.init(rawValue:UInt32)", { CGBitmapInfo(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapInfo)
    } else {
        try обработать("CoreGraphics.CGBitmapInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapInfo.rawValue(CGBitmapInfo)", { $0.rawValue } as @Sendable (CGBitmapInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapInfo.rawValue(CGBitmapInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.abgr()", { CGBitmapLayout.abgr } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.abgr()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.alphaOnly()", { CGBitmapLayout.alphaOnly } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.alphaOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.argb()", { CGBitmapLayout.argb } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.argb()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.bgra()", { CGBitmapLayout.bgra } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.bgra()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.bgrx()", { CGBitmapLayout.bgrx } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.bgrx()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.cmyk()", { CGBitmapLayout.cmyk } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.cmyk()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.gray()", { CGBitmapLayout.gray } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.gray()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.grayAlpha()", { CGBitmapLayout.grayAlpha } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.grayAlpha()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rgba()", { CGBitmapLayout.rgba } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rgba()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rgbx()", { CGBitmapLayout.rgbx } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rgbx()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.xbgr()", { CGBitmapLayout.xbgr } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.xbgr()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.xrgb()", { CGBitmapLayout.xrgb } as @Sendable () -> CGBitmapLayout)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.xrgb()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)", { CGBitmapLayout(rawValue: $0) } as @Sendable (UInt32) -> CGBitmapLayout?)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)", { $0 != $1 } as @Sendable (CGBitmapLayout, CGBitmapLayout) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBitmapLayout.!=(CGBitmapLayout,CGBitmapLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.clear()", { CGBlendMode.clear } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.clear()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.color()", { CGBlendMode.color } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.color()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.colorBurn()", { CGBlendMode.colorBurn } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.colorBurn()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.colorDodge()", { CGBlendMode.colorDodge } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.colorDodge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.copy()", { CGBlendMode.copy } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.copy()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.darken()", { CGBlendMode.darken } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.darken()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.destinationAtop()", { CGBlendMode.destinationAtop } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.destinationAtop()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.destinationIn()", { CGBlendMode.destinationIn } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.destinationIn()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.destinationOut()", { CGBlendMode.destinationOut } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.destinationOut()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.destinationOver()", { CGBlendMode.destinationOver } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.destinationOver()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.difference()", { CGBlendMode.difference } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.difference()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.exclusion()", { CGBlendMode.exclusion } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.exclusion()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.hardLight()", { CGBlendMode.hardLight } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.hardLight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.hue()", { CGBlendMode.hue } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.hue()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.lighten()", { CGBlendMode.lighten } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.lighten()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.luminosity()", { CGBlendMode.luminosity } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.luminosity()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.multiply()", { CGBlendMode.multiply } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.multiply()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.normal()", { CGBlendMode.normal } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.normal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.overlay()", { CGBlendMode.overlay } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.overlay()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.plusDarker()", { CGBlendMode.plusDarker } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.plusDarker()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.plusLighter()", { CGBlendMode.plusLighter } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.plusLighter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.saturation()", { CGBlendMode.saturation } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.saturation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.screen()", { CGBlendMode.screen } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.screen()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.softLight()", { CGBlendMode.softLight } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.softLight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.sourceAtop()", { CGBlendMode.sourceAtop } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.sourceAtop()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.sourceIn()", { CGBlendMode.sourceIn } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.sourceIn()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.sourceOut()", { CGBlendMode.sourceOut } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.sourceOut()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.xor()", { CGBlendMode.xor } as @Sendable () -> CGBlendMode)
    } else {
        try обработать("CoreGraphics.CGBlendMode.xor()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.init(rawValue:Int32)", { CGBlendMode(rawValue: $0) } as @Sendable (Int32) -> CGBlendMode?)
    } else {
        try обработать("CoreGraphics.CGBlendMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)", { $0 != $1 } as @Sendable (CGBlendMode, CGBlendMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGBlendMode.!=(CGBlendMode,CGBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGCaptureOptions.init(rawValue:UInt32)", { CGCaptureOptions(rawValue: $0) } as @Sendable (UInt32) -> CGCaptureOptions)
    } else {
        try обработать("CoreGraphics.CGCaptureOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGCaptureOptions.rawValue(CGCaptureOptions)", { $0.rawValue } as @Sendable (CGCaptureOptions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGCaptureOptions.rawValue(CGCaptureOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.transformApplySpace()", { CGColorConversionInfoTransformType.transformApplySpace } as @Sendable () -> CGColorConversionInfoTransformType)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.transformApplySpace()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.rawValue(CGColorConversionInfoTransformType)", { $0.rawValue } as @Sendable (CGColorConversionInfoTransformType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.rawValue(CGColorConversionInfoTransformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.init(rawValue:UInt32)", { CGColorConversionInfoTransformType(rawValue: $0) } as @Sendable (UInt32) -> CGColorConversionInfoTransformType?)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.!=(CGColorConversionInfoTransformType,CGColorConversionInfoTransformType)", { $0 != $1 } as @Sendable (CGColorConversionInfoTransformType, CGColorConversionInfoTransformType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.!=(CGColorConversionInfoTransformType,CGColorConversionInfoTransformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.transformFromSpace()", { CGColorConversionInfoTransformType.transformFromSpace } as @Sendable () -> CGColorConversionInfoTransformType)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.transformFromSpace()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.rawValue(CGColorConversionInfoTransformType)", { $0.rawValue } as @Sendable (CGColorConversionInfoTransformType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.rawValue(CGColorConversionInfoTransformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.init(rawValue:UInt32)", { CGColorConversionInfoTransformType(rawValue: $0) } as @Sendable (UInt32) -> CGColorConversionInfoTransformType?)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.!=(CGColorConversionInfoTransformType,CGColorConversionInfoTransformType)", { $0 != $1 } as @Sendable (CGColorConversionInfoTransformType, CGColorConversionInfoTransformType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.!=(CGColorConversionInfoTransformType,CGColorConversionInfoTransformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.transformToSpace()", { CGColorConversionInfoTransformType.transformToSpace } as @Sendable () -> CGColorConversionInfoTransformType)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.transformToSpace()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.rawValue(CGColorConversionInfoTransformType)", { $0.rawValue } as @Sendable (CGColorConversionInfoTransformType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.rawValue(CGColorConversionInfoTransformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.init(rawValue:UInt32)", { CGColorConversionInfoTransformType(rawValue: $0) } as @Sendable (UInt32) -> CGColorConversionInfoTransformType?)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorConversionInfoTransformType.!=(CGColorConversionInfoTransformType,CGColorConversionInfoTransformType)", { $0 != $1 } as @Sendable (CGColorConversionInfoTransformType, CGColorConversionInfoTransformType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorConversionInfoTransformType.!=(CGColorConversionInfoTransformType,CGColorConversionInfoTransformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.cmyk()", { CGColorModel.cmyk } as @Sendable () -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.cmyk()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.rawValue(CGColorModel)", { $0.rawValue } as @Sendable (CGColorModel) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGColorModel.rawValue(CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.init(rawValue:UInt32)", { CGColorModel(rawValue: $0) } as @Sendable (UInt32) -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)", { $0 != $1 } as @Sendable (CGColorModel, CGColorModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.deviceN()", { CGColorModel.deviceN } as @Sendable () -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.deviceN()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.rawValue(CGColorModel)", { $0.rawValue } as @Sendable (CGColorModel) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGColorModel.rawValue(CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.init(rawValue:UInt32)", { CGColorModel(rawValue: $0) } as @Sendable (UInt32) -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)", { $0 != $1 } as @Sendable (CGColorModel, CGColorModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.gray()", { CGColorModel.gray } as @Sendable () -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.gray()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.rawValue(CGColorModel)", { $0.rawValue } as @Sendable (CGColorModel) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGColorModel.rawValue(CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.init(rawValue:UInt32)", { CGColorModel(rawValue: $0) } as @Sendable (UInt32) -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)", { $0 != $1 } as @Sendable (CGColorModel, CGColorModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.lab()", { CGColorModel.lab } as @Sendable () -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.lab()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.rawValue(CGColorModel)", { $0.rawValue } as @Sendable (CGColorModel) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGColorModel.rawValue(CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.init(rawValue:UInt32)", { CGColorModel(rawValue: $0) } as @Sendable (UInt32) -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)", { $0 != $1 } as @Sendable (CGColorModel, CGColorModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.rgb()", { CGColorModel.rgb } as @Sendable () -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.rgb()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.rawValue(CGColorModel)", { $0.rawValue } as @Sendable (CGColorModel) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGColorModel.rawValue(CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.init(rawValue:UInt32)", { CGColorModel(rawValue: $0) } as @Sendable (UInt32) -> CGColorModel)
    } else {
        try обработать("CoreGraphics.CGColorModel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)", { $0 != $1 } as @Sendable (CGColorModel, CGColorModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorModel.!=(CGColorModel,CGColorModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.absoluteColorimetric()", { CGColorRenderingIntent.absoluteColorimetric } as @Sendable () -> CGColorRenderingIntent)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.absoluteColorimetric()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)", { $0.rawValue } as @Sendable (CGColorRenderingIntent) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)", { CGColorRenderingIntent(rawValue: $0) } as @Sendable (Int32) -> CGColorRenderingIntent?)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)", { $0 != $1 } as @Sendable (CGColorRenderingIntent, CGColorRenderingIntent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.defaultIntent()", { CGColorRenderingIntent.defaultIntent } as @Sendable () -> CGColorRenderingIntent)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.defaultIntent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)", { $0.rawValue } as @Sendable (CGColorRenderingIntent) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)", { CGColorRenderingIntent(rawValue: $0) } as @Sendable (Int32) -> CGColorRenderingIntent?)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)", { $0 != $1 } as @Sendable (CGColorRenderingIntent, CGColorRenderingIntent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.perceptual()", { CGColorRenderingIntent.perceptual } as @Sendable () -> CGColorRenderingIntent)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.perceptual()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)", { $0.rawValue } as @Sendable (CGColorRenderingIntent) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)", { CGColorRenderingIntent(rawValue: $0) } as @Sendable (Int32) -> CGColorRenderingIntent?)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)", { $0 != $1 } as @Sendable (CGColorRenderingIntent, CGColorRenderingIntent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.relativeColorimetric()", { CGColorRenderingIntent.relativeColorimetric } as @Sendable () -> CGColorRenderingIntent)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.relativeColorimetric()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)", { $0.rawValue } as @Sendable (CGColorRenderingIntent) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)", { CGColorRenderingIntent(rawValue: $0) } as @Sendable (Int32) -> CGColorRenderingIntent?)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)", { $0 != $1 } as @Sendable (CGColorRenderingIntent, CGColorRenderingIntent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.saturation()", { CGColorRenderingIntent.saturation } as @Sendable () -> CGColorRenderingIntent)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.saturation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)", { $0.rawValue } as @Sendable (CGColorRenderingIntent) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)", { CGColorRenderingIntent(rawValue: $0) } as @Sendable (Int32) -> CGColorRenderingIntent?)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)", { $0 != $1 } as @Sendable (CGColorRenderingIntent, CGColorRenderingIntent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorRenderingIntent.!=(CGColorRenderingIntent,CGColorRenderingIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.XYZ()", { CGColorSpaceModel.XYZ } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.XYZ()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.cmyk()", { CGColorSpaceModel.cmyk } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.cmyk()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.deviceN()", { CGColorSpaceModel.deviceN } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.deviceN()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.indexed()", { CGColorSpaceModel.indexed } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.indexed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.lab()", { CGColorSpaceModel.lab } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.lab()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.monochrome()", { CGColorSpaceModel.monochrome } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.monochrome()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.pattern()", { CGColorSpaceModel.pattern } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.pattern()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rgb()", { CGColorSpaceModel.rgb } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rgb()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.unknown()", { CGColorSpaceModel.unknown } as @Sendable () -> CGColorSpaceModel)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.unknown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)", { CGColorSpaceModel(rawValue: $0) } as @Sendable (Int32) -> CGColorSpaceModel?)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)", { $0 != $1 } as @Sendable (CGColorSpaceModel, CGColorSpaceModel) -> Bool)
    } else {
        try обработать("CoreGraphics.CGColorSpaceModel.!=(CGColorSpaceModel,CGColorSpaceModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.float16Bit()", { CGComponent.float16Bit } as @Sendable () -> CGComponent)
    } else {
        try обработать("CoreGraphics.CGComponent.float16Bit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.rawValue(CGComponent)", { $0.rawValue } as @Sendable (CGComponent) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGComponent.rawValue(CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.init(rawValue:UInt32)", { CGComponent(rawValue: $0) } as @Sendable (UInt32) -> CGComponent?)
    } else {
        try обработать("CoreGraphics.CGComponent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.!=(CGComponent,CGComponent)", { $0 != $1 } as @Sendable (CGComponent, CGComponent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGComponent.!=(CGComponent,CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.float32Bit()", { CGComponent.float32Bit } as @Sendable () -> CGComponent)
    } else {
        try обработать("CoreGraphics.CGComponent.float32Bit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.rawValue(CGComponent)", { $0.rawValue } as @Sendable (CGComponent) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGComponent.rawValue(CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.init(rawValue:UInt32)", { CGComponent(rawValue: $0) } as @Sendable (UInt32) -> CGComponent?)
    } else {
        try обработать("CoreGraphics.CGComponent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.!=(CGComponent,CGComponent)", { $0 != $1 } as @Sendable (CGComponent, CGComponent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGComponent.!=(CGComponent,CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.integer10Bit()", { CGComponent.integer10Bit } as @Sendable () -> CGComponent)
    } else {
        try обработать("CoreGraphics.CGComponent.integer10Bit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.rawValue(CGComponent)", { $0.rawValue } as @Sendable (CGComponent) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGComponent.rawValue(CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.init(rawValue:UInt32)", { CGComponent(rawValue: $0) } as @Sendable (UInt32) -> CGComponent?)
    } else {
        try обработать("CoreGraphics.CGComponent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.!=(CGComponent,CGComponent)", { $0 != $1 } as @Sendable (CGComponent, CGComponent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGComponent.!=(CGComponent,CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.integer16Bit()", { CGComponent.integer16Bit } as @Sendable () -> CGComponent)
    } else {
        try обработать("CoreGraphics.CGComponent.integer16Bit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.rawValue(CGComponent)", { $0.rawValue } as @Sendable (CGComponent) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGComponent.rawValue(CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.init(rawValue:UInt32)", { CGComponent(rawValue: $0) } as @Sendable (UInt32) -> CGComponent?)
    } else {
        try обработать("CoreGraphics.CGComponent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.!=(CGComponent,CGComponent)", { $0 != $1 } as @Sendable (CGComponent, CGComponent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGComponent.!=(CGComponent,CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.integer32Bit()", { CGComponent.integer32Bit } as @Sendable () -> CGComponent)
    } else {
        try обработать("CoreGraphics.CGComponent.integer32Bit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.rawValue(CGComponent)", { $0.rawValue } as @Sendable (CGComponent) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGComponent.rawValue(CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.init(rawValue:UInt32)", { CGComponent(rawValue: $0) } as @Sendable (UInt32) -> CGComponent?)
    } else {
        try обработать("CoreGraphics.CGComponent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.!=(CGComponent,CGComponent)", { $0 != $1 } as @Sendable (CGComponent, CGComponent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGComponent.!=(CGComponent,CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.integer8Bit()", { CGComponent.integer8Bit } as @Sendable () -> CGComponent)
    } else {
        try обработать("CoreGraphics.CGComponent.integer8Bit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.rawValue(CGComponent)", { $0.rawValue } as @Sendable (CGComponent) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGComponent.rawValue(CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.init(rawValue:UInt32)", { CGComponent(rawValue: $0) } as @Sendable (UInt32) -> CGComponent?)
    } else {
        try обработать("CoreGraphics.CGComponent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.!=(CGComponent,CGComponent)", { $0 != $1 } as @Sendable (CGComponent, CGComponent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGComponent.!=(CGComponent,CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.unknown()", { CGComponent.unknown } as @Sendable () -> CGComponent)
    } else {
        try обработать("CoreGraphics.CGComponent.unknown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.rawValue(CGComponent)", { $0.rawValue } as @Sendable (CGComponent) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGComponent.rawValue(CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.init(rawValue:UInt32)", { CGComponent(rawValue: $0) } as @Sendable (UInt32) -> CGComponent?)
    } else {
        try обработать("CoreGraphics.CGComponent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGComponent.!=(CGComponent,CGComponent)", { $0 != $1 } as @Sendable (CGComponent, CGComponent) -> Bool)
    } else {
        try обработать("CoreGraphics.CGComponent.!=(CGComponent,CGComponent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.forAppOnly()", { CGConfigureOption.forAppOnly } as @Sendable () -> CGConfigureOption)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.forAppOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.rawValue(CGConfigureOption)", { $0.rawValue } as @Sendable (CGConfigureOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.rawValue(CGConfigureOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.init(rawValue:UInt32)", { CGConfigureOption(rawValue: $0) } as @Sendable (UInt32) -> CGConfigureOption)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.!=(CGConfigureOption,CGConfigureOption)", { $0 != $1 } as @Sendable (CGConfigureOption, CGConfigureOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.!=(CGConfigureOption,CGConfigureOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.forSession()", { CGConfigureOption.forSession } as @Sendable () -> CGConfigureOption)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.forSession()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.rawValue(CGConfigureOption)", { $0.rawValue } as @Sendable (CGConfigureOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.rawValue(CGConfigureOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.init(rawValue:UInt32)", { CGConfigureOption(rawValue: $0) } as @Sendable (UInt32) -> CGConfigureOption)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.!=(CGConfigureOption,CGConfigureOption)", { $0 != $1 } as @Sendable (CGConfigureOption, CGConfigureOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.!=(CGConfigureOption,CGConfigureOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.permanently()", { CGConfigureOption.permanently } as @Sendable () -> CGConfigureOption)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.permanently()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.rawValue(CGConfigureOption)", { $0.rawValue } as @Sendable (CGConfigureOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.rawValue(CGConfigureOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.init(rawValue:UInt32)", { CGConfigureOption(rawValue: $0) } as @Sendable (UInt32) -> CGConfigureOption)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGConfigureOption.!=(CGConfigureOption,CGConfigureOption)", { $0 != $1 } as @Sendable (CGConfigureOption, CGConfigureOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGConfigureOption.!=(CGConfigureOption,CGConfigureOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.addFlag()", { CGDisplayChangeSummaryFlags.addFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.addFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.beginConfigurationFlag()", { CGDisplayChangeSummaryFlags.beginConfigurationFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.beginConfigurationFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.desktopShapeChangedFlag()", { CGDisplayChangeSummaryFlags.desktopShapeChangedFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.desktopShapeChangedFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.disabledFlag()", { CGDisplayChangeSummaryFlags.disabledFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.disabledFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.enabledFlag()", { CGDisplayChangeSummaryFlags.enabledFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.enabledFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.mirrorFlag()", { CGDisplayChangeSummaryFlags.mirrorFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.mirrorFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.movedFlag()", { CGDisplayChangeSummaryFlags.movedFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.movedFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.removeFlag()", { CGDisplayChangeSummaryFlags.removeFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.removeFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.setMainFlag()", { CGDisplayChangeSummaryFlags.setMainFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.setMainFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.setModeFlag()", { CGDisplayChangeSummaryFlags.setModeFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.setModeFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.unMirrorFlag()", { CGDisplayChangeSummaryFlags.unMirrorFlag } as @Sendable () -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.unMirrorFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)", { CGDisplayChangeSummaryFlags(rawValue: $0) } as @Sendable (UInt32) -> CGDisplayChangeSummaryFlags)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)", { $0 != $1 } as @Sendable (CGDisplayChangeSummaryFlags, CGDisplayChangeSummaryFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayChangeSummaryFlags.!=(CGDisplayChangeSummaryFlags,CGDisplayChangeSummaryFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.frameBlank()", { CGDisplayStreamFrameStatus.frameBlank } as @Sendable () -> CGDisplayStreamFrameStatus)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.frameBlank()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)", { $0.rawValue } as @Sendable (CGDisplayStreamFrameStatus) -> Int32)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.init(rawValue:Int32)", { CGDisplayStreamFrameStatus(rawValue: $0) } as @Sendable (Int32) -> CGDisplayStreamFrameStatus?)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.!=(CGDisplayStreamFrameStatus,CGDisplayStreamFrameStatus)", { $0 != $1 } as @Sendable (CGDisplayStreamFrameStatus, CGDisplayStreamFrameStatus) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.!=(CGDisplayStreamFrameStatus,CGDisplayStreamFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.frameComplete()", { CGDisplayStreamFrameStatus.frameComplete } as @Sendable () -> CGDisplayStreamFrameStatus)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.frameComplete()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)", { $0.rawValue } as @Sendable (CGDisplayStreamFrameStatus) -> Int32)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.init(rawValue:Int32)", { CGDisplayStreamFrameStatus(rawValue: $0) } as @Sendable (Int32) -> CGDisplayStreamFrameStatus?)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.!=(CGDisplayStreamFrameStatus,CGDisplayStreamFrameStatus)", { $0 != $1 } as @Sendable (CGDisplayStreamFrameStatus, CGDisplayStreamFrameStatus) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.!=(CGDisplayStreamFrameStatus,CGDisplayStreamFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.frameIdle()", { CGDisplayStreamFrameStatus.frameIdle } as @Sendable () -> CGDisplayStreamFrameStatus)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.frameIdle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)", { $0.rawValue } as @Sendable (CGDisplayStreamFrameStatus) -> Int32)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.init(rawValue:Int32)", { CGDisplayStreamFrameStatus(rawValue: $0) } as @Sendable (Int32) -> CGDisplayStreamFrameStatus?)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.!=(CGDisplayStreamFrameStatus,CGDisplayStreamFrameStatus)", { $0 != $1 } as @Sendable (CGDisplayStreamFrameStatus, CGDisplayStreamFrameStatus) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.!=(CGDisplayStreamFrameStatus,CGDisplayStreamFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.stopped()", { CGDisplayStreamFrameStatus.stopped } as @Sendable () -> CGDisplayStreamFrameStatus)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.stopped()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)", { $0.rawValue } as @Sendable (CGDisplayStreamFrameStatus) -> Int32)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.init(rawValue:Int32)", { CGDisplayStreamFrameStatus(rawValue: $0) } as @Sendable (Int32) -> CGDisplayStreamFrameStatus?)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamFrameStatus.!=(CGDisplayStreamFrameStatus,CGDisplayStreamFrameStatus)", { $0 != $1 } as @Sendable (CGDisplayStreamFrameStatus, CGDisplayStreamFrameStatus) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamFrameStatus.!=(CGDisplayStreamFrameStatus,CGDisplayStreamFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.dirtyRects()", { CGDisplayStreamUpdateRectType.dirtyRects } as @Sendable () -> CGDisplayStreamUpdateRectType)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.dirtyRects()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)", { $0.rawValue } as @Sendable (CGDisplayStreamUpdateRectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.init(rawValue:Int32)", { CGDisplayStreamUpdateRectType(rawValue: $0) } as @Sendable (Int32) -> CGDisplayStreamUpdateRectType?)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.!=(CGDisplayStreamUpdateRectType,CGDisplayStreamUpdateRectType)", { $0 != $1 } as @Sendable (CGDisplayStreamUpdateRectType, CGDisplayStreamUpdateRectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.!=(CGDisplayStreamUpdateRectType,CGDisplayStreamUpdateRectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.movedRects()", { CGDisplayStreamUpdateRectType.movedRects } as @Sendable () -> CGDisplayStreamUpdateRectType)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.movedRects()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)", { $0.rawValue } as @Sendable (CGDisplayStreamUpdateRectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.init(rawValue:Int32)", { CGDisplayStreamUpdateRectType(rawValue: $0) } as @Sendable (Int32) -> CGDisplayStreamUpdateRectType?)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.!=(CGDisplayStreamUpdateRectType,CGDisplayStreamUpdateRectType)", { $0 != $1 } as @Sendable (CGDisplayStreamUpdateRectType, CGDisplayStreamUpdateRectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.!=(CGDisplayStreamUpdateRectType,CGDisplayStreamUpdateRectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.reducedDirtyRects()", { CGDisplayStreamUpdateRectType.reducedDirtyRects } as @Sendable () -> CGDisplayStreamUpdateRectType)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.reducedDirtyRects()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)", { $0.rawValue } as @Sendable (CGDisplayStreamUpdateRectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.init(rawValue:Int32)", { CGDisplayStreamUpdateRectType(rawValue: $0) } as @Sendable (Int32) -> CGDisplayStreamUpdateRectType?)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.!=(CGDisplayStreamUpdateRectType,CGDisplayStreamUpdateRectType)", { $0 != $1 } as @Sendable (CGDisplayStreamUpdateRectType, CGDisplayStreamUpdateRectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.!=(CGDisplayStreamUpdateRectType,CGDisplayStreamUpdateRectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.refreshedRects()", { CGDisplayStreamUpdateRectType.refreshedRects } as @Sendable () -> CGDisplayStreamUpdateRectType)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.refreshedRects()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)", { $0.rawValue } as @Sendable (CGDisplayStreamUpdateRectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.init(rawValue:Int32)", { CGDisplayStreamUpdateRectType(rawValue: $0) } as @Sendable (Int32) -> CGDisplayStreamUpdateRectType?)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGDisplayStreamUpdateRectType.!=(CGDisplayStreamUpdateRectType,CGDisplayStreamUpdateRectType)", { $0 != $1 } as @Sendable (CGDisplayStreamUpdateRectType, CGDisplayStreamUpdateRectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGDisplayStreamUpdateRectType.!=(CGDisplayStreamUpdateRectType,CGDisplayStreamUpdateRectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.cannotComplete()", { CGError.cannotComplete } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.cannotComplete()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.failure()", { CGError.failure } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.failure()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.illegalArgument()", { CGError.illegalArgument } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.illegalArgument()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.invalidConnection()", { CGError.invalidConnection } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.invalidConnection()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.invalidContext()", { CGError.invalidContext } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.invalidContext()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.invalidOperation()", { CGError.invalidOperation } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.invalidOperation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.noneAvailable()", { CGError.noneAvailable } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.noneAvailable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.notImplemented()", { CGError.notImplemented } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.notImplemented()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rangeCheck()", { CGError.rangeCheck } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.rangeCheck()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.success()", { CGError.success } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.success()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.typeCheck()", { CGError.typeCheck } as @Sendable () -> CGError)
    } else {
        try обработать("CoreGraphics.CGError.typeCheck()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.rawValue(CGError)", { $0.rawValue } as @Sendable (CGError) -> Int32)
    } else {
        try обработать("CoreGraphics.CGError.rawValue(CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.init(rawValue:Int32)", { CGError(rawValue: $0) } as @Sendable (Int32) -> CGError?)
    } else {
        try обработать("CoreGraphics.CGError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGError.!=(CGError,CGError)", { $0 != $1 } as @Sendable (CGError, CGError) -> Bool)
    } else {
        try обработать("CoreGraphics.CGError.!=(CGError,CGError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть720(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventSourceGroupID()", { CGEventField.eventSourceGroupID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventSourceGroupID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventSourceStateID()", { CGEventField.eventSourceStateID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventSourceStateID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventSourceUnixProcessID()", { CGEventField.eventSourceUnixProcessID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventSourceUnixProcessID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventSourceUserData()", { CGEventField.eventSourceUserData } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventSourceUserData()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventSourceUserID()", { CGEventField.eventSourceUserID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventSourceUserID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventTargetProcessSerialNumber()", { CGEventField.eventTargetProcessSerialNumber } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventTargetProcessSerialNumber()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventTargetUnixProcessID()", { CGEventField.eventTargetUnixProcessID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventTargetUnixProcessID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть768(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventUnacceleratedPointerMovementX()", { CGEventField.eventUnacceleratedPointerMovementX } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventUnacceleratedPointerMovementX()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.eventUnacceleratedPointerMovementY()", { CGEventField.eventUnacceleratedPointerMovementY } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.eventUnacceleratedPointerMovementY()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.keyboardEventAutorepeat()", { CGEventField.keyboardEventAutorepeat } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.keyboardEventAutorepeat()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.keyboardEventKeyboardType()", { CGEventField.keyboardEventKeyboardType } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.keyboardEventKeyboardType()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.keyboardEventKeycode()", { CGEventField.keyboardEventKeycode } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.keyboardEventKeycode()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventButtonNumber()", { CGEventField.mouseEventButtonNumber } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventButtonNumber()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventClickState()", { CGEventField.mouseEventClickState } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventClickState()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть816(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventDeltaX()", { CGEventField.mouseEventDeltaX } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventDeltaX()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventDeltaY()", { CGEventField.mouseEventDeltaY } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventDeltaY()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventInstantMouser()", { CGEventField.mouseEventInstantMouser } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventInstantMouser()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventNumber()", { CGEventField.mouseEventNumber } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventNumber()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventPressure()", { CGEventField.mouseEventPressure } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventPressure()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventSubtype()", { CGEventField.mouseEventSubtype } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventSubtype()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventWindowUnderMousePointer()", { CGEventField.mouseEventWindowUnderMousePointer } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventWindowUnderMousePointer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть864(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.mouseEventWindowUnderMousePointerThatCanHandleThisEvent()", { CGEventField.mouseEventWindowUnderMousePointerThatCanHandleThisEvent } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.mouseEventWindowUnderMousePointerThatCanHandleThisEvent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventAcceleratedDeltaAxis1()", { CGEventField.scrollWheelEventAcceleratedDeltaAxis1 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventAcceleratedDeltaAxis1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventAcceleratedDeltaAxis2()", { CGEventField.scrollWheelEventAcceleratedDeltaAxis2 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventAcceleratedDeltaAxis2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventDeltaAxis1()", { CGEventField.scrollWheelEventDeltaAxis1 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventDeltaAxis1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventDeltaAxis2()", { CGEventField.scrollWheelEventDeltaAxis2 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventDeltaAxis2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventDeltaAxis3()", { CGEventField.scrollWheelEventDeltaAxis3 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventDeltaAxis3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventFixedPtDeltaAxis1()", { CGEventField.scrollWheelEventFixedPtDeltaAxis1 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventFixedPtDeltaAxis1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть912(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventFixedPtDeltaAxis2()", { CGEventField.scrollWheelEventFixedPtDeltaAxis2 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventFixedPtDeltaAxis2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventFixedPtDeltaAxis3()", { CGEventField.scrollWheelEventFixedPtDeltaAxis3 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventFixedPtDeltaAxis3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventInstantMouser()", { CGEventField.scrollWheelEventInstantMouser } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventInstantMouser()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventIsContinuous()", { CGEventField.scrollWheelEventIsContinuous } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventIsContinuous()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventMomentumOptionPhase()", { CGEventField.scrollWheelEventMomentumOptionPhase } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventMomentumOptionPhase()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventMomentumPhase()", { CGEventField.scrollWheelEventMomentumPhase } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventMomentumPhase()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть960(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventPointDeltaAxis1()", { CGEventField.scrollWheelEventPointDeltaAxis1 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventPointDeltaAxis1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventPointDeltaAxis2()", { CGEventField.scrollWheelEventPointDeltaAxis2 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventPointDeltaAxis2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventPointDeltaAxis3()", { CGEventField.scrollWheelEventPointDeltaAxis3 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventPointDeltaAxis3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventRawDeltaAxis1()", { CGEventField.scrollWheelEventRawDeltaAxis1 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventRawDeltaAxis1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventRawDeltaAxis2()", { CGEventField.scrollWheelEventRawDeltaAxis2 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventRawDeltaAxis2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventScrollCount()", { CGEventField.scrollWheelEventScrollCount } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventScrollCount()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.scrollWheelEventScrollPhase()", { CGEventField.scrollWheelEventScrollPhase } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.scrollWheelEventScrollPhase()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1008(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventDeviceID()", { CGEventField.tabletEventDeviceID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventDeviceID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventPointButtons()", { CGEventField.tabletEventPointButtons } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventPointButtons()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventPointPressure()", { CGEventField.tabletEventPointPressure } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventPointPressure()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventPointX()", { CGEventField.tabletEventPointX } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventPointX()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventPointY()", { CGEventField.tabletEventPointY } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventPointY()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventPointZ()", { CGEventField.tabletEventPointZ } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventPointZ()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventRotation()", { CGEventField.tabletEventRotation } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventRotation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть1056(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventTangentialPressure()", { CGEventField.tabletEventTangentialPressure } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventTangentialPressure()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventTiltX()", { CGEventField.tabletEventTiltX } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventTiltX()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventTiltY()", { CGEventField.tabletEventTiltY } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventTiltY()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventVendor1()", { CGEventField.tabletEventVendor1 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventVendor1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventVendor2()", { CGEventField.tabletEventVendor2 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventVendor2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletEventVendor3()", { CGEventField.tabletEventVendor3 } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletEventVendor3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventCapabilityMask()", { CGEventField.tabletProximityEventCapabilityMask } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventCapabilityMask()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1104(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventDeviceID()", { CGEventField.tabletProximityEventDeviceID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventDeviceID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventEnterProximity()", { CGEventField.tabletProximityEventEnterProximity } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventEnterProximity()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventPointerID()", { CGEventField.tabletProximityEventPointerID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventPointerID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventPointerType()", { CGEventField.tabletProximityEventPointerType } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventPointerType()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventSystemTabletID()", { CGEventField.tabletProximityEventSystemTabletID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventSystemTabletID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventTabletID()", { CGEventField.tabletProximityEventTabletID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventTabletID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventVendorID()", { CGEventField.tabletProximityEventVendorID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventVendorID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1152(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventVendorPointerSerialNumber()", { CGEventField.tabletProximityEventVendorPointerSerialNumber } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventVendorPointerSerialNumber()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventVendorPointerType()", { CGEventField.tabletProximityEventVendorPointerType } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventVendorPointerType()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.tabletProximityEventVendorUniqueID()", { CGEventField.tabletProximityEventVendorUniqueID } as @Sendable () -> CGEventField)
    } else {
        try обработать("CoreGraphics.CGEventField.tabletProximityEventVendorUniqueID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.rawValue(CGEventField)", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventField.rawValue(CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.init(rawValue:UInt32)", { CGEventField(rawValue: $0) } as @Sendable (UInt32) -> CGEventField?)
    } else {
        try обработать("CoreGraphics.CGEventField.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventField.!=(CGEventField,CGEventField)", { $0 != $1 } as @Sendable (CGEventField, CGEventField) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventField.!=(CGEventField,CGEventField)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.permitLocalKeyboardEvents()", { CGEventFilterMask.permitLocalKeyboardEvents } as @Sendable () -> CGEventFilterMask)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.permitLocalKeyboardEvents()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.rawValue(CGEventFilterMask)", { $0.rawValue } as @Sendable (CGEventFilterMask) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.rawValue(CGEventFilterMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.init(rawValue:UInt32)", { CGEventFilterMask(rawValue: $0) } as @Sendable (UInt32) -> CGEventFilterMask)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.!=(CGEventFilterMask,CGEventFilterMask)", { $0 != $1 } as @Sendable (CGEventFilterMask, CGEventFilterMask) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.!=(CGEventFilterMask,CGEventFilterMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.permitLocalMouseEvents()", { CGEventFilterMask.permitLocalMouseEvents } as @Sendable () -> CGEventFilterMask)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.permitLocalMouseEvents()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.rawValue(CGEventFilterMask)", { $0.rawValue } as @Sendable (CGEventFilterMask) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.rawValue(CGEventFilterMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.init(rawValue:UInt32)", { CGEventFilterMask(rawValue: $0) } as @Sendable (UInt32) -> CGEventFilterMask)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.!=(CGEventFilterMask,CGEventFilterMask)", { $0 != $1 } as @Sendable (CGEventFilterMask, CGEventFilterMask) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.!=(CGEventFilterMask,CGEventFilterMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.permitSystemDefinedEvents()", { CGEventFilterMask.permitSystemDefinedEvents } as @Sendable () -> CGEventFilterMask)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.permitSystemDefinedEvents()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.rawValue(CGEventFilterMask)", { $0.rawValue } as @Sendable (CGEventFilterMask) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.rawValue(CGEventFilterMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.init(rawValue:UInt32)", { CGEventFilterMask(rawValue: $0) } as @Sendable (UInt32) -> CGEventFilterMask)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFilterMask.!=(CGEventFilterMask,CGEventFilterMask)", { $0 != $1 } as @Sendable (CGEventFilterMask, CGEventFilterMask) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFilterMask.!=(CGEventFilterMask,CGEventFilterMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskAlphaShift()", { CGEventFlags.maskAlphaShift } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskAlphaShift()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1200(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskAlternate()", { CGEventFlags.maskAlternate } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskAlternate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskCommand()", { CGEventFlags.maskCommand } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskCommand()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskControl()", { CGEventFlags.maskControl } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskControl()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskHelp()", { CGEventFlags.maskHelp } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskHelp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskNonCoalesced()", { CGEventFlags.maskNonCoalesced } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskNonCoalesced()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskNumericPad()", { CGEventFlags.maskNumericPad } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskNumericPad()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskSecondaryFn()", { CGEventFlags.maskSecondaryFn } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskSecondaryFn()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1248(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.maskShift()", { CGEventFlags.maskShift } as @Sendable () -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.maskShift()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
    } else {
        try обработать("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.init(rawValue:UInt64)", { CGEventFlags(rawValue: $0) } as @Sendable (UInt64) -> CGEventFlags)
    } else {
        try обработать("CoreGraphics.CGEventFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)", { $0 != $1 } as @Sendable (CGEventFlags, CGEventFlags) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventFlags.!=(CGEventFlags,CGEventFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.defaultType()", { CGEventMouseSubtype.defaultType } as @Sendable () -> CGEventMouseSubtype)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.defaultType()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.rawValue(CGEventMouseSubtype)", { $0.rawValue } as @Sendable (CGEventMouseSubtype) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.rawValue(CGEventMouseSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.init(rawValue:UInt32)", { CGEventMouseSubtype(rawValue: $0) } as @Sendable (UInt32) -> CGEventMouseSubtype?)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.!=(CGEventMouseSubtype,CGEventMouseSubtype)", { $0 != $1 } as @Sendable (CGEventMouseSubtype, CGEventMouseSubtype) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.!=(CGEventMouseSubtype,CGEventMouseSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.tabletPoint()", { CGEventMouseSubtype.tabletPoint } as @Sendable () -> CGEventMouseSubtype)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.tabletPoint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.rawValue(CGEventMouseSubtype)", { $0.rawValue } as @Sendable (CGEventMouseSubtype) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.rawValue(CGEventMouseSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.init(rawValue:UInt32)", { CGEventMouseSubtype(rawValue: $0) } as @Sendable (UInt32) -> CGEventMouseSubtype?)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.!=(CGEventMouseSubtype,CGEventMouseSubtype)", { $0 != $1 } as @Sendable (CGEventMouseSubtype, CGEventMouseSubtype) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.!=(CGEventMouseSubtype,CGEventMouseSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.tabletProximity()", { CGEventMouseSubtype.tabletProximity } as @Sendable () -> CGEventMouseSubtype)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.tabletProximity()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.rawValue(CGEventMouseSubtype)", { $0.rawValue } as @Sendable (CGEventMouseSubtype) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.rawValue(CGEventMouseSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.init(rawValue:UInt32)", { CGEventMouseSubtype(rawValue: $0) } as @Sendable (UInt32) -> CGEventMouseSubtype?)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventMouseSubtype.!=(CGEventMouseSubtype,CGEventMouseSubtype)", { $0 != $1 } as @Sendable (CGEventMouseSubtype, CGEventMouseSubtype) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventMouseSubtype.!=(CGEventMouseSubtype,CGEventMouseSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.combinedSessionState()", { CGEventSourceStateID.combinedSessionState } as @Sendable () -> CGEventSourceStateID)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.combinedSessionState()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.rawValue(CGEventSourceStateID)", { $0.rawValue } as @Sendable (CGEventSourceStateID) -> Int32)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.rawValue(CGEventSourceStateID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.init(rawValue:Int32)", { CGEventSourceStateID(rawValue: $0) } as @Sendable (Int32) -> CGEventSourceStateID?)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.!=(CGEventSourceStateID,CGEventSourceStateID)", { $0 != $1 } as @Sendable (CGEventSourceStateID, CGEventSourceStateID) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.!=(CGEventSourceStateID,CGEventSourceStateID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.hidSystemState()", { CGEventSourceStateID.hidSystemState } as @Sendable () -> CGEventSourceStateID)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.hidSystemState()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.rawValue(CGEventSourceStateID)", { $0.rawValue } as @Sendable (CGEventSourceStateID) -> Int32)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.rawValue(CGEventSourceStateID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.init(rawValue:Int32)", { CGEventSourceStateID(rawValue: $0) } as @Sendable (Int32) -> CGEventSourceStateID?)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.!=(CGEventSourceStateID,CGEventSourceStateID)", { $0 != $1 } as @Sendable (CGEventSourceStateID, CGEventSourceStateID) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.!=(CGEventSourceStateID,CGEventSourceStateID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1296(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.privateState()", { CGEventSourceStateID.privateState } as @Sendable () -> CGEventSourceStateID)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.privateState()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.rawValue(CGEventSourceStateID)", { $0.rawValue } as @Sendable (CGEventSourceStateID) -> Int32)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.rawValue(CGEventSourceStateID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.init(rawValue:Int32)", { CGEventSourceStateID(rawValue: $0) } as @Sendable (Int32) -> CGEventSourceStateID?)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSourceStateID.!=(CGEventSourceStateID,CGEventSourceStateID)", { $0 != $1 } as @Sendable (CGEventSourceStateID, CGEventSourceStateID) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventSourceStateID.!=(CGEventSourceStateID,CGEventSourceStateID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.eventSuppressionStateRemoteMouseDrag()", { CGEventSuppressionState.eventSuppressionStateRemoteMouseDrag } as @Sendable () -> CGEventSuppressionState)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.eventSuppressionStateRemoteMouseDrag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.rawValue(CGEventSuppressionState)", { $0.rawValue } as @Sendable (CGEventSuppressionState) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.rawValue(CGEventSuppressionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.init(rawValue:UInt32)", { CGEventSuppressionState(rawValue: $0) } as @Sendable (UInt32) -> CGEventSuppressionState?)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.!=(CGEventSuppressionState,CGEventSuppressionState)", { $0 != $1 } as @Sendable (CGEventSuppressionState, CGEventSuppressionState) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.!=(CGEventSuppressionState,CGEventSuppressionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.eventSuppressionStateSuppressionInterval()", { CGEventSuppressionState.eventSuppressionStateSuppressionInterval } as @Sendable () -> CGEventSuppressionState)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.eventSuppressionStateSuppressionInterval()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.rawValue(CGEventSuppressionState)", { $0.rawValue } as @Sendable (CGEventSuppressionState) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.rawValue(CGEventSuppressionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.init(rawValue:UInt32)", { CGEventSuppressionState(rawValue: $0) } as @Sendable (UInt32) -> CGEventSuppressionState?)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.!=(CGEventSuppressionState,CGEventSuppressionState)", { $0 != $1 } as @Sendable (CGEventSuppressionState, CGEventSuppressionState) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.!=(CGEventSuppressionState,CGEventSuppressionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.numberOfEventSuppressionStates()", { CGEventSuppressionState.numberOfEventSuppressionStates } as @Sendable () -> CGEventSuppressionState)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.numberOfEventSuppressionStates()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.rawValue(CGEventSuppressionState)", { $0.rawValue } as @Sendable (CGEventSuppressionState) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.rawValue(CGEventSuppressionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.init(rawValue:UInt32)", { CGEventSuppressionState(rawValue: $0) } as @Sendable (UInt32) -> CGEventSuppressionState?)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventSuppressionState.!=(CGEventSuppressionState,CGEventSuppressionState)", { $0 != $1 } as @Sendable (CGEventSuppressionState, CGEventSuppressionState) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventSuppressionState.!=(CGEventSuppressionState,CGEventSuppressionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.cgAnnotatedSessionEventTap()", { CGEventTapLocation.cgAnnotatedSessionEventTap } as @Sendable () -> CGEventTapLocation)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.cgAnnotatedSessionEventTap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.rawValue(CGEventTapLocation)", { $0.rawValue } as @Sendable (CGEventTapLocation) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.rawValue(CGEventTapLocation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.init(rawValue:UInt32)", { CGEventTapLocation(rawValue: $0) } as @Sendable (UInt32) -> CGEventTapLocation?)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.!=(CGEventTapLocation,CGEventTapLocation)", { $0 != $1 } as @Sendable (CGEventTapLocation, CGEventTapLocation) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.!=(CGEventTapLocation,CGEventTapLocation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.cgSessionEventTap()", { CGEventTapLocation.cgSessionEventTap } as @Sendable () -> CGEventTapLocation)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.cgSessionEventTap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.rawValue(CGEventTapLocation)", { $0.rawValue } as @Sendable (CGEventTapLocation) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.rawValue(CGEventTapLocation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.init(rawValue:UInt32)", { CGEventTapLocation(rawValue: $0) } as @Sendable (UInt32) -> CGEventTapLocation?)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.!=(CGEventTapLocation,CGEventTapLocation)", { $0 != $1 } as @Sendable (CGEventTapLocation, CGEventTapLocation) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.!=(CGEventTapLocation,CGEventTapLocation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.cghidEventTap()", { CGEventTapLocation.cghidEventTap } as @Sendable () -> CGEventTapLocation)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.cghidEventTap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.rawValue(CGEventTapLocation)", { $0.rawValue } as @Sendable (CGEventTapLocation) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.rawValue(CGEventTapLocation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.init(rawValue:UInt32)", { CGEventTapLocation(rawValue: $0) } as @Sendable (UInt32) -> CGEventTapLocation?)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapLocation.!=(CGEventTapLocation,CGEventTapLocation)", { $0 != $1 } as @Sendable (CGEventTapLocation, CGEventTapLocation) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventTapLocation.!=(CGEventTapLocation,CGEventTapLocation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1344(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapOptions.defaultTap()", { CGEventTapOptions.defaultTap } as @Sendable () -> CGEventTapOptions)
    } else {
        try обработать("CoreGraphics.CGEventTapOptions.defaultTap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapOptions.rawValue(CGEventTapOptions)", { $0.rawValue } as @Sendable (CGEventTapOptions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventTapOptions.rawValue(CGEventTapOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapOptions.init(rawValue:UInt32)", { CGEventTapOptions(rawValue: $0) } as @Sendable (UInt32) -> CGEventTapOptions?)
    } else {
        try обработать("CoreGraphics.CGEventTapOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapOptions.!=(CGEventTapOptions,CGEventTapOptions)", { $0 != $1 } as @Sendable (CGEventTapOptions, CGEventTapOptions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventTapOptions.!=(CGEventTapOptions,CGEventTapOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapOptions.listenOnly()", { CGEventTapOptions.listenOnly } as @Sendable () -> CGEventTapOptions)
    } else {
        try обработать("CoreGraphics.CGEventTapOptions.listenOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapOptions.rawValue(CGEventTapOptions)", { $0.rawValue } as @Sendable (CGEventTapOptions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventTapOptions.rawValue(CGEventTapOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapOptions.init(rawValue:UInt32)", { CGEventTapOptions(rawValue: $0) } as @Sendable (UInt32) -> CGEventTapOptions?)
    } else {
        try обработать("CoreGraphics.CGEventTapOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapOptions.!=(CGEventTapOptions,CGEventTapOptions)", { $0 != $1 } as @Sendable (CGEventTapOptions, CGEventTapOptions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventTapOptions.!=(CGEventTapOptions,CGEventTapOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapPlacement.headInsertEventTap()", { CGEventTapPlacement.headInsertEventTap } as @Sendable () -> CGEventTapPlacement)
    } else {
        try обработать("CoreGraphics.CGEventTapPlacement.headInsertEventTap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapPlacement.rawValue(CGEventTapPlacement)", { $0.rawValue } as @Sendable (CGEventTapPlacement) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventTapPlacement.rawValue(CGEventTapPlacement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapPlacement.init(rawValue:UInt32)", { CGEventTapPlacement(rawValue: $0) } as @Sendable (UInt32) -> CGEventTapPlacement?)
    } else {
        try обработать("CoreGraphics.CGEventTapPlacement.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapPlacement.!=(CGEventTapPlacement,CGEventTapPlacement)", { $0 != $1 } as @Sendable (CGEventTapPlacement, CGEventTapPlacement) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventTapPlacement.!=(CGEventTapPlacement,CGEventTapPlacement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapPlacement.tailAppendEventTap()", { CGEventTapPlacement.tailAppendEventTap } as @Sendable () -> CGEventTapPlacement)
    } else {
        try обработать("CoreGraphics.CGEventTapPlacement.tailAppendEventTap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapPlacement.rawValue(CGEventTapPlacement)", { $0.rawValue } as @Sendable (CGEventTapPlacement) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventTapPlacement.rawValue(CGEventTapPlacement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapPlacement.init(rawValue:UInt32)", { CGEventTapPlacement(rawValue: $0) } as @Sendable (UInt32) -> CGEventTapPlacement?)
    } else {
        try обработать("CoreGraphics.CGEventTapPlacement.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventTapPlacement.!=(CGEventTapPlacement,CGEventTapPlacement)", { $0 != $1 } as @Sendable (CGEventTapPlacement, CGEventTapPlacement) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventTapPlacement.!=(CGEventTapPlacement,CGEventTapPlacement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.flagsChanged()", { CGEventType.flagsChanged } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.flagsChanged()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.keyDown()", { CGEventType.keyDown } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.keyDown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.keyUp()", { CGEventType.keyUp } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.keyUp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть1392(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.leftMouseDown()", { CGEventType.leftMouseDown } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.leftMouseDown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.leftMouseDragged()", { CGEventType.leftMouseDragged } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.leftMouseDragged()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.leftMouseUp()", { CGEventType.leftMouseUp } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.leftMouseUp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.mouseMoved()", { CGEventType.mouseMoved } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.mouseMoved()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.null()", { CGEventType.null } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.null()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.otherMouseDown()", { CGEventType.otherMouseDown } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.otherMouseDown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.otherMouseDragged()", { CGEventType.otherMouseDragged } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.otherMouseDragged()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1440(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.otherMouseUp()", { CGEventType.otherMouseUp } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.otherMouseUp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rightMouseDown()", { CGEventType.rightMouseDown } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.rightMouseDown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rightMouseDragged()", { CGEventType.rightMouseDragged } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.rightMouseDragged()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rightMouseUp()", { CGEventType.rightMouseUp } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.rightMouseUp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.scrollWheel()", { CGEventType.scrollWheel } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.scrollWheel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.tabletPointer()", { CGEventType.tabletPointer } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.tabletPointer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.tabletProximity()", { CGEventType.tabletProximity } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.tabletProximity()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1488(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.tapDisabledByTimeout()", { CGEventType.tapDisabledByTimeout } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.tapDisabledByTimeout()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.tapDisabledByUserInput()", { CGEventType.tapDisabledByUserInput } as @Sendable () -> CGEventType)
    } else {
        try обработать("CoreGraphics.CGEventType.tapDisabledByUserInput()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.rawValue(CGEventType)", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGEventType.rawValue(CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.init(rawValue:UInt32)", { CGEventType(rawValue: $0) } as @Sendable (UInt32) -> CGEventType?)
    } else {
        try обработать("CoreGraphics.CGEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGEventType.!=(CGEventType,CGEventType)", { $0 != $1 } as @Sendable (CGEventType, CGEventType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGEventType.!=(CGEventType,CGEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.type1()", { CGFontPostScriptFormat.type1 } as @Sendable () -> CGFontPostScriptFormat)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.type1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.rawValue(CGFontPostScriptFormat)", { $0.rawValue } as @Sendable (CGFontPostScriptFormat) -> Int32)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.rawValue(CGFontPostScriptFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.init(rawValue:Int32)", { CGFontPostScriptFormat(rawValue: $0) } as @Sendable (Int32) -> CGFontPostScriptFormat?)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.!=(CGFontPostScriptFormat,CGFontPostScriptFormat)", { $0 != $1 } as @Sendable (CGFontPostScriptFormat, CGFontPostScriptFormat) -> Bool)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.!=(CGFontPostScriptFormat,CGFontPostScriptFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.type3()", { CGFontPostScriptFormat.type3 } as @Sendable () -> CGFontPostScriptFormat)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.type3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.rawValue(CGFontPostScriptFormat)", { $0.rawValue } as @Sendable (CGFontPostScriptFormat) -> Int32)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.rawValue(CGFontPostScriptFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.init(rawValue:Int32)", { CGFontPostScriptFormat(rawValue: $0) } as @Sendable (Int32) -> CGFontPostScriptFormat?)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.!=(CGFontPostScriptFormat,CGFontPostScriptFormat)", { $0 != $1 } as @Sendable (CGFontPostScriptFormat, CGFontPostScriptFormat) -> Bool)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.!=(CGFontPostScriptFormat,CGFontPostScriptFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.type42()", { CGFontPostScriptFormat.type42 } as @Sendable () -> CGFontPostScriptFormat)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.type42()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.rawValue(CGFontPostScriptFormat)", { $0.rawValue } as @Sendable (CGFontPostScriptFormat) -> Int32)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.rawValue(CGFontPostScriptFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.init(rawValue:Int32)", { CGFontPostScriptFormat(rawValue: $0) } as @Sendable (Int32) -> CGFontPostScriptFormat?)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGFontPostScriptFormat.!=(CGFontPostScriptFormat,CGFontPostScriptFormat)", { $0 != $1 } as @Sendable (CGFontPostScriptFormat, CGFontPostScriptFormat) -> Bool)
    } else {
        try обработать("CoreGraphics.CGFontPostScriptFormat.!=(CGFontPostScriptFormat,CGFontPostScriptFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.began()", { CGGesturePhase.began } as @Sendable () -> CGGesturePhase)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.began()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)", { $0.rawValue } as @Sendable (CGGesturePhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.init(rawValue:UInt32)", { CGGesturePhase(rawValue: $0) } as @Sendable (UInt32) -> CGGesturePhase?)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)", { $0 != $1 } as @Sendable (CGGesturePhase, CGGesturePhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.cancelled()", { CGGesturePhase.cancelled } as @Sendable () -> CGGesturePhase)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.cancelled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)", { $0.rawValue } as @Sendable (CGGesturePhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1536(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.init(rawValue:UInt32)", { CGGesturePhase(rawValue: $0) } as @Sendable (UInt32) -> CGGesturePhase?)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)", { $0 != $1 } as @Sendable (CGGesturePhase, CGGesturePhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.changed()", { CGGesturePhase.changed } as @Sendable () -> CGGesturePhase)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.changed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)", { $0.rawValue } as @Sendable (CGGesturePhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.init(rawValue:UInt32)", { CGGesturePhase(rawValue: $0) } as @Sendable (UInt32) -> CGGesturePhase?)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)", { $0 != $1 } as @Sendable (CGGesturePhase, CGGesturePhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.ended()", { CGGesturePhase.ended } as @Sendable () -> CGGesturePhase)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.ended()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)", { $0.rawValue } as @Sendable (CGGesturePhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.init(rawValue:UInt32)", { CGGesturePhase(rawValue: $0) } as @Sendable (UInt32) -> CGGesturePhase?)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)", { $0 != $1 } as @Sendable (CGGesturePhase, CGGesturePhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.mayBegin()", { CGGesturePhase.mayBegin } as @Sendable () -> CGGesturePhase)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.mayBegin()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)", { $0.rawValue } as @Sendable (CGGesturePhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.init(rawValue:UInt32)", { CGGesturePhase(rawValue: $0) } as @Sendable (UInt32) -> CGGesturePhase?)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)", { $0 != $1 } as @Sendable (CGGesturePhase, CGGesturePhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.none()", { CGGesturePhase.none } as @Sendable () -> CGGesturePhase)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)", { $0.rawValue } as @Sendable (CGGesturePhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.init(rawValue:UInt32)", { CGGesturePhase(rawValue: $0) } as @Sendable (UInt32) -> CGGesturePhase?)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)", { $0 != $1 } as @Sendable (CGGesturePhase, CGGesturePhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGGesturePhase.!=(CGGesturePhase,CGGesturePhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGlyphDeprecatedEnum.init(rawValue:Int32)", { CGGlyphDeprecatedEnum(rawValue: $0) } as @Sendable (Int32) -> CGGlyphDeprecatedEnum?)
    } else {
        try обработать("CoreGraphics.CGGlyphDeprecatedEnum.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGlyphDeprecatedEnum.rawValue(CGGlyphDeprecatedEnum)", { $0.rawValue } as @Sendable (CGGlyphDeprecatedEnum) -> Int32)
    } else {
        try обработать("CoreGraphics.CGGlyphDeprecatedEnum.rawValue(CGGlyphDeprecatedEnum)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGradientDrawingOptions.drawsAfterEndLocation()", { CGGradientDrawingOptions.drawsAfterEndLocation } as @Sendable () -> CGGradientDrawingOptions)
    } else {
        try обработать("CoreGraphics.CGGradientDrawingOptions.drawsAfterEndLocation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGradientDrawingOptions.rawValue(CGGradientDrawingOptions)", { $0.rawValue } as @Sendable (CGGradientDrawingOptions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGGradientDrawingOptions.rawValue(CGGradientDrawingOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGradientDrawingOptions.init(rawValue:UInt32)", { CGGradientDrawingOptions(rawValue: $0) } as @Sendable (UInt32) -> CGGradientDrawingOptions)
    } else {
        try обработать("CoreGraphics.CGGradientDrawingOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGradientDrawingOptions.!=(CGGradientDrawingOptions,CGGradientDrawingOptions)", { $0 != $1 } as @Sendable (CGGradientDrawingOptions, CGGradientDrawingOptions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGGradientDrawingOptions.!=(CGGradientDrawingOptions,CGGradientDrawingOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGradientDrawingOptions.drawsBeforeStartLocation()", { CGGradientDrawingOptions.drawsBeforeStartLocation } as @Sendable () -> CGGradientDrawingOptions)
    } else {
        try обработать("CoreGraphics.CGGradientDrawingOptions.drawsBeforeStartLocation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGradientDrawingOptions.rawValue(CGGradientDrawingOptions)", { $0.rawValue } as @Sendable (CGGradientDrawingOptions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGGradientDrawingOptions.rawValue(CGGradientDrawingOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGradientDrawingOptions.init(rawValue:UInt32)", { CGGradientDrawingOptions(rawValue: $0) } as @Sendable (UInt32) -> CGGradientDrawingOptions)
    } else {
        try обработать("CoreGraphics.CGGradientDrawingOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGGradientDrawingOptions.!=(CGGradientDrawingOptions,CGGradientDrawingOptions)", { $0 != $1 } as @Sendable (CGGradientDrawingOptions, CGGradientDrawingOptions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGGradientDrawingOptions.!=(CGGradientDrawingOptions,CGGradientDrawingOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть1584(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.alphaOnly()", { CGImageAlphaInfo.alphaOnly } as @Sendable () -> CGImageAlphaInfo)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.alphaOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)", { CGImageAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageAlphaInfo?)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)", { $0 != $1 } as @Sendable (CGImageAlphaInfo, CGImageAlphaInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.first()", { CGImageAlphaInfo.first } as @Sendable () -> CGImageAlphaInfo)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.first()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)", { CGImageAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageAlphaInfo?)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)", { $0 != $1 } as @Sendable (CGImageAlphaInfo, CGImageAlphaInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.last()", { CGImageAlphaInfo.last } as @Sendable () -> CGImageAlphaInfo)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.last()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)", { CGImageAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageAlphaInfo?)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)", { $0 != $1 } as @Sendable (CGImageAlphaInfo, CGImageAlphaInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.none()", { CGImageAlphaInfo.none } as @Sendable () -> CGImageAlphaInfo)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)", { CGImageAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageAlphaInfo?)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)", { $0 != $1 } as @Sendable (CGImageAlphaInfo, CGImageAlphaInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.noneSkipFirst()", { CGImageAlphaInfo.noneSkipFirst } as @Sendable () -> CGImageAlphaInfo)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.noneSkipFirst()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)", { CGImageAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageAlphaInfo?)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)", { $0 != $1 } as @Sendable (CGImageAlphaInfo, CGImageAlphaInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.noneSkipLast()", { CGImageAlphaInfo.noneSkipLast } as @Sendable () -> CGImageAlphaInfo)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.noneSkipLast()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)", { CGImageAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageAlphaInfo?)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)", { $0 != $1 } as @Sendable (CGImageAlphaInfo, CGImageAlphaInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.premultipliedFirst()", { CGImageAlphaInfo.premultipliedFirst } as @Sendable () -> CGImageAlphaInfo)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.premultipliedFirst()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)", { CGImageAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageAlphaInfo?)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)", { $0 != $1 } as @Sendable (CGImageAlphaInfo, CGImageAlphaInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1632(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.premultipliedLast()", { CGImageAlphaInfo.premultipliedLast } as @Sendable () -> CGImageAlphaInfo)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.premultipliedLast()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)", { CGImageAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageAlphaInfo?)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)", { $0 != $1 } as @Sendable (CGImageAlphaInfo, CGImageAlphaInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageAlphaInfo.!=(CGImageAlphaInfo,CGImageAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.order16Big()", { CGImageByteOrderInfo.order16Big } as @Sendable () -> CGImageByteOrderInfo)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.order16Big()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)", { $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)", { CGImageByteOrderInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageByteOrderInfo?)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)", { $0 != $1 } as @Sendable (CGImageByteOrderInfo, CGImageByteOrderInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.order16Host()", { CGImageByteOrderInfo.order16Host } as @Sendable () -> CGImageByteOrderInfo)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.order16Host()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)", { $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)", { CGImageByteOrderInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageByteOrderInfo?)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)", { $0 != $1 } as @Sendable (CGImageByteOrderInfo, CGImageByteOrderInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.order16Little()", { CGImageByteOrderInfo.order16Little } as @Sendable () -> CGImageByteOrderInfo)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.order16Little()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)", { $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)", { CGImageByteOrderInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageByteOrderInfo?)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)", { $0 != $1 } as @Sendable (CGImageByteOrderInfo, CGImageByteOrderInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.order32Big()", { CGImageByteOrderInfo.order32Big } as @Sendable () -> CGImageByteOrderInfo)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.order32Big()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)", { $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)", { CGImageByteOrderInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageByteOrderInfo?)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)", { $0 != $1 } as @Sendable (CGImageByteOrderInfo, CGImageByteOrderInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.order32Host()", { CGImageByteOrderInfo.order32Host } as @Sendable () -> CGImageByteOrderInfo)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.order32Host()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)", { $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)", { CGImageByteOrderInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageByteOrderInfo?)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)", { $0 != $1 } as @Sendable (CGImageByteOrderInfo, CGImageByteOrderInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.order32Little()", { CGImageByteOrderInfo.order32Little } as @Sendable () -> CGImageByteOrderInfo)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.order32Little()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)", { $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)", { CGImageByteOrderInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageByteOrderInfo?)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1680(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)", { $0 != $1 } as @Sendable (CGImageByteOrderInfo, CGImageByteOrderInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.orderDefault()", { CGImageByteOrderInfo.orderDefault } as @Sendable () -> CGImageByteOrderInfo)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.orderDefault()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)", { $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)", { CGImageByteOrderInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageByteOrderInfo?)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)", { $0 != $1 } as @Sendable (CGImageByteOrderInfo, CGImageByteOrderInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageByteOrderInfo.!=(CGImageByteOrderInfo,CGImageByteOrderInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageComponentInfo.float()", { CGImageComponentInfo.float } as @Sendable () -> CGImageComponentInfo)
    } else {
        try обработать("CoreGraphics.CGImageComponentInfo.float()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageComponentInfo.rawValue(CGImageComponentInfo)", { $0.rawValue } as @Sendable (CGImageComponentInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageComponentInfo.rawValue(CGImageComponentInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageComponentInfo.init(rawValue:UInt32)", { CGImageComponentInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageComponentInfo?)
    } else {
        try обработать("CoreGraphics.CGImageComponentInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageComponentInfo.!=(CGImageComponentInfo,CGImageComponentInfo)", { $0 != $1 } as @Sendable (CGImageComponentInfo, CGImageComponentInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageComponentInfo.!=(CGImageComponentInfo,CGImageComponentInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageComponentInfo.integer()", { CGImageComponentInfo.integer } as @Sendable () -> CGImageComponentInfo)
    } else {
        try обработать("CoreGraphics.CGImageComponentInfo.integer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageComponentInfo.rawValue(CGImageComponentInfo)", { $0.rawValue } as @Sendable (CGImageComponentInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImageComponentInfo.rawValue(CGImageComponentInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageComponentInfo.init(rawValue:UInt32)", { CGImageComponentInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImageComponentInfo?)
    } else {
        try обработать("CoreGraphics.CGImageComponentInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImageComponentInfo.!=(CGImageComponentInfo,CGImageComponentInfo)", { $0 != $1 } as @Sendable (CGImageComponentInfo, CGImageComponentInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImageComponentInfo.!=(CGImageComponentInfo,CGImageComponentInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.RGB101010()", { CGImagePixelFormatInfo.RGB101010 } as @Sendable () -> CGImagePixelFormatInfo)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.RGB101010()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)", { $0.rawValue } as @Sendable (CGImagePixelFormatInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)", { CGImagePixelFormatInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImagePixelFormatInfo?)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)", { $0 != $1 } as @Sendable (CGImagePixelFormatInfo, CGImagePixelFormatInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.RGB555()", { CGImagePixelFormatInfo.RGB555 } as @Sendable () -> CGImagePixelFormatInfo)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.RGB555()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)", { $0.rawValue } as @Sendable (CGImagePixelFormatInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)", { CGImagePixelFormatInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImagePixelFormatInfo?)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)", { $0 != $1 } as @Sendable (CGImagePixelFormatInfo, CGImagePixelFormatInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.RGB565()", { CGImagePixelFormatInfo.RGB565 } as @Sendable () -> CGImagePixelFormatInfo)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.RGB565()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)", { $0.rawValue } as @Sendable (CGImagePixelFormatInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)", { CGImagePixelFormatInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImagePixelFormatInfo?)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)", { $0 != $1 } as @Sendable (CGImagePixelFormatInfo, CGImagePixelFormatInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.RGBCIF10()", { CGImagePixelFormatInfo.RGBCIF10 } as @Sendable () -> CGImagePixelFormatInfo)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.RGBCIF10()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)", { $0.rawValue } as @Sendable (CGImagePixelFormatInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1728(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)", { CGImagePixelFormatInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImagePixelFormatInfo?)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)", { $0 != $1 } as @Sendable (CGImagePixelFormatInfo, CGImagePixelFormatInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.packed()", { CGImagePixelFormatInfo.packed } as @Sendable () -> CGImagePixelFormatInfo)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.packed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)", { $0.rawValue } as @Sendable (CGImagePixelFormatInfo) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)", { CGImagePixelFormatInfo(rawValue: $0) } as @Sendable (UInt32) -> CGImagePixelFormatInfo?)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)", { $0 != $1 } as @Sendable (CGImagePixelFormatInfo, CGImagePixelFormatInfo) -> Bool)
    } else {
        try обработать("CoreGraphics.CGImagePixelFormatInfo.!=(CGImagePixelFormatInfo,CGImagePixelFormatInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.high()", { CGInterpolationQuality.high } as @Sendable () -> CGInterpolationQuality)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.high()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)", { $0.rawValue } as @Sendable (CGInterpolationQuality) -> Int32)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.init(rawValue:Int32)", { CGInterpolationQuality(rawValue: $0) } as @Sendable (Int32) -> CGInterpolationQuality?)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.!=(CGInterpolationQuality,CGInterpolationQuality)", { $0 != $1 } as @Sendable (CGInterpolationQuality, CGInterpolationQuality) -> Bool)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.!=(CGInterpolationQuality,CGInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.low()", { CGInterpolationQuality.low } as @Sendable () -> CGInterpolationQuality)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.low()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)", { $0.rawValue } as @Sendable (CGInterpolationQuality) -> Int32)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.init(rawValue:Int32)", { CGInterpolationQuality(rawValue: $0) } as @Sendable (Int32) -> CGInterpolationQuality?)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.!=(CGInterpolationQuality,CGInterpolationQuality)", { $0 != $1 } as @Sendable (CGInterpolationQuality, CGInterpolationQuality) -> Bool)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.!=(CGInterpolationQuality,CGInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.medium()", { CGInterpolationQuality.medium } as @Sendable () -> CGInterpolationQuality)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.medium()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)", { $0.rawValue } as @Sendable (CGInterpolationQuality) -> Int32)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.init(rawValue:Int32)", { CGInterpolationQuality(rawValue: $0) } as @Sendable (Int32) -> CGInterpolationQuality?)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.!=(CGInterpolationQuality,CGInterpolationQuality)", { $0 != $1 } as @Sendable (CGInterpolationQuality, CGInterpolationQuality) -> Bool)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.!=(CGInterpolationQuality,CGInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.none()", { CGInterpolationQuality.none } as @Sendable () -> CGInterpolationQuality)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)", { $0.rawValue } as @Sendable (CGInterpolationQuality) -> Int32)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.init(rawValue:Int32)", { CGInterpolationQuality(rawValue: $0) } as @Sendable (Int32) -> CGInterpolationQuality?)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGInterpolationQuality.!=(CGInterpolationQuality,CGInterpolationQuality)", { $0 != $1 } as @Sendable (CGInterpolationQuality, CGInterpolationQuality) -> Bool)
    } else {
        try обработать("CoreGraphics.CGInterpolationQuality.!=(CGInterpolationQuality,CGInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.butt()", { CGLineCap.butt } as @Sendable () -> CGLineCap)
    } else {
        try обработать("CoreGraphics.CGLineCap.butt()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.rawValue(CGLineCap)", { $0.rawValue } as @Sendable (CGLineCap) -> Int32)
    } else {
        try обработать("CoreGraphics.CGLineCap.rawValue(CGLineCap)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.init(rawValue:Int32)", { CGLineCap(rawValue: $0) } as @Sendable (Int32) -> CGLineCap?)
    } else {
        try обработать("CoreGraphics.CGLineCap.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.!=(CGLineCap,CGLineCap)", { $0 != $1 } as @Sendable (CGLineCap, CGLineCap) -> Bool)
    } else {
        try обработать("CoreGraphics.CGLineCap.!=(CGLineCap,CGLineCap)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.round()", { CGLineCap.round } as @Sendable () -> CGLineCap)
    } else {
        try обработать("CoreGraphics.CGLineCap.round()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1776(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.rawValue(CGLineCap)", { $0.rawValue } as @Sendable (CGLineCap) -> Int32)
    } else {
        try обработать("CoreGraphics.CGLineCap.rawValue(CGLineCap)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.init(rawValue:Int32)", { CGLineCap(rawValue: $0) } as @Sendable (Int32) -> CGLineCap?)
    } else {
        try обработать("CoreGraphics.CGLineCap.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.!=(CGLineCap,CGLineCap)", { $0 != $1 } as @Sendable (CGLineCap, CGLineCap) -> Bool)
    } else {
        try обработать("CoreGraphics.CGLineCap.!=(CGLineCap,CGLineCap)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.square()", { CGLineCap.square } as @Sendable () -> CGLineCap)
    } else {
        try обработать("CoreGraphics.CGLineCap.square()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.rawValue(CGLineCap)", { $0.rawValue } as @Sendable (CGLineCap) -> Int32)
    } else {
        try обработать("CoreGraphics.CGLineCap.rawValue(CGLineCap)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.init(rawValue:Int32)", { CGLineCap(rawValue: $0) } as @Sendable (Int32) -> CGLineCap?)
    } else {
        try обработать("CoreGraphics.CGLineCap.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineCap.!=(CGLineCap,CGLineCap)", { $0 != $1 } as @Sendable (CGLineCap, CGLineCap) -> Bool)
    } else {
        try обработать("CoreGraphics.CGLineCap.!=(CGLineCap,CGLineCap)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.bevel()", { CGLineJoin.bevel } as @Sendable () -> CGLineJoin)
    } else {
        try обработать("CoreGraphics.CGLineJoin.bevel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.rawValue(CGLineJoin)", { $0.rawValue } as @Sendable (CGLineJoin) -> Int32)
    } else {
        try обработать("CoreGraphics.CGLineJoin.rawValue(CGLineJoin)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.init(rawValue:Int32)", { CGLineJoin(rawValue: $0) } as @Sendable (Int32) -> CGLineJoin?)
    } else {
        try обработать("CoreGraphics.CGLineJoin.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.!=(CGLineJoin,CGLineJoin)", { $0 != $1 } as @Sendable (CGLineJoin, CGLineJoin) -> Bool)
    } else {
        try обработать("CoreGraphics.CGLineJoin.!=(CGLineJoin,CGLineJoin)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.miter()", { CGLineJoin.miter } as @Sendable () -> CGLineJoin)
    } else {
        try обработать("CoreGraphics.CGLineJoin.miter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.rawValue(CGLineJoin)", { $0.rawValue } as @Sendable (CGLineJoin) -> Int32)
    } else {
        try обработать("CoreGraphics.CGLineJoin.rawValue(CGLineJoin)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.init(rawValue:Int32)", { CGLineJoin(rawValue: $0) } as @Sendable (Int32) -> CGLineJoin?)
    } else {
        try обработать("CoreGraphics.CGLineJoin.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.!=(CGLineJoin,CGLineJoin)", { $0 != $1 } as @Sendable (CGLineJoin, CGLineJoin) -> Bool)
    } else {
        try обработать("CoreGraphics.CGLineJoin.!=(CGLineJoin,CGLineJoin)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.round()", { CGLineJoin.round } as @Sendable () -> CGLineJoin)
    } else {
        try обработать("CoreGraphics.CGLineJoin.round()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.rawValue(CGLineJoin)", { $0.rawValue } as @Sendable (CGLineJoin) -> Int32)
    } else {
        try обработать("CoreGraphics.CGLineJoin.rawValue(CGLineJoin)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.init(rawValue:Int32)", { CGLineJoin(rawValue: $0) } as @Sendable (Int32) -> CGLineJoin?)
    } else {
        try обработать("CoreGraphics.CGLineJoin.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGLineJoin.!=(CGLineJoin,CGLineJoin)", { $0 != $1 } as @Sendable (CGLineJoin, CGLineJoin) -> Bool)
    } else {
        try обработать("CoreGraphics.CGLineJoin.!=(CGLineJoin,CGLineJoin)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.begin()", { CGMomentumScrollPhase.begin } as @Sendable () -> CGMomentumScrollPhase)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.begin()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)", { $0.rawValue } as @Sendable (CGMomentumScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.init(rawValue:UInt32)", { CGMomentumScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGMomentumScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.!=(CGMomentumScrollPhase,CGMomentumScrollPhase)", { $0 != $1 } as @Sendable (CGMomentumScrollPhase, CGMomentumScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.!=(CGMomentumScrollPhase,CGMomentumScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.continuous()", { CGMomentumScrollPhase.continuous } as @Sendable () -> CGMomentumScrollPhase)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.continuous()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)", { $0.rawValue } as @Sendable (CGMomentumScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.init(rawValue:UInt32)", { CGMomentumScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGMomentumScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.!=(CGMomentumScrollPhase,CGMomentumScrollPhase)", { $0 != $1 } as @Sendable (CGMomentumScrollPhase, CGMomentumScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.!=(CGMomentumScrollPhase,CGMomentumScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1824(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.end()", { CGMomentumScrollPhase.end } as @Sendable () -> CGMomentumScrollPhase)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.end()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)", { $0.rawValue } as @Sendable (CGMomentumScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.init(rawValue:UInt32)", { CGMomentumScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGMomentumScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.!=(CGMomentumScrollPhase,CGMomentumScrollPhase)", { $0 != $1 } as @Sendable (CGMomentumScrollPhase, CGMomentumScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.!=(CGMomentumScrollPhase,CGMomentumScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.none()", { CGMomentumScrollPhase.none } as @Sendable () -> CGMomentumScrollPhase)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)", { $0.rawValue } as @Sendable (CGMomentumScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.init(rawValue:UInt32)", { CGMomentumScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGMomentumScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMomentumScrollPhase.!=(CGMomentumScrollPhase,CGMomentumScrollPhase)", { $0 != $1 } as @Sendable (CGMomentumScrollPhase, CGMomentumScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGMomentumScrollPhase.!=(CGMomentumScrollPhase,CGMomentumScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.center()", { CGMouseButton.center } as @Sendable () -> CGMouseButton)
    } else {
        try обработать("CoreGraphics.CGMouseButton.center()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.rawValue(CGMouseButton)", { $0.rawValue } as @Sendable (CGMouseButton) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGMouseButton.rawValue(CGMouseButton)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.init(rawValue:UInt32)", { CGMouseButton(rawValue: $0) } as @Sendable (UInt32) -> CGMouseButton?)
    } else {
        try обработать("CoreGraphics.CGMouseButton.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.!=(CGMouseButton,CGMouseButton)", { $0 != $1 } as @Sendable (CGMouseButton, CGMouseButton) -> Bool)
    } else {
        try обработать("CoreGraphics.CGMouseButton.!=(CGMouseButton,CGMouseButton)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.left()", { CGMouseButton.left } as @Sendable () -> CGMouseButton)
    } else {
        try обработать("CoreGraphics.CGMouseButton.left()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.rawValue(CGMouseButton)", { $0.rawValue } as @Sendable (CGMouseButton) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGMouseButton.rawValue(CGMouseButton)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.init(rawValue:UInt32)", { CGMouseButton(rawValue: $0) } as @Sendable (UInt32) -> CGMouseButton?)
    } else {
        try обработать("CoreGraphics.CGMouseButton.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.!=(CGMouseButton,CGMouseButton)", { $0 != $1 } as @Sendable (CGMouseButton, CGMouseButton) -> Bool)
    } else {
        try обработать("CoreGraphics.CGMouseButton.!=(CGMouseButton,CGMouseButton)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.right()", { CGMouseButton.right } as @Sendable () -> CGMouseButton)
    } else {
        try обработать("CoreGraphics.CGMouseButton.right()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.rawValue(CGMouseButton)", { $0.rawValue } as @Sendable (CGMouseButton) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGMouseButton.rawValue(CGMouseButton)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.init(rawValue:UInt32)", { CGMouseButton(rawValue: $0) } as @Sendable (UInt32) -> CGMouseButton?)
    } else {
        try обработать("CoreGraphics.CGMouseButton.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGMouseButton.!=(CGMouseButton,CGMouseButton)", { $0 != $1 } as @Sendable (CGMouseButton, CGMouseButton) -> Bool)
    } else {
        try обработать("CoreGraphics.CGMouseButton.!=(CGMouseButton,CGMouseButton)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.allowsCommenting()", { CGPDFAccessPermissions.allowsCommenting } as @Sendable () -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.allowsCommenting()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)", { CGPDFAccessPermissions(rawValue: $0) } as @Sendable (UInt32) -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)", { $0 != $1 } as @Sendable (CGPDFAccessPermissions, CGPDFAccessPermissions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.allowsContentAccessibility()", { CGPDFAccessPermissions.allowsContentAccessibility } as @Sendable () -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.allowsContentAccessibility()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)", { CGPDFAccessPermissions(rawValue: $0) } as @Sendable (UInt32) -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)", { $0 != $1 } as @Sendable (CGPDFAccessPermissions, CGPDFAccessPermissions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть1872(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.allowsContentCopying()", { CGPDFAccessPermissions.allowsContentCopying } as @Sendable () -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.allowsContentCopying()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)", { CGPDFAccessPermissions(rawValue: $0) } as @Sendable (UInt32) -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)", { $0 != $1 } as @Sendable (CGPDFAccessPermissions, CGPDFAccessPermissions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.allowsDocumentAssembly()", { CGPDFAccessPermissions.allowsDocumentAssembly } as @Sendable () -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.allowsDocumentAssembly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)", { CGPDFAccessPermissions(rawValue: $0) } as @Sendable (UInt32) -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)", { $0 != $1 } as @Sendable (CGPDFAccessPermissions, CGPDFAccessPermissions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.allowsDocumentChanges()", { CGPDFAccessPermissions.allowsDocumentChanges } as @Sendable () -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.allowsDocumentChanges()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)", { CGPDFAccessPermissions(rawValue: $0) } as @Sendable (UInt32) -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)", { $0 != $1 } as @Sendable (CGPDFAccessPermissions, CGPDFAccessPermissions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.allowsFormFieldEntry()", { CGPDFAccessPermissions.allowsFormFieldEntry } as @Sendable () -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.allowsFormFieldEntry()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)", { CGPDFAccessPermissions(rawValue: $0) } as @Sendable (UInt32) -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)", { $0 != $1 } as @Sendable (CGPDFAccessPermissions, CGPDFAccessPermissions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.allowsHighQualityPrinting()", { CGPDFAccessPermissions.allowsHighQualityPrinting } as @Sendable () -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.allowsHighQualityPrinting()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)", { CGPDFAccessPermissions(rawValue: $0) } as @Sendable (UInt32) -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)", { $0 != $1 } as @Sendable (CGPDFAccessPermissions, CGPDFAccessPermissions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.allowsLowQualityPrinting()", { CGPDFAccessPermissions.allowsLowQualityPrinting } as @Sendable () -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.allowsLowQualityPrinting()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)", { CGPDFAccessPermissions(rawValue: $0) } as @Sendable (UInt32) -> CGPDFAccessPermissions)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)", { $0 != $1 } as @Sendable (CGPDFAccessPermissions, CGPDFAccessPermissions) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFAccessPermissions.!=(CGPDFAccessPermissions,CGPDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.artBox()", { CGPDFBox.artBox } as @Sendable () -> CGPDFBox)
    } else {
        try обработать("CoreGraphics.CGPDFBox.artBox()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.rawValue(CGPDFBox)", { $0.rawValue } as @Sendable (CGPDFBox) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFBox.rawValue(CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.init(rawValue:Int32)", { CGPDFBox(rawValue: $0) } as @Sendable (Int32) -> CGPDFBox?)
    } else {
        try обработать("CoreGraphics.CGPDFBox.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)", { $0 != $1 } as @Sendable (CGPDFBox, CGPDFBox) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть1920(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.bleedBox()", { CGPDFBox.bleedBox } as @Sendable () -> CGPDFBox)
    } else {
        try обработать("CoreGraphics.CGPDFBox.bleedBox()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.rawValue(CGPDFBox)", { $0.rawValue } as @Sendable (CGPDFBox) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFBox.rawValue(CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.init(rawValue:Int32)", { CGPDFBox(rawValue: $0) } as @Sendable (Int32) -> CGPDFBox?)
    } else {
        try обработать("CoreGraphics.CGPDFBox.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)", { $0 != $1 } as @Sendable (CGPDFBox, CGPDFBox) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.cropBox()", { CGPDFBox.cropBox } as @Sendable () -> CGPDFBox)
    } else {
        try обработать("CoreGraphics.CGPDFBox.cropBox()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.rawValue(CGPDFBox)", { $0.rawValue } as @Sendable (CGPDFBox) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFBox.rawValue(CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.init(rawValue:Int32)", { CGPDFBox(rawValue: $0) } as @Sendable (Int32) -> CGPDFBox?)
    } else {
        try обработать("CoreGraphics.CGPDFBox.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)", { $0 != $1 } as @Sendable (CGPDFBox, CGPDFBox) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.mediaBox()", { CGPDFBox.mediaBox } as @Sendable () -> CGPDFBox)
    } else {
        try обработать("CoreGraphics.CGPDFBox.mediaBox()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.rawValue(CGPDFBox)", { $0.rawValue } as @Sendable (CGPDFBox) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFBox.rawValue(CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.init(rawValue:Int32)", { CGPDFBox(rawValue: $0) } as @Sendable (Int32) -> CGPDFBox?)
    } else {
        try обработать("CoreGraphics.CGPDFBox.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)", { $0 != $1 } as @Sendable (CGPDFBox, CGPDFBox) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.trimBox()", { CGPDFBox.trimBox } as @Sendable () -> CGPDFBox)
    } else {
        try обработать("CoreGraphics.CGPDFBox.trimBox()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.rawValue(CGPDFBox)", { $0.rawValue } as @Sendable (CGPDFBox) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFBox.rawValue(CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.init(rawValue:Int32)", { CGPDFBox(rawValue: $0) } as @Sendable (Int32) -> CGPDFBox?)
    } else {
        try обработать("CoreGraphics.CGPDFBox.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)", { $0 != $1 } as @Sendable (CGPDFBox, CGPDFBox) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFBox.!=(CGPDFBox,CGPDFBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.JPEG2000()", { CGPDFDataFormat.JPEG2000 } as @Sendable () -> CGPDFDataFormat)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.JPEG2000()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.rawValue(CGPDFDataFormat)", { $0.rawValue } as @Sendable (CGPDFDataFormat) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.rawValue(CGPDFDataFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.init(rawValue:Int32)", { CGPDFDataFormat(rawValue: $0) } as @Sendable (Int32) -> CGPDFDataFormat?)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.!=(CGPDFDataFormat,CGPDFDataFormat)", { $0 != $1 } as @Sendable (CGPDFDataFormat, CGPDFDataFormat) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.!=(CGPDFDataFormat,CGPDFDataFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.jpegEncoded()", { CGPDFDataFormat.jpegEncoded } as @Sendable () -> CGPDFDataFormat)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.jpegEncoded()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.rawValue(CGPDFDataFormat)", { $0.rawValue } as @Sendable (CGPDFDataFormat) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.rawValue(CGPDFDataFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.init(rawValue:Int32)", { CGPDFDataFormat(rawValue: $0) } as @Sendable (Int32) -> CGPDFDataFormat?)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.!=(CGPDFDataFormat,CGPDFDataFormat)", { $0 != $1 } as @Sendable (CGPDFDataFormat, CGPDFDataFormat) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.!=(CGPDFDataFormat,CGPDFDataFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.raw()", { CGPDFDataFormat.raw } as @Sendable () -> CGPDFDataFormat)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.raw()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.rawValue(CGPDFDataFormat)", { $0.rawValue } as @Sendable (CGPDFDataFormat) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.rawValue(CGPDFDataFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.init(rawValue:Int32)", { CGPDFDataFormat(rawValue: $0) } as @Sendable (Int32) -> CGPDFDataFormat?)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFDataFormat.!=(CGPDFDataFormat,CGPDFDataFormat)", { $0 != $1 } as @Sendable (CGPDFDataFormat, CGPDFDataFormat) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFDataFormat.!=(CGPDFDataFormat,CGPDFDataFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1968(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.array()", { CGPDFObjectType.array } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.array()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.boolean()", { CGPDFObjectType.boolean } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.boolean()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.dictionary()", { CGPDFObjectType.dictionary } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.dictionary()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.integer()", { CGPDFObjectType.integer } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.integer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.name()", { CGPDFObjectType.name } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.name()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.null()", { CGPDFObjectType.null } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.null()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.real()", { CGPDFObjectType.real } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.real()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2016(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.stream()", { CGPDFObjectType.stream } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.stream()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.string()", { CGPDFObjectType.string } as @Sendable () -> CGPDFObjectType)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.string()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.init(rawValue:Int32)", { CGPDFObjectType(rawValue: $0) } as @Sendable (Int32) -> CGPDFObjectType?)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)", { $0 != $1 } as @Sendable (CGPDFObjectType, CGPDFObjectType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFObjectType.!=(CGPDFObjectType,CGPDFObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.TOC()", { CGPDFTagType.TOC } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.TOC()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.TOCI()", { CGPDFTagType.TOCI } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.TOCI()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.annotation()", { CGPDFTagType.annotation } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.annotation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.art()", { CGPDFTagType.art } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.art()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.artifact()", { CGPDFTagType.artifact } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.artifact()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2064(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.bibliography()", { CGPDFTagType.bibliography } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.bibliography()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.blockQuote()", { CGPDFTagType.blockQuote } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.blockQuote()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.caption()", { CGPDFTagType.caption } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.caption()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.code()", { CGPDFTagType.code } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.code()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.div()", { CGPDFTagType.div } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.div()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.document()", { CGPDFTagType.document } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.document()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.figure()", { CGPDFTagType.figure } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.figure()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2112(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.form()", { CGPDFTagType.form } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.form()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.formula()", { CGPDFTagType.formula } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.formula()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.header()", { CGPDFTagType.header } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.header()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.header1()", { CGPDFTagType.header1 } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.header1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.header2()", { CGPDFTagType.header2 } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.header2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.header3()", { CGPDFTagType.header3 } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.header3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть2160(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.header4()", { CGPDFTagType.header4 } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.header4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.header5()", { CGPDFTagType.header5 } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.header5()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.header6()", { CGPDFTagType.header6 } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.header6()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.index()", { CGPDFTagType.index } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.index()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.label()", { CGPDFTagType.label } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.label()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.link()", { CGPDFTagType.link } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.link()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.list()", { CGPDFTagType.list } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.list()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть2208(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.listBody()", { CGPDFTagType.listBody } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.listBody()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.listItem()", { CGPDFTagType.listItem } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.listItem()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.nonStructure()", { CGPDFTagType.nonStructure } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.nonStructure()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.note()", { CGPDFTagType.note } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.note()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.object()", { CGPDFTagType.object } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.object()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.paragraph()", { CGPDFTagType.paragraph } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.paragraph()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.part()", { CGPDFTagType.part } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.part()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть2256(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.quote()", { CGPDFTagType.quote } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.quote()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.reference()", { CGPDFTagType.reference } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.reference()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.ruby()", { CGPDFTagType.ruby } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.ruby()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rubyAnnotationText()", { CGPDFTagType.rubyAnnotationText } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rubyAnnotationText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rubyBaseText()", { CGPDFTagType.rubyBaseText } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rubyBaseText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rubyPunctuation()", { CGPDFTagType.rubyPunctuation } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rubyPunctuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.section()", { CGPDFTagType.section } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.section()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2304(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.span()", { CGPDFTagType.span } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.span()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.table()", { CGPDFTagType.table } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.table()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.tableBody()", { CGPDFTagType.tableBody } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.tableBody()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.tableDataCell()", { CGPDFTagType.tableDataCell } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.tableDataCell()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.tableFooter()", { CGPDFTagType.tableFooter } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.tableFooter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.tableHeader()", { CGPDFTagType.tableHeader } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.tableHeader()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.tableHeaderCell()", { CGPDFTagType.tableHeaderCell } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.tableHeaderCell()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2352(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.tableRow()", { CGPDFTagType.tableRow } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.tableRow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.warichu()", { CGPDFTagType.warichu } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.warichu()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.warichuPunctiation()", { CGPDFTagType.warichuPunctiation } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.warichuPunctiation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.warichuText()", { CGPDFTagType.warichuText } as @Sendable () -> CGPDFTagType)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.warichuText()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.init(rawValue:Int32)", { CGPDFTagType(rawValue: $0) } as @Sendable (Int32) -> CGPDFTagType?)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)", { $0 != $1 } as @Sendable (CGPDFTagType, CGPDFTagType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPDFTagType.!=(CGPDFTagType,CGPDFTagType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.eoFill()", { CGPathDrawingMode.eoFill } as @Sendable () -> CGPathDrawingMode)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.eoFill()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)", { $0.rawValue } as @Sendable (CGPathDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)", { CGPathDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGPathDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)", { $0 != $1 } as @Sendable (CGPathDrawingMode, CGPathDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.eoFillStroke()", { CGPathDrawingMode.eoFillStroke } as @Sendable () -> CGPathDrawingMode)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.eoFillStroke()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)", { $0.rawValue } as @Sendable (CGPathDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)", { CGPathDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGPathDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)", { $0 != $1 } as @Sendable (CGPathDrawingMode, CGPathDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.fill()", { CGPathDrawingMode.fill } as @Sendable () -> CGPathDrawingMode)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.fill()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)", { $0.rawValue } as @Sendable (CGPathDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2400(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)", { CGPathDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGPathDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)", { $0 != $1 } as @Sendable (CGPathDrawingMode, CGPathDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.fillStroke()", { CGPathDrawingMode.fillStroke } as @Sendable () -> CGPathDrawingMode)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.fillStroke()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)", { $0.rawValue } as @Sendable (CGPathDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)", { CGPathDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGPathDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)", { $0 != $1 } as @Sendable (CGPathDrawingMode, CGPathDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.stroke()", { CGPathDrawingMode.stroke } as @Sendable () -> CGPathDrawingMode)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.stroke()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)", { $0.rawValue } as @Sendable (CGPathDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)", { CGPathDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGPathDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)", { $0 != $1 } as @Sendable (CGPathDrawingMode, CGPathDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathDrawingMode.!=(CGPathDrawingMode,CGPathDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.addCurveToPoint()", { CGPathElementType.addCurveToPoint } as @Sendable () -> CGPathElementType)
    } else {
        try обработать("CoreGraphics.CGPathElementType.addCurveToPoint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.rawValue(CGPathElementType)", { $0.rawValue } as @Sendable (CGPathElementType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathElementType.rawValue(CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.init(rawValue:Int32)", { CGPathElementType(rawValue: $0) } as @Sendable (Int32) -> CGPathElementType?)
    } else {
        try обработать("CoreGraphics.CGPathElementType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)", { $0 != $1 } as @Sendable (CGPathElementType, CGPathElementType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.addLineToPoint()", { CGPathElementType.addLineToPoint } as @Sendable () -> CGPathElementType)
    } else {
        try обработать("CoreGraphics.CGPathElementType.addLineToPoint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.rawValue(CGPathElementType)", { $0.rawValue } as @Sendable (CGPathElementType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathElementType.rawValue(CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.init(rawValue:Int32)", { CGPathElementType(rawValue: $0) } as @Sendable (Int32) -> CGPathElementType?)
    } else {
        try обработать("CoreGraphics.CGPathElementType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)", { $0 != $1 } as @Sendable (CGPathElementType, CGPathElementType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.addQuadCurveToPoint()", { CGPathElementType.addQuadCurveToPoint } as @Sendable () -> CGPathElementType)
    } else {
        try обработать("CoreGraphics.CGPathElementType.addQuadCurveToPoint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.rawValue(CGPathElementType)", { $0.rawValue } as @Sendable (CGPathElementType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathElementType.rawValue(CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.init(rawValue:Int32)", { CGPathElementType(rawValue: $0) } as @Sendable (Int32) -> CGPathElementType?)
    } else {
        try обработать("CoreGraphics.CGPathElementType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)", { $0 != $1 } as @Sendable (CGPathElementType, CGPathElementType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.closeSubpath()", { CGPathElementType.closeSubpath } as @Sendable () -> CGPathElementType)
    } else {
        try обработать("CoreGraphics.CGPathElementType.closeSubpath()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.rawValue(CGPathElementType)", { $0.rawValue } as @Sendable (CGPathElementType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathElementType.rawValue(CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.init(rawValue:Int32)", { CGPathElementType(rawValue: $0) } as @Sendable (Int32) -> CGPathElementType?)
    } else {
        try обработать("CoreGraphics.CGPathElementType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)", { $0 != $1 } as @Sendable (CGPathElementType, CGPathElementType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.moveToPoint()", { CGPathElementType.moveToPoint } as @Sendable () -> CGPathElementType)
    } else {
        try обработать("CoreGraphics.CGPathElementType.moveToPoint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2448(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.rawValue(CGPathElementType)", { $0.rawValue } as @Sendable (CGPathElementType) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPathElementType.rawValue(CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.init(rawValue:Int32)", { CGPathElementType(rawValue: $0) } as @Sendable (Int32) -> CGPathElementType?)
    } else {
        try обработать("CoreGraphics.CGPathElementType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)", { $0 != $1 } as @Sendable (CGPathElementType, CGPathElementType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathElementType.!=(CGPathElementType,CGPathElementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathFillRule.evenOdd()", { CGPathFillRule.evenOdd } as @MainActor @Sendable () -> CGPathFillRule)
    } else {
        try обработать("CoreGraphics.CGPathFillRule.evenOdd()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathFillRule.rawValue(CGPathFillRule)", { $0.rawValue } as @MainActor @Sendable (CGPathFillRule) -> Int)
    } else {
        try обработать("CoreGraphics.CGPathFillRule.rawValue(CGPathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathFillRule.init(rawValue:Int)", { CGPathFillRule(rawValue: $0) } as @MainActor @Sendable (Int) -> CGPathFillRule?)
    } else {
        try обработать("CoreGraphics.CGPathFillRule.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathFillRule.!=(CGPathFillRule,CGPathFillRule)", { $0 != $1 } as @MainActor @Sendable (CGPathFillRule, CGPathFillRule) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathFillRule.!=(CGPathFillRule,CGPathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathFillRule.winding()", { CGPathFillRule.winding } as @MainActor @Sendable () -> CGPathFillRule)
    } else {
        try обработать("CoreGraphics.CGPathFillRule.winding()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathFillRule.rawValue(CGPathFillRule)", { $0.rawValue } as @MainActor @Sendable (CGPathFillRule) -> Int)
    } else {
        try обработать("CoreGraphics.CGPathFillRule.rawValue(CGPathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathFillRule.init(rawValue:Int)", { CGPathFillRule(rawValue: $0) } as @MainActor @Sendable (Int) -> CGPathFillRule?)
    } else {
        try обработать("CoreGraphics.CGPathFillRule.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPathFillRule.!=(CGPathFillRule,CGPathFillRule)", { $0 != $1 } as @MainActor @Sendable (CGPathFillRule, CGPathFillRule) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPathFillRule.!=(CGPathFillRule,CGPathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.constantSpacing()", { CGPatternTiling.constantSpacing } as @Sendable () -> CGPatternTiling)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.constantSpacing()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.rawValue(CGPatternTiling)", { $0.rawValue } as @Sendable (CGPatternTiling) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.rawValue(CGPatternTiling)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.init(rawValue:Int32)", { CGPatternTiling(rawValue: $0) } as @Sendable (Int32) -> CGPatternTiling?)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.!=(CGPatternTiling,CGPatternTiling)", { $0 != $1 } as @Sendable (CGPatternTiling, CGPatternTiling) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.!=(CGPatternTiling,CGPatternTiling)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.constantSpacingMinimalDistortion()", { CGPatternTiling.constantSpacingMinimalDistortion } as @Sendable () -> CGPatternTiling)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.constantSpacingMinimalDistortion()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.rawValue(CGPatternTiling)", { $0.rawValue } as @Sendable (CGPatternTiling) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.rawValue(CGPatternTiling)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.init(rawValue:Int32)", { CGPatternTiling(rawValue: $0) } as @Sendable (Int32) -> CGPatternTiling?)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.!=(CGPatternTiling,CGPatternTiling)", { $0 != $1 } as @Sendable (CGPatternTiling, CGPatternTiling) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.!=(CGPatternTiling,CGPatternTiling)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.noDistortion()", { CGPatternTiling.noDistortion } as @Sendable () -> CGPatternTiling)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.noDistortion()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.rawValue(CGPatternTiling)", { $0.rawValue } as @Sendable (CGPatternTiling) -> Int32)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.rawValue(CGPatternTiling)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.init(rawValue:Int32)", { CGPatternTiling(rawValue: $0) } as @Sendable (Int32) -> CGPatternTiling?)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGPatternTiling.!=(CGPatternTiling,CGPatternTiling)", { $0 != $1 } as @Sendable (CGPatternTiling, CGPatternTiling) -> Bool)
    } else {
        try обработать("CoreGraphics.CGPatternTiling.!=(CGPatternTiling,CGPatternTiling)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.move()", { CGScreenUpdateOperation.move } as @Sendable () -> CGScreenUpdateOperation)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.move()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.rawValue(CGScreenUpdateOperation)", { $0.rawValue } as @Sendable (CGScreenUpdateOperation) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.rawValue(CGScreenUpdateOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.init(rawValue:UInt32)", { CGScreenUpdateOperation(rawValue: $0) } as @Sendable (UInt32) -> CGScreenUpdateOperation)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.!=(CGScreenUpdateOperation,CGScreenUpdateOperation)", { $0 != $1 } as @Sendable (CGScreenUpdateOperation, CGScreenUpdateOperation) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.!=(CGScreenUpdateOperation,CGScreenUpdateOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть2496(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.reducedDirtyRectangleCount()", { CGScreenUpdateOperation.reducedDirtyRectangleCount } as @Sendable () -> CGScreenUpdateOperation)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.reducedDirtyRectangleCount()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.rawValue(CGScreenUpdateOperation)", { $0.rawValue } as @Sendable (CGScreenUpdateOperation) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.rawValue(CGScreenUpdateOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.init(rawValue:UInt32)", { CGScreenUpdateOperation(rawValue: $0) } as @Sendable (UInt32) -> CGScreenUpdateOperation)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.!=(CGScreenUpdateOperation,CGScreenUpdateOperation)", { $0 != $1 } as @Sendable (CGScreenUpdateOperation, CGScreenUpdateOperation) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.!=(CGScreenUpdateOperation,CGScreenUpdateOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.refresh()", { CGScreenUpdateOperation.refresh } as @Sendable () -> CGScreenUpdateOperation)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.refresh()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.rawValue(CGScreenUpdateOperation)", { $0.rawValue } as @Sendable (CGScreenUpdateOperation) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.rawValue(CGScreenUpdateOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.init(rawValue:UInt32)", { CGScreenUpdateOperation(rawValue: $0) } as @Sendable (UInt32) -> CGScreenUpdateOperation)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScreenUpdateOperation.!=(CGScreenUpdateOperation,CGScreenUpdateOperation)", { $0 != $1 } as @Sendable (CGScreenUpdateOperation, CGScreenUpdateOperation) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScreenUpdateOperation.!=(CGScreenUpdateOperation,CGScreenUpdateOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollEventUnit.line()", { CGScrollEventUnit.line } as @Sendable () -> CGScrollEventUnit)
    } else {
        try обработать("CoreGraphics.CGScrollEventUnit.line()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollEventUnit.rawValue(CGScrollEventUnit)", { $0.rawValue } as @Sendable (CGScrollEventUnit) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScrollEventUnit.rawValue(CGScrollEventUnit)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollEventUnit.init(rawValue:UInt32)", { CGScrollEventUnit(rawValue: $0) } as @Sendable (UInt32) -> CGScrollEventUnit?)
    } else {
        try обработать("CoreGraphics.CGScrollEventUnit.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollEventUnit.!=(CGScrollEventUnit,CGScrollEventUnit)", { $0 != $1 } as @Sendable (CGScrollEventUnit, CGScrollEventUnit) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScrollEventUnit.!=(CGScrollEventUnit,CGScrollEventUnit)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollEventUnit.pixel()", { CGScrollEventUnit.pixel } as @Sendable () -> CGScrollEventUnit)
    } else {
        try обработать("CoreGraphics.CGScrollEventUnit.pixel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollEventUnit.rawValue(CGScrollEventUnit)", { $0.rawValue } as @Sendable (CGScrollEventUnit) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScrollEventUnit.rawValue(CGScrollEventUnit)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollEventUnit.init(rawValue:UInt32)", { CGScrollEventUnit(rawValue: $0) } as @Sendable (UInt32) -> CGScrollEventUnit?)
    } else {
        try обработать("CoreGraphics.CGScrollEventUnit.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollEventUnit.!=(CGScrollEventUnit,CGScrollEventUnit)", { $0 != $1 } as @Sendable (CGScrollEventUnit, CGScrollEventUnit) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScrollEventUnit.!=(CGScrollEventUnit,CGScrollEventUnit)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.began()", { CGScrollPhase.began } as @Sendable () -> CGScrollPhase)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.began()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)", { $0.rawValue } as @Sendable (CGScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.init(rawValue:UInt32)", { CGScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)", { $0 != $1 } as @Sendable (CGScrollPhase, CGScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.cancelled()", { CGScrollPhase.cancelled } as @Sendable () -> CGScrollPhase)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.cancelled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)", { $0.rawValue } as @Sendable (CGScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.init(rawValue:UInt32)", { CGScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)", { $0 != $1 } as @Sendable (CGScrollPhase, CGScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.changed()", { CGScrollPhase.changed } as @Sendable () -> CGScrollPhase)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.changed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)", { $0.rawValue } as @Sendable (CGScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.init(rawValue:UInt32)", { CGScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)", { $0 != $1 } as @Sendable (CGScrollPhase, CGScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть2544(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.ended()", { CGScrollPhase.ended } as @Sendable () -> CGScrollPhase)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.ended()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)", { $0.rawValue } as @Sendable (CGScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.init(rawValue:UInt32)", { CGScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)", { $0 != $1 } as @Sendable (CGScrollPhase, CGScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.mayBegin()", { CGScrollPhase.mayBegin } as @Sendable () -> CGScrollPhase)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.mayBegin()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)", { $0.rawValue } as @Sendable (CGScrollPhase) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.init(rawValue:UInt32)", { CGScrollPhase(rawValue: $0) } as @Sendable (UInt32) -> CGScrollPhase?)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)", { $0 != $1 } as @Sendable (CGScrollPhase, CGScrollPhase) -> Bool)
    } else {
        try обработать("CoreGraphics.CGScrollPhase.!=(CGScrollPhase,CGScrollPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.clip()", { CGTextDrawingMode.clip } as @Sendable () -> CGTextDrawingMode)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.clip()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)", { CGTextDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGTextDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)", { $0 != $1 } as @Sendable (CGTextDrawingMode, CGTextDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.fill()", { CGTextDrawingMode.fill } as @Sendable () -> CGTextDrawingMode)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.fill()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)", { CGTextDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGTextDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)", { $0 != $1 } as @Sendable (CGTextDrawingMode, CGTextDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.fillClip()", { CGTextDrawingMode.fillClip } as @Sendable () -> CGTextDrawingMode)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.fillClip()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)", { CGTextDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGTextDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)", { $0 != $1 } as @Sendable (CGTextDrawingMode, CGTextDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.fillStroke()", { CGTextDrawingMode.fillStroke } as @Sendable () -> CGTextDrawingMode)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.fillStroke()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)", { CGTextDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGTextDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)", { $0 != $1 } as @Sendable (CGTextDrawingMode, CGTextDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.fillStrokeClip()", { CGTextDrawingMode.fillStrokeClip } as @Sendable () -> CGTextDrawingMode)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.fillStrokeClip()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)", { CGTextDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGTextDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)", { $0 != $1 } as @Sendable (CGTextDrawingMode, CGTextDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть2592(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.invisible()", { CGTextDrawingMode.invisible } as @Sendable () -> CGTextDrawingMode)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.invisible()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)", { CGTextDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGTextDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)", { $0 != $1 } as @Sendable (CGTextDrawingMode, CGTextDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.stroke()", { CGTextDrawingMode.stroke } as @Sendable () -> CGTextDrawingMode)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.stroke()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)", { CGTextDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGTextDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)", { $0 != $1 } as @Sendable (CGTextDrawingMode, CGTextDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.strokeClip()", { CGTextDrawingMode.strokeClip } as @Sendable () -> CGTextDrawingMode)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.strokeClip()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)", { CGTextDrawingMode(rawValue: $0) } as @Sendable (Int32) -> CGTextDrawingMode?)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)", { $0 != $1 } as @Sendable (CGTextDrawingMode, CGTextDrawingMode) -> Bool)
    } else {
        try обработать("CoreGraphics.CGTextDrawingMode.!=(CGTextDrawingMode,CGTextDrawingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.exrGamma()", { CGToneMapping.exrGamma } as @Sendable () -> CGToneMapping)
    } else {
        try обработать("CoreGraphics.CGToneMapping.exrGamma()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.rawValue(CGToneMapping)", { $0.rawValue } as @Sendable (CGToneMapping) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGToneMapping.rawValue(CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.init(rawValue:UInt32)", { CGToneMapping(rawValue: $0) } as @Sendable (UInt32) -> CGToneMapping?)
    } else {
        try обработать("CoreGraphics.CGToneMapping.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)", { $0 != $1 } as @Sendable (CGToneMapping, CGToneMapping) -> Bool)
    } else {
        try обработать("CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.headroomAdaptiveGainCurve()", { CGToneMapping.headroomAdaptiveGainCurve } as @Sendable () -> CGToneMapping)
    } else {
        try обработать("CoreGraphics.CGToneMapping.headroomAdaptiveGainCurve()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.rawValue(CGToneMapping)", { $0.rawValue } as @Sendable (CGToneMapping) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGToneMapping.rawValue(CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.init(rawValue:UInt32)", { CGToneMapping(rawValue: $0) } as @Sendable (UInt32) -> CGToneMapping?)
    } else {
        try обработать("CoreGraphics.CGToneMapping.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)", { $0 != $1 } as @Sendable (CGToneMapping, CGToneMapping) -> Bool)
    } else {
        try обработать("CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.imageSpecificLumaScaling()", { CGToneMapping.imageSpecificLumaScaling } as @Sendable () -> CGToneMapping)
    } else {
        try обработать("CoreGraphics.CGToneMapping.imageSpecificLumaScaling()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.rawValue(CGToneMapping)", { $0.rawValue } as @Sendable (CGToneMapping) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGToneMapping.rawValue(CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.init(rawValue:UInt32)", { CGToneMapping(rawValue: $0) } as @Sendable (UInt32) -> CGToneMapping?)
    } else {
        try обработать("CoreGraphics.CGToneMapping.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)", { $0 != $1 } as @Sendable (CGToneMapping, CGToneMapping) -> Bool)
    } else {
        try обработать("CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.ituRecommended()", { CGToneMapping.ituRecommended } as @Sendable () -> CGToneMapping)
    } else {
        try обработать("CoreGraphics.CGToneMapping.ituRecommended()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.rawValue(CGToneMapping)", { $0.rawValue } as @Sendable (CGToneMapping) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGToneMapping.rawValue(CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.init(rawValue:UInt32)", { CGToneMapping(rawValue: $0) } as @Sendable (UInt32) -> CGToneMapping?)
    } else {
        try обработать("CoreGraphics.CGToneMapping.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)", { $0 != $1 } as @Sendable (CGToneMapping, CGToneMapping) -> Bool)
    } else {
        try обработать("CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2640(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.none()", { CGToneMapping.none } as @Sendable () -> CGToneMapping)
    } else {
        try обработать("CoreGraphics.CGToneMapping.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.rawValue(CGToneMapping)", { $0.rawValue } as @Sendable (CGToneMapping) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGToneMapping.rawValue(CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.init(rawValue:UInt32)", { CGToneMapping(rawValue: $0) } as @Sendable (UInt32) -> CGToneMapping?)
    } else {
        try обработать("CoreGraphics.CGToneMapping.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)", { $0 != $1 } as @Sendable (CGToneMapping, CGToneMapping) -> Bool)
    } else {
        try обработать("CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.referenceWhiteBased()", { CGToneMapping.referenceWhiteBased } as @Sendable () -> CGToneMapping)
    } else {
        try обработать("CoreGraphics.CGToneMapping.referenceWhiteBased()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.rawValue(CGToneMapping)", { $0.rawValue } as @Sendable (CGToneMapping) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGToneMapping.rawValue(CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.init(rawValue:UInt32)", { CGToneMapping(rawValue: $0) } as @Sendable (UInt32) -> CGToneMapping?)
    } else {
        try обработать("CoreGraphics.CGToneMapping.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)", { $0 != $1 } as @Sendable (CGToneMapping, CGToneMapping) -> Bool)
    } else {
        try обработать("CoreGraphics.CGToneMapping.!=(CGToneMapping,CGToneMapping)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.backingStoreBuffered()", { CGWindowBackingType.backingStoreBuffered } as @Sendable () -> CGWindowBackingType)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.backingStoreBuffered()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.rawValue(CGWindowBackingType)", { $0.rawValue } as @Sendable (CGWindowBackingType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.rawValue(CGWindowBackingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.init(rawValue:UInt32)", { CGWindowBackingType(rawValue: $0) } as @Sendable (UInt32) -> CGWindowBackingType?)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.!=(CGWindowBackingType,CGWindowBackingType)", { $0 != $1 } as @Sendable (CGWindowBackingType, CGWindowBackingType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.!=(CGWindowBackingType,CGWindowBackingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.backingStoreNonretained()", { CGWindowBackingType.backingStoreNonretained } as @Sendable () -> CGWindowBackingType)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.backingStoreNonretained()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.rawValue(CGWindowBackingType)", { $0.rawValue } as @Sendable (CGWindowBackingType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.rawValue(CGWindowBackingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.init(rawValue:UInt32)", { CGWindowBackingType(rawValue: $0) } as @Sendable (UInt32) -> CGWindowBackingType?)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.!=(CGWindowBackingType,CGWindowBackingType)", { $0 != $1 } as @Sendable (CGWindowBackingType, CGWindowBackingType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.!=(CGWindowBackingType,CGWindowBackingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.backingStoreRetained()", { CGWindowBackingType.backingStoreRetained } as @Sendable () -> CGWindowBackingType)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.backingStoreRetained()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.rawValue(CGWindowBackingType)", { $0.rawValue } as @Sendable (CGWindowBackingType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.rawValue(CGWindowBackingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.init(rawValue:UInt32)", { CGWindowBackingType(rawValue: $0) } as @Sendable (UInt32) -> CGWindowBackingType?)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowBackingType.!=(CGWindowBackingType,CGWindowBackingType)", { $0 != $1 } as @Sendable (CGWindowBackingType, CGWindowBackingType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowBackingType.!=(CGWindowBackingType,CGWindowBackingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.bestResolution()", { CGWindowImageOption.bestResolution } as @Sendable () -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.bestResolution()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)", { $0.rawValue } as @Sendable (CGWindowImageOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)", { CGWindowImageOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)", { $0 != $1 } as @Sendable (CGWindowImageOption, CGWindowImageOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.boundsIgnoreFraming()", { CGWindowImageOption.boundsIgnoreFraming } as @Sendable () -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.boundsIgnoreFraming()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)", { $0.rawValue } as @Sendable (CGWindowImageOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)", { CGWindowImageOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2688(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)", { $0 != $1 } as @Sendable (CGWindowImageOption, CGWindowImageOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.nominalResolution()", { CGWindowImageOption.nominalResolution } as @Sendable () -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.nominalResolution()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)", { $0.rawValue } as @Sendable (CGWindowImageOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)", { CGWindowImageOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)", { $0 != $1 } as @Sendable (CGWindowImageOption, CGWindowImageOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.onlyShadows()", { CGWindowImageOption.onlyShadows } as @Sendable () -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.onlyShadows()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)", { $0.rawValue } as @Sendable (CGWindowImageOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)", { CGWindowImageOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)", { $0 != $1 } as @Sendable (CGWindowImageOption, CGWindowImageOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.shouldBeOpaque()", { CGWindowImageOption.shouldBeOpaque } as @Sendable () -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.shouldBeOpaque()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)", { $0.rawValue } as @Sendable (CGWindowImageOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)", { CGWindowImageOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowImageOption)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)", { $0 != $1 } as @Sendable (CGWindowImageOption, CGWindowImageOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowImageOption.!=(CGWindowImageOption,CGWindowImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.assistiveTechHighWindow()", { CGWindowLevelKey.assistiveTechHighWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.assistiveTechHighWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.backstopMenu()", { CGWindowLevelKey.backstopMenu } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.backstopMenu()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.baseWindow()", { CGWindowLevelKey.baseWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.baseWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.cursorWindow()", { CGWindowLevelKey.cursorWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.cursorWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2736(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.desktopIconWindow()", { CGWindowLevelKey.desktopIconWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.desktopIconWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.desktopWindow()", { CGWindowLevelKey.desktopWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.desktopWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.dockWindow()", { CGWindowLevelKey.dockWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.dockWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.draggingWindow()", { CGWindowLevelKey.draggingWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.draggingWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.floatingWindow()", { CGWindowLevelKey.floatingWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.floatingWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.helpWindow()", { CGWindowLevelKey.helpWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.helpWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.mainMenuWindow()", { CGWindowLevelKey.mainMenuWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.mainMenuWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2784(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.maximumWindow()", { CGWindowLevelKey.maximumWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.maximumWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.minimumWindow()", { CGWindowLevelKey.minimumWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.minimumWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.modalPanelWindow()", { CGWindowLevelKey.modalPanelWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.modalPanelWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.normalWindow()", { CGWindowLevelKey.normalWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.normalWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.numberOfWindowLevelKeys()", { CGWindowLevelKey.numberOfWindowLevelKeys } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.numberOfWindowLevelKeys()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.overlayWindow()", { CGWindowLevelKey.overlayWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.overlayWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть2832(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.popUpMenuWindow()", { CGWindowLevelKey.popUpMenuWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.popUpMenuWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.screenSaverWindow()", { CGWindowLevelKey.screenSaverWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.screenSaverWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.statusWindow()", { CGWindowLevelKey.statusWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.statusWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.tornOffMenuWindow()", { CGWindowLevelKey.tornOffMenuWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.tornOffMenuWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.utilityWindow()", { CGWindowLevelKey.utilityWindow } as @Sendable () -> CGWindowLevelKey)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.utilityWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)", { CGWindowLevelKey(rawValue: $0) } as @Sendable (Int32) -> CGWindowLevelKey?)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)", { $0 != $1 } as @Sendable (CGWindowLevelKey, CGWindowLevelKey) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowLevelKey.!=(CGWindowLevelKey,CGWindowLevelKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.excludeDesktopElements()", { CGWindowListOption.excludeDesktopElements } as @Sendable () -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.excludeDesktopElements()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)", { $0.rawValue } as @Sendable (CGWindowListOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.init(rawValue:UInt32)", { CGWindowListOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)", { $0 != $1 } as @Sendable (CGWindowListOption, CGWindowListOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.optionAll()", { CGWindowListOption.optionAll } as @Sendable () -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.optionAll()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)", { $0.rawValue } as @Sendable (CGWindowListOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.init(rawValue:UInt32)", { CGWindowListOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)", { $0 != $1 } as @Sendable (CGWindowListOption, CGWindowListOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть2880(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.optionIncludingWindow()", { CGWindowListOption.optionIncludingWindow } as @Sendable () -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.optionIncludingWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)", { $0.rawValue } as @Sendable (CGWindowListOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.init(rawValue:UInt32)", { CGWindowListOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)", { $0 != $1 } as @Sendable (CGWindowListOption, CGWindowListOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.optionOnScreenAboveWindow()", { CGWindowListOption.optionOnScreenAboveWindow } as @Sendable () -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.optionOnScreenAboveWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)", { $0.rawValue } as @Sendable (CGWindowListOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.init(rawValue:UInt32)", { CGWindowListOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)", { $0 != $1 } as @Sendable (CGWindowListOption, CGWindowListOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.optionOnScreenBelowWindow()", { CGWindowListOption.optionOnScreenBelowWindow } as @Sendable () -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.optionOnScreenBelowWindow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)", { $0.rawValue } as @Sendable (CGWindowListOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.init(rawValue:UInt32)", { CGWindowListOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)", { $0 != $1 } as @Sendable (CGWindowListOption, CGWindowListOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.optionOnScreenOnly()", { CGWindowListOption.optionOnScreenOnly } as @Sendable () -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.optionOnScreenOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)", { $0.rawValue } as @Sendable (CGWindowListOption) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.init(rawValue:UInt32)", { CGWindowListOption(rawValue: $0) } as @Sendable (UInt32) -> CGWindowListOption)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)", { $0 != $1 } as @Sendable (CGWindowListOption, CGWindowListOption) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowListOption.!=(CGWindowListOption,CGWindowListOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.none()", { CGWindowSharingType.none } as @Sendable () -> CGWindowSharingType)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.rawValue(CGWindowSharingType)", { $0.rawValue } as @Sendable (CGWindowSharingType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.rawValue(CGWindowSharingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.init(rawValue:UInt32)", { CGWindowSharingType(rawValue: $0) } as @Sendable (UInt32) -> CGWindowSharingType?)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.!=(CGWindowSharingType,CGWindowSharingType)", { $0 != $1 } as @Sendable (CGWindowSharingType, CGWindowSharingType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.!=(CGWindowSharingType,CGWindowSharingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.readOnly()", { CGWindowSharingType.readOnly } as @Sendable () -> CGWindowSharingType)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.readOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.rawValue(CGWindowSharingType)", { $0.rawValue } as @Sendable (CGWindowSharingType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.rawValue(CGWindowSharingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.init(rawValue:UInt32)", { CGWindowSharingType(rawValue: $0) } as @Sendable (UInt32) -> CGWindowSharingType?)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.!=(CGWindowSharingType,CGWindowSharingType)", { $0 != $1 } as @Sendable (CGWindowSharingType, CGWindowSharingType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.!=(CGWindowSharingType,CGWindowSharingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.readWrite()", { CGWindowSharingType.readWrite } as @Sendable () -> CGWindowSharingType)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.readWrite()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.rawValue(CGWindowSharingType)", { $0.rawValue } as @Sendable (CGWindowSharingType) -> UInt32)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.rawValue(CGWindowSharingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.init(rawValue:UInt32)", { CGWindowSharingType(rawValue: $0) } as @Sendable (UInt32) -> CGWindowSharingType?)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreGraphics.CGWindowSharingType.!=(CGWindowSharingType,CGWindowSharingType)", { $0 != $1 } as @Sendable (CGWindowSharingType, CGWindowSharingType) -> Bool)
    } else {
        try обработать("CoreGraphics.CGWindowSharingType.!=(CGWindowSharingType,CGWindowSharingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть2928(_ память: inout ПамятьAPI) throws {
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
