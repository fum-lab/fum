// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
import Metal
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
#if canImport(Metal)
import CoreGraphics
import Foundation
import Metal

/// Адаптер принимает только доверенную программу шейдера.
public struct РастрMetal {
    public enum Ошибка: Int, CustomNSError {
        case устройство = 1, предел = 2, команда = 3, выполнение = 4
        public static var errorDomain: String { "FUMA.Metal" }
        public var errorCode: Int { rawValue }
    }
    public let исходник: String
    public var устройство: String { gpu.name }
    private let gpu: any MTLDevice
    private let очередь: any MTLCommandQueue
    private let конвейер: any MTLComputePipelineState

    /// Шейдер уже располагает строки маски сверху вниз, как требует источник изображения.
    public static func изображениеМаски(_ маска: [UInt8], ширина: Int, высота: Int) throws -> CGImage {
        guard (1...2048).contains(ширина), (1...2048).contains(высота), маска.count == ширина * высота
        else { throw Ошибка.предел }
        guard let буфер = CGDataProvider(data: Data(маска) as CFData),
              let изображение = CGImage(width: ширина, height: высота, bitsPerComponent: 8,
                  bitsPerPixel: 8, bytesPerRow: ширина, space: CGColorSpaceCreateDeviceGray(),
                  bitmapInfo: [], provider: буфер, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
        else { throw Ошибка.выполнение }
        return изображение
    }

    public static func покрытие(_ пути: [[[Int]]], _ ширина: Int, _ высота: Int, msl: String) throws -> [UInt8] {
        guard (1...64).contains(ширина), (1...64).contains(высота),
              пути.count <= 128 else { throw Ошибка.предел }
        var сцена = Сцена()
        for путь in пути { try сцена.добавить(путь, масштаб: 1, x: 0, y: 0) }
        let растр = try РастрMetal(msl: msl)
        return try растр.маска(сцена, ширина: ширина, высота: высота)
    }

    init(msl: String) throws {
        guard let gpu = MTLCreateSystemDefaultDevice(), let очередь = gpu.makeCommandQueue() else {
            throw Ошибка.устройство
        }

        let библиотека = try gpu.makeLibrary(source: msl, options: nil)
        guard let функция = библиотека.makeFunction(name: "coverage") else { throw Ошибка.команда }
        конвейер = try gpu.makeComputePipelineState(function: функция)
        self.gpu = gpu
        self.очередь = очередь
        исходник = msl
    }

    public struct Сцена {
        fileprivate struct Контур {
            let рёбра: Range<Int>
            let минимум, максимум: SIMD2<Float>
        }
        fileprivate var рёбра: [SIMD4<Float>] = []
        fileprivate var контуры: [Контур] = []
        public init() {}
        public mutating func добавить(_ команды: [[Int]], масштаб: Double, x: Double, y: Double,
                                      зеркально: Bool = false) throws {
            guard (3...258).contains(команды.count), команды[0].first == 0, команды[0].count == 3,
                  команды.last == [3], масштаб > 0, масштаб.isFinite,
                  рёбра.count + команды.count * 2 <= 262_144 else { throw Ошибка.предел }
            func точка(_ к: [Int], _ i: Int) throws -> SIMD2<Float> {
                let a = x + Double(к[i]) * (зеркально ? -масштаб : масштаб) / 2, b = y + Double(к[i+1]) * масштаб / 2
                guard abs(a) <= 16384, abs(b) <= 16384 else { throw Ошибка.предел }
                return SIMD2(Float(a),Float(b))
            }
            let начало = try точка(команды[0], 1)
            var p = начало
            var новые: [SIMD4<Float>] = []
            var минимум = начало
            var максимум = начало
            for (i, к) in команды.dropFirst().enumerated() {
                let q, c: SIMD2<Float>
                switch к.first {
                case 1 where к.count == 3: q = try точка(к,1); c = p
                case 2 where к.count == 5: c = try точка(к,1); q = try точка(к,3)
                case 3 where i == команды.count - 2: q = начало; c = p
                default: throw Ошибка.команда
                }
                if p != q || c != p {
                    новые.append(SIMD4(p.x,p.y,q.x,q.y))
                    новые.append(SIMD4(c.x,c.y,к.first == 2 ? 1 : 0,0))
                    минимум = SIMD2(min(минимум.x, q.x, c.x), min(минимум.y, q.y, c.y))
                    максимум = SIMD2(max(максимум.x, q.x, c.x), max(максимум.y, q.y, c.y))
                }
                p = q
            }
            if !новые.isEmpty {
                let диапазон = рёбра.count..<(рёбра.count + новые.count)
                контуры.append(.init(рёбра: диапазон, минимум: минимум, максимум: максимум))
                рёбра += новые
            }
        }
    }

    public struct Кадр {
        let покрытие: any MTLBuffer
        public let ширина, высота: Int
        public var устройство: any MTLDevice { покрытие.device }

        public func прочитатьМаску() throws -> [UInt8] {
            let число = ширина * высота
            let указатель = покрытие.contents().bindMemory(to: UInt32.self, capacity: число)
            return try withExtendedLifetime(покрытие) {
                try UnsafeBufferPointer(start: указатель, count: число).map {
                    guard let уровень = UInt8(exactly: $0) else { throw Ошибка.выполнение }
                    return уровень
                }
            }
        }
    }

    public func маска(_ сцена: Сцена, ширина: Int, высота: Int) throws -> [UInt8] {
        try кадр(сцена, ширина: ширина, высота: высота).прочитатьМаску()
    }

    struct Заливка {
        let x, y: Range<Int>
    }

    /// Участок заливки совпадает с целью удаления. Чёрные пиксели глифа сохраняются.
    func выделитьУдаление(_ заливки: [Заливка], на кадр: Кадр) {
        let пиксели = кадр.покрытие.contents().bindMemory(to: UInt32.self, capacity: кадр.ширина * кадр.высота)
        for заливка in заливки {
            let x = заливка.x.clamped(to: 0..<кадр.ширина)
            let y = заливка.y.clamped(to: 0..<кадр.высота)
            for строка in y {
                let начало = (кадр.высота - 1 - строка) * кадр.ширина
                for столбец in x {
                    let индекс = начало + столбец
                    пиксели[индекс] += ((255 - пиксели[индекс]) * 86 + 127) / 255
                }
            }
        }
    }

    func наложитьМетку(_ команды: [[Int]], х: Int, зеркально: Bool,
                      на кадр: Кадр, сохраняя заливки: [Заливка]) throws -> Кадр {
        var сцена = Сцена()
        try сцена.добавить(команды, масштаб: 1, x: Double(х), y: 0, зеркально: зеркально)
        guard let контур = сцена.контуры.first else { return кадр }
        let лево = max(0, Int(контур.минимум.x.rounded(.down)))
        let право = min(кадр.ширина, Int(контур.максимум.x.rounded(.up)))
        let низ = max(0, Int(контур.минимум.y.rounded(.down)))
        let верх = min(кадр.высота, Int(контур.максимум.y.rounded(.up)))
        guard лево < право, низ < верх else { return кадр }

        var участок = Сцена()
        try участок.добавить(команды, масштаб: 1, x: Double(х - лево), y: Double(-низ), зеркально: зеркально)
        let ширинаМетки = право - лево
        let высотаМетки = верх - низ
        let маска = try self.кадр(участок, ширина: ширинаМетки, высота: высотаМетки)
        guard let буфер = gpu.makeBuffer(bytes: кадр.покрытие.contents(), length: кадр.покрытие.length,
                                         options: .storageModeShared) else { throw Ошибка.устройство }
        let фон = буфер.contents().bindMemory(to: UInt32.self, capacity: кадр.ширина * кадр.высота)
        let метка = маска.покрытие.contents().bindMemory(to: UInt32.self, capacity: ширинаМетки * высотаМетки)
        withExtendedLifetime(маска) {
            for y in 0..<высотаМетки {
                let строка = (кадр.высота - верх + y) * кадр.ширина + лево
                let занятые = заливки.filter { $0.y.contains(верх - 1 - y) }
                for x in 0..<ширинаМетки {
                    if занятые.contains(where: { $0.x.contains(лево + x) }) { continue }
                    фон[строка + x] = max(фон[строка + x], метка[y * ширинаМетки + x])
                }
            }
        }
        return Кадр(покрытие: буфер, ширина: кадр.ширина, высота: кадр.высота)
    }

    public func кадр(_ сцена: Сцена, ширина: Int, высота: Int) throws -> Кадр {
        guard (1...2048).contains(ширина), (1...2048).contains(высота) else { throw Ошибка.предел }
        let число = ширина * высота
        let байтовПикселя = MemoryLayout<UInt32>.stride
        guard let выход = gpu.makeBuffer(length: число * байтовПикселя, options: .storageModeShared)
        else { throw Ошибка.устройство }
        выход.contents().bindMemory(to: UInt32.self, capacity: число).initialize(repeating: 0, count: число)
        let кадр = Кадр(покрытие: выход, ширина: ширина, высота: высота)
        guard !сцена.рёбра.isEmpty else { return кадр }

        // Концы рёбер и контрольные точки ограничивают кривые. За их пределами покрытие равно нулю.
        var минимум = SIMD2<Float>(repeating: .infinity)
        var максимум = SIMD2<Float>(repeating: -.infinity)
        for контур in сцена.контуры {
            минимум = SIMD2(min(минимум.x, контур.минимум.x), min(минимум.y, контур.минимум.y))
            максимум = SIMD2(max(максимум.x, контур.максимум.x), max(максимум.y, контур.максимум.y))
        }
        let слева = max(0, Int(минимум.x.rounded(.down)))
        let снизу = max(0, Int(минимум.y.rounded(.down)))
        let справа = min(ширина, Int(максимум.x.rounded(.up)))
        let сверху = min(высота, Int(максимум.y.rounded(.up)))
        guard справа > слева, сверху > снизу else { return кадр }
        guard let команда = очередь.makeCommandBuffer() else { throw Ошибка.устройство }
        let рёбра = stride(from: 0, to: сцена.рёбра.count, by: 2).map { индекс in
            let ребро = сцена.рёбра[индекс]
            let контроль = сцена.рёбра[индекс + 1]
            return (ребро, контроль, min(ребро.y, ребро.w, контроль.y), max(ребро.y, ребро.w, контроль.y))
        }
        let группа = конвейер.threadExecutionWidth
        var бюджет = 500_000_000
        func записатьПлитку(лево: Int, право: Int, низ: Int, верх: Int,
                            контуры: [Сцена.Контур]) throws {
            // За границей замкнутого контура его вклад в число обходов равен нулю.
            let пересекают = контуры.lazy.filter { $0.минимум.x < Float(право) && $0.максимум.x > Float(лево) }
                .flatMap { рёбра[($0.рёбра.lowerBound / 2)..<($0.рёбра.upperBound / 2)] }
                .filter { $0.2 < Float(верх) && $0.3 > Float(низ) }
            let рёбраПлитки = Array(пересекают)
            guard !рёбраПлитки.isEmpty else { return }
            let ширинаОбласти = право - лево
            let байтовСтроки = ширинаОбласти * байтовПикселя
            let площадь = ширинаОбласти * (верх - низ)
            let стоимость = площадь * рёбраПлитки.count
            guard рёбраПлитки.count <= 4096, стоимость <= бюджет else { throw Ошибка.предел }
            бюджет -= стоимость
            let смещение = SIMD4<Float>(Float(лево), Float(низ), Float(лево), Float(низ))
            let контрольноеСмещение = SIMD4<Float>(Float(лево), Float(низ), 0, 0)
            let данные = рёбраПлитки.flatMap { [$0.0 - смещение, $0.1 - контрольноеСмещение] }
            let вход = данные.withUnsafeBytes { gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count, options: .storageModeShared) }
            guard let вход, let область = gpu.makeBuffer(length: площадь * байтовПикселя, options: .storageModeShared),
                  let вычисление = команда.makeComputeCommandEncoder() else { throw Ошибка.устройство }
            область.contents().bindMemory(to: UInt32.self, capacity: площадь).initialize(repeating: UInt32.max, count: площадь)
            var размер = SIMD4<UInt32>(UInt32(ширинаОбласти), UInt32(верх - низ), UInt32(рёбраПлитки.count), 0)
            вычисление.setComputePipelineState(конвейер)
            вычисление.setBuffer(вход, offset: 0, index: 0)
            вычисление.setBytes(&размер, length: MemoryLayout<SIMD4<UInt32>>.stride, index: 1)
            вычисление.setBuffer(область, offset: 0, index: 2)
            вычисление.dispatchThreadgroups(MTLSize(width: (площадь + группа - 1) / группа, height: 1, depth: 1),
                threadsPerThreadgroup: MTLSize(width: группа, height: 1, depth: 1))
            вычисление.endEncoding()

            guard let копирование = команда.makeBlitCommandEncoder() else { throw Ошибка.устройство }
            for строка in 0..<(верх - низ) {
                let начало = ((высота - верх + строка) * ширина + лево) * байтовПикселя
                копирование.copy(from: область, sourceOffset: строка * байтовСтроки,
                    to: выход, destinationOffset: начало, size: байтовСтроки)
            }
            копирование.endEncoding()
        }
        for низ in stride(from: снизу, to: сверху, by: 16) {
            let верх = min(низ + 16, сверху)
            let контуры = сцена.контуры.filter { $0.минимум.y < Float(верх) && $0.максимум.y > Float(низ) }
            for лево in stride(from: слева, to: справа, by: 128) {
                try записатьПлитку(лево: лево, право: min(лево + 128, справа), низ: низ,
                    верх: верх, контуры: контуры)
            }
        }
        команда.commit()
        команда.waitUntilCompleted()
        guard команда.status == .completed else { throw Ошибка.выполнение }
        return кадр
    }
}
#endif

let шейдерMetal = "// @generated FUMA | fuma/packages/растр-metal/определение.json\n#include <metal_stdlib>\nusing namespace metal;\nconstant int N = 4;\nstruct Edge { float4 ab; float4 control; };\nkernel void coverage(device const Edge *edges [[buffer(0)]],\n                     constant uint4 &size [[buffer(1)]],\n                     device uint *out [[buffer(2)]],\n                     uint id [[thread_position_in_grid]]) {\n    if (id >= size.x * size.y) return;\n    float2 origin(id % size.x, size.y - 1 - id / size.x);\n    int winding[N*N] = {};\n    for (uint k = 0; k < size.z; ++k) {\n        Edge e = edges[k];\n        float2 a = e.ab.xy, b = e.ab.zw, c = e.control.xy;\n        float2 lo = min(min(a,b),c), hi = max(max(a,b),c);\n        if (hi.x <= origin.x || hi.y <= origin.y || lo.y >= origin.y+1) continue;\n        // Entirely to the right: internal upward/downward crossings cancel.\n        int count = (e.control.z == 0 || lo.x >= origin.x+1) ? 1 : 32;\n        float2 p = a;\n        for (int step = 1; step <= count; ++step) {\n            float t = float(step)/count;\n            float2 q = step == count ? b : mix(mix(a,c,t),mix(c,b,t),t);\n            for (int j = 0; j < N; ++j) {\n                float y = origin.y + (j+0.5f)/N;\n                if ((p.y > y) == (q.y > y)) continue;\n                float x = p.x + (q.x-p.x)*((y-p.y)/(q.y-p.y));\n                for (int i = 0; i < N; ++i) {\n                    if (x > origin.x + (i+0.5f)/N)\n                        winding[j*N+i] += q.y > p.y ? 1 : -1;\n                }\n            }\n            p = q;\n        }\n    }\n    uint covered = 0;\n    for (int i = 0; i < N*N; ++i) covered += winding[i] != 0;\n    out[id] = (covered * 255 + N*N/2) / (N*N);\n}\n"
@MainActor func часть0(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Metal.MTLSizeMake(Int,Int,Int)", Metal.MTLSizeMake as @Sendable (Int, Int, Int) -> MTLSize)
    } else {
        try обработать("Metal.MTLSizeMake(Int,Int,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Metal.MTLSize.width(MTLSize)", { $0.width } as @Sendable (MTLSize) -> Int)
    } else {
        try обработать("Metal.MTLSize.width(MTLSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Metal.MTLSize.height(MTLSize)", { $0.height } as @Sendable (MTLSize) -> Int)
    } else {
        try обработать("Metal.MTLSize.height(MTLSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Metal.MTLSize.depth(MTLSize)", { $0.depth } as @Sendable (MTLSize) -> Int)
    } else {
        try обработать("Metal.MTLSize.depth(MTLSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "FUMA.Metal.coverage(Paths,Int,Int)", { try РастрMetal.покрытие($0,$1,$2,msl:шейдерMetal) } as @Sendable ([[[Int]]],Int,Int) throws -> [UInt8])
    try выполнить(&память, "FUMA.Metal.coverage(Paths,Int,Int)", { try РастрMetal.покрытие($0,$1,$2,msl:шейдерMetal) } as @Sendable ([[[Int]]],Int,Int) throws -> [UInt8])
}
do {
    var память = ПамятьAPI()
    try часть0(&память)
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
