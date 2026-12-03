// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
import ModelIO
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
        try выполнить(&память, "ModelIO.MDLAnimatedValueInterpolation.constant()", { MDLAnimatedValueInterpolation.constant } as @Sendable () -> MDLAnimatedValueInterpolation)
    } else {
        try обработать("ModelIO.MDLAnimatedValueInterpolation.constant()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLAnimatedValueInterpolation.rawValue(MDLAnimatedValueInterpolation)", { $0.rawValue } as @Sendable (MDLAnimatedValueInterpolation) -> UInt)
    } else {
        try обработать("ModelIO.MDLAnimatedValueInterpolation.rawValue(MDLAnimatedValueInterpolation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLAnimatedValueInterpolation.init(rawValue:UInt)", { MDLAnimatedValueInterpolation(rawValue: $0) } as @Sendable (UInt) -> MDLAnimatedValueInterpolation?)
    } else {
        try обработать("ModelIO.MDLAnimatedValueInterpolation.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLAnimatedValueInterpolation.!=(MDLAnimatedValueInterpolation,MDLAnimatedValueInterpolation)", { $0 != $1 } as @Sendable (MDLAnimatedValueInterpolation, MDLAnimatedValueInterpolation) -> Bool)
    } else {
        try обработать("ModelIO.MDLAnimatedValueInterpolation.!=(MDLAnimatedValueInterpolation,MDLAnimatedValueInterpolation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLAnimatedValueInterpolation.linear()", { MDLAnimatedValueInterpolation.linear } as @Sendable () -> MDLAnimatedValueInterpolation)
    } else {
        try обработать("ModelIO.MDLAnimatedValueInterpolation.linear()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLAnimatedValueInterpolation.rawValue(MDLAnimatedValueInterpolation)", { $0.rawValue } as @Sendable (MDLAnimatedValueInterpolation) -> UInt)
    } else {
        try обработать("ModelIO.MDLAnimatedValueInterpolation.rawValue(MDLAnimatedValueInterpolation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLAnimatedValueInterpolation.init(rawValue:UInt)", { MDLAnimatedValueInterpolation(rawValue: $0) } as @Sendable (UInt) -> MDLAnimatedValueInterpolation?)
    } else {
        try обработать("ModelIO.MDLAnimatedValueInterpolation.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLAnimatedValueInterpolation.!=(MDLAnimatedValueInterpolation,MDLAnimatedValueInterpolation)", { $0 != $1 } as @Sendable (MDLAnimatedValueInterpolation, MDLAnimatedValueInterpolation) -> Bool)
    } else {
        try обработать("ModelIO.MDLAnimatedValueInterpolation.!=(MDLAnimatedValueInterpolation,MDLAnimatedValueInterpolation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLCameraProjection.orthographic()", { MDLCameraProjection.orthographic } as @Sendable () -> MDLCameraProjection)
    } else {
        try обработать("ModelIO.MDLCameraProjection.orthographic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLCameraProjection.rawValue(MDLCameraProjection)", { $0.rawValue } as @Sendable (MDLCameraProjection) -> UInt)
    } else {
        try обработать("ModelIO.MDLCameraProjection.rawValue(MDLCameraProjection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLCameraProjection.init(rawValue:UInt)", { MDLCameraProjection(rawValue: $0) } as @Sendable (UInt) -> MDLCameraProjection?)
    } else {
        try обработать("ModelIO.MDLCameraProjection.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLCameraProjection.!=(MDLCameraProjection,MDLCameraProjection)", { $0 != $1 } as @Sendable (MDLCameraProjection, MDLCameraProjection) -> Bool)
    } else {
        try обработать("ModelIO.MDLCameraProjection.!=(MDLCameraProjection,MDLCameraProjection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLCameraProjection.perspective()", { MDLCameraProjection.perspective } as @Sendable () -> MDLCameraProjection)
    } else {
        try обработать("ModelIO.MDLCameraProjection.perspective()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLCameraProjection.rawValue(MDLCameraProjection)", { $0.rawValue } as @Sendable (MDLCameraProjection) -> UInt)
    } else {
        try обработать("ModelIO.MDLCameraProjection.rawValue(MDLCameraProjection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLCameraProjection.init(rawValue:UInt)", { MDLCameraProjection(rawValue: $0) } as @Sendable (UInt) -> MDLCameraProjection?)
    } else {
        try обработать("ModelIO.MDLCameraProjection.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLCameraProjection.!=(MDLCameraProjection,MDLCameraProjection)", { $0 != $1 } as @Sendable (MDLCameraProjection, MDLCameraProjection) -> Bool)
    } else {
        try обработать("ModelIO.MDLCameraProjection.!=(MDLCameraProjection,MDLCameraProjection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.double()", { MDLDataPrecision.double } as @Sendable () -> MDLDataPrecision)
    } else {
        try обработать("ModelIO.MDLDataPrecision.double()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.rawValue(MDLDataPrecision)", { $0.rawValue } as @Sendable (MDLDataPrecision) -> UInt)
    } else {
        try обработать("ModelIO.MDLDataPrecision.rawValue(MDLDataPrecision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.init(rawValue:UInt)", { MDLDataPrecision(rawValue: $0) } as @Sendable (UInt) -> MDLDataPrecision?)
    } else {
        try обработать("ModelIO.MDLDataPrecision.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.!=(MDLDataPrecision,MDLDataPrecision)", { $0 != $1 } as @Sendable (MDLDataPrecision, MDLDataPrecision) -> Bool)
    } else {
        try обработать("ModelIO.MDLDataPrecision.!=(MDLDataPrecision,MDLDataPrecision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.float()", { MDLDataPrecision.float } as @Sendable () -> MDLDataPrecision)
    } else {
        try обработать("ModelIO.MDLDataPrecision.float()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.rawValue(MDLDataPrecision)", { $0.rawValue } as @Sendable (MDLDataPrecision) -> UInt)
    } else {
        try обработать("ModelIO.MDLDataPrecision.rawValue(MDLDataPrecision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.init(rawValue:UInt)", { MDLDataPrecision(rawValue: $0) } as @Sendable (UInt) -> MDLDataPrecision?)
    } else {
        try обработать("ModelIO.MDLDataPrecision.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.!=(MDLDataPrecision,MDLDataPrecision)", { $0 != $1 } as @Sendable (MDLDataPrecision, MDLDataPrecision) -> Bool)
    } else {
        try обработать("ModelIO.MDLDataPrecision.!=(MDLDataPrecision,MDLDataPrecision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.undefined()", { MDLDataPrecision.undefined } as @Sendable () -> MDLDataPrecision)
    } else {
        try обработать("ModelIO.MDLDataPrecision.undefined()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.rawValue(MDLDataPrecision)", { $0.rawValue } as @Sendable (MDLDataPrecision) -> UInt)
    } else {
        try обработать("ModelIO.MDLDataPrecision.rawValue(MDLDataPrecision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.init(rawValue:UInt)", { MDLDataPrecision(rawValue: $0) } as @Sendable (UInt) -> MDLDataPrecision?)
    } else {
        try обработать("ModelIO.MDLDataPrecision.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLDataPrecision.!=(MDLDataPrecision,MDLDataPrecision)", { $0 != $1 } as @Sendable (MDLDataPrecision, MDLDataPrecision) -> Bool)
    } else {
        try обработать("ModelIO.MDLDataPrecision.!=(MDLDataPrecision,MDLDataPrecision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.lines()", { MDLGeometryType.lines } as @Sendable () -> MDLGeometryType)
    } else {
        try обработать("ModelIO.MDLGeometryType.lines()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.rawValue(MDLGeometryType)", { $0.rawValue } as @Sendable (MDLGeometryType) -> Int)
    } else {
        try обработать("ModelIO.MDLGeometryType.rawValue(MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.init(rawValue:Int)", { MDLGeometryType(rawValue: $0) } as @Sendable (Int) -> MDLGeometryType?)
    } else {
        try обработать("ModelIO.MDLGeometryType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)", { $0 != $1 } as @Sendable (MDLGeometryType, MDLGeometryType) -> Bool)
    } else {
        try обработать("ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.points()", { MDLGeometryType.points } as @Sendable () -> MDLGeometryType)
    } else {
        try обработать("ModelIO.MDLGeometryType.points()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.rawValue(MDLGeometryType)", { $0.rawValue } as @Sendable (MDLGeometryType) -> Int)
    } else {
        try обработать("ModelIO.MDLGeometryType.rawValue(MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.rawValue(MDLGeometryType)", { $0.rawValue } as @Sendable (MDLGeometryType) -> Int)
    } else {
        try обработать("ModelIO.MDLGeometryType.rawValue(MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.init(rawValue:Int)", { MDLGeometryType(rawValue: $0) } as @Sendable (Int) -> MDLGeometryType?)
    } else {
        try обработать("ModelIO.MDLGeometryType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)", { $0 != $1 } as @Sendable (MDLGeometryType, MDLGeometryType) -> Bool)
    } else {
        try обработать("ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.quads()", { MDLGeometryType.quads } as @Sendable () -> MDLGeometryType)
    } else {
        try обработать("ModelIO.MDLGeometryType.quads()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.rawValue(MDLGeometryType)", { $0.rawValue } as @Sendable (MDLGeometryType) -> Int)
    } else {
        try обработать("ModelIO.MDLGeometryType.rawValue(MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.init(rawValue:Int)", { MDLGeometryType(rawValue: $0) } as @Sendable (Int) -> MDLGeometryType?)
    } else {
        try обработать("ModelIO.MDLGeometryType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)", { $0 != $1 } as @Sendable (MDLGeometryType, MDLGeometryType) -> Bool)
    } else {
        try обработать("ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.triangleStrips()", { MDLGeometryType.triangleStrips } as @Sendable () -> MDLGeometryType)
    } else {
        try обработать("ModelIO.MDLGeometryType.triangleStrips()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.rawValue(MDLGeometryType)", { $0.rawValue } as @Sendable (MDLGeometryType) -> Int)
    } else {
        try обработать("ModelIO.MDLGeometryType.rawValue(MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.init(rawValue:Int)", { MDLGeometryType(rawValue: $0) } as @Sendable (Int) -> MDLGeometryType?)
    } else {
        try обработать("ModelIO.MDLGeometryType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)", { $0 != $1 } as @Sendable (MDLGeometryType, MDLGeometryType) -> Bool)
    } else {
        try обработать("ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.triangles()", { MDLGeometryType.triangles } as @Sendable () -> MDLGeometryType)
    } else {
        try обработать("ModelIO.MDLGeometryType.triangles()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.rawValue(MDLGeometryType)", { $0.rawValue } as @Sendable (MDLGeometryType) -> Int)
    } else {
        try обработать("ModelIO.MDLGeometryType.rawValue(MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.rawValue(MDLGeometryType)", { $0.rawValue } as @Sendable (MDLGeometryType) -> Int)
    } else {
        try обработать("ModelIO.MDLGeometryType.rawValue(MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.init(rawValue:Int)", { MDLGeometryType(rawValue: $0) } as @Sendable (Int) -> MDLGeometryType?)
    } else {
        try обработать("ModelIO.MDLGeometryType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)", { $0 != $1 } as @Sendable (MDLGeometryType, MDLGeometryType) -> Bool)
    } else {
        try обработать("ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.variableTopology()", { MDLGeometryType.variableTopology } as @Sendable () -> MDLGeometryType)
    } else {
        try обработать("ModelIO.MDLGeometryType.variableTopology()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.rawValue(MDLGeometryType)", { $0.rawValue } as @Sendable (MDLGeometryType) -> Int)
    } else {
        try обработать("ModelIO.MDLGeometryType.rawValue(MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.init(rawValue:Int)", { MDLGeometryType(rawValue: $0) } as @Sendable (Int) -> MDLGeometryType?)
    } else {
        try обработать("ModelIO.MDLGeometryType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)", { $0 != $1 } as @Sendable (MDLGeometryType, MDLGeometryType) -> Bool)
    } else {
        try обработать("ModelIO.MDLGeometryType.!=(MDLGeometryType,MDLGeometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.invalid()", { MDLIndexBitDepth.invalid } as @Sendable () -> MDLIndexBitDepth)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.invalid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)", { $0.rawValue } as @Sendable (MDLIndexBitDepth) -> UInt)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.init(rawValue:UInt)", { MDLIndexBitDepth(rawValue: $0) } as @Sendable (UInt) -> MDLIndexBitDepth?)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)", { $0 != $1 } as @Sendable (MDLIndexBitDepth, MDLIndexBitDepth) -> Bool)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.uInt16()", { MDLIndexBitDepth.uInt16 } as @Sendable () -> MDLIndexBitDepth)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.uInt16()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)", { $0.rawValue } as @Sendable (MDLIndexBitDepth) -> UInt)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.init(rawValue:UInt)", { MDLIndexBitDepth(rawValue: $0) } as @Sendable (UInt) -> MDLIndexBitDepth?)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)", { $0 != $1 } as @Sendable (MDLIndexBitDepth, MDLIndexBitDepth) -> Bool)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.uInt32()", { MDLIndexBitDepth.uInt32 } as @Sendable () -> MDLIndexBitDepth)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.uInt32()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)", { $0.rawValue } as @Sendable (MDLIndexBitDepth) -> UInt)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.init(rawValue:UInt)", { MDLIndexBitDepth(rawValue: $0) } as @Sendable (UInt) -> MDLIndexBitDepth?)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)", { $0 != $1 } as @Sendable (MDLIndexBitDepth, MDLIndexBitDepth) -> Bool)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.uInt8()", { MDLIndexBitDepth.uInt8 } as @Sendable () -> MDLIndexBitDepth)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.uInt8()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)", { $0.rawValue } as @Sendable (MDLIndexBitDepth) -> UInt)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.init(rawValue:UInt)", { MDLIndexBitDepth(rawValue: $0) } as @Sendable (UInt) -> MDLIndexBitDepth?)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)", { $0 != $1 } as @Sendable (MDLIndexBitDepth, MDLIndexBitDepth) -> Bool)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.uint16()", { MDLIndexBitDepth.uint16 } as @Sendable () -> MDLIndexBitDepth)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.uint16()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)", { $0.rawValue } as @Sendable (MDLIndexBitDepth) -> UInt)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.init(rawValue:UInt)", { MDLIndexBitDepth(rawValue: $0) } as @Sendable (UInt) -> MDLIndexBitDepth?)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)", { $0 != $1 } as @Sendable (MDLIndexBitDepth, MDLIndexBitDepth) -> Bool)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.uint32()", { MDLIndexBitDepth.uint32 } as @Sendable () -> MDLIndexBitDepth)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.uint32()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)", { $0.rawValue } as @Sendable (MDLIndexBitDepth) -> UInt)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.init(rawValue:UInt)", { MDLIndexBitDepth(rawValue: $0) } as @Sendable (UInt) -> MDLIndexBitDepth?)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)", { $0 != $1 } as @Sendable (MDLIndexBitDepth, MDLIndexBitDepth) -> Bool)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.uint8()", { MDLIndexBitDepth.uint8 } as @Sendable () -> MDLIndexBitDepth)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.uint8()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)", { $0.rawValue } as @Sendable (MDLIndexBitDepth) -> UInt)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.rawValue(MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.init(rawValue:UInt)", { MDLIndexBitDepth(rawValue: $0) } as @Sendable (UInt) -> MDLIndexBitDepth?)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)", { $0 != $1 } as @Sendable (MDLIndexBitDepth, MDLIndexBitDepth) -> Bool)
    } else {
        try обработать("ModelIO.MDLIndexBitDepth.!=(MDLIndexBitDepth,MDLIndexBitDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.ambient()", { MDLLightType.ambient } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.ambient()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.directional()", { MDLLightType.directional } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.directional()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.discArea()", { MDLLightType.discArea } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.discArea()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.environment()", { MDLLightType.environment } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.environment()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.linear()", { MDLLightType.linear } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.linear()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.photometric()", { MDLLightType.photometric } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.photometric()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.point()", { MDLLightType.point } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.point()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.probe()", { MDLLightType.probe } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.probe()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rectangularArea()", { MDLLightType.rectangularArea } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.rectangularArea()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.spot()", { MDLLightType.spot } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.spot()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.superElliptical()", { MDLLightType.superElliptical } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.superElliptical()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.unknown()", { MDLLightType.unknown } as @Sendable () -> MDLLightType)
    } else {
        try обработать("ModelIO.MDLLightType.unknown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.rawValue(MDLLightType)", { $0.rawValue } as @Sendable (MDLLightType) -> UInt)
    } else {
        try обработать("ModelIO.MDLLightType.rawValue(MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.init(rawValue:UInt)", { MDLLightType(rawValue: $0) } as @Sendable (UInt) -> MDLLightType?)
    } else {
        try обработать("ModelIO.MDLLightType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)", { $0 != $1 } as @Sendable (MDLLightType, MDLLightType) -> Bool)
    } else {
        try обработать("ModelIO.MDLLightType.!=(MDLLightType,MDLLightType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.back()", { MDLMaterialFace.back } as @Sendable () -> MDLMaterialFace)
    } else {
        try обработать("ModelIO.MDLMaterialFace.back()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.rawValue(MDLMaterialFace)", { $0.rawValue } as @Sendable (MDLMaterialFace) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialFace.rawValue(MDLMaterialFace)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.init(rawValue:UInt)", { MDLMaterialFace(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialFace?)
    } else {
        try обработать("ModelIO.MDLMaterialFace.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.!=(MDLMaterialFace,MDLMaterialFace)", { $0 != $1 } as @Sendable (MDLMaterialFace, MDLMaterialFace) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialFace.!=(MDLMaterialFace,MDLMaterialFace)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.doubleSided()", { MDLMaterialFace.doubleSided } as @Sendable () -> MDLMaterialFace)
    } else {
        try обработать("ModelIO.MDLMaterialFace.doubleSided()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.rawValue(MDLMaterialFace)", { $0.rawValue } as @Sendable (MDLMaterialFace) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialFace.rawValue(MDLMaterialFace)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.init(rawValue:UInt)", { MDLMaterialFace(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialFace?)
    } else {
        try обработать("ModelIO.MDLMaterialFace.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.!=(MDLMaterialFace,MDLMaterialFace)", { $0 != $1 } as @Sendable (MDLMaterialFace, MDLMaterialFace) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialFace.!=(MDLMaterialFace,MDLMaterialFace)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.front()", { MDLMaterialFace.front } as @Sendable () -> MDLMaterialFace)
    } else {
        try обработать("ModelIO.MDLMaterialFace.front()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.rawValue(MDLMaterialFace)", { $0.rawValue } as @Sendable (MDLMaterialFace) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialFace.rawValue(MDLMaterialFace)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.init(rawValue:UInt)", { MDLMaterialFace(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialFace?)
    } else {
        try обработать("ModelIO.MDLMaterialFace.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialFace.!=(MDLMaterialFace,MDLMaterialFace)", { $0 != $1 } as @Sendable (MDLMaterialFace, MDLMaterialFace) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialFace.!=(MDLMaterialFace,MDLMaterialFace)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialMipMapFilterMode.linear()", { MDLMaterialMipMapFilterMode.linear } as @Sendable () -> MDLMaterialMipMapFilterMode)
    } else {
        try обработать("ModelIO.MDLMaterialMipMapFilterMode.linear()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialMipMapFilterMode.rawValue(MDLMaterialMipMapFilterMode)", { $0.rawValue } as @Sendable (MDLMaterialMipMapFilterMode) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialMipMapFilterMode.rawValue(MDLMaterialMipMapFilterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialMipMapFilterMode.init(rawValue:UInt)", { MDLMaterialMipMapFilterMode(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialMipMapFilterMode?)
    } else {
        try обработать("ModelIO.MDLMaterialMipMapFilterMode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialMipMapFilterMode.!=(MDLMaterialMipMapFilterMode,MDLMaterialMipMapFilterMode)", { $0 != $1 } as @Sendable (MDLMaterialMipMapFilterMode, MDLMaterialMipMapFilterMode) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialMipMapFilterMode.!=(MDLMaterialMipMapFilterMode,MDLMaterialMipMapFilterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialMipMapFilterMode.nearest()", { MDLMaterialMipMapFilterMode.nearest } as @Sendable () -> MDLMaterialMipMapFilterMode)
    } else {
        try обработать("ModelIO.MDLMaterialMipMapFilterMode.nearest()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialMipMapFilterMode.rawValue(MDLMaterialMipMapFilterMode)", { $0.rawValue } as @Sendable (MDLMaterialMipMapFilterMode) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialMipMapFilterMode.rawValue(MDLMaterialMipMapFilterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialMipMapFilterMode.init(rawValue:UInt)", { MDLMaterialMipMapFilterMode(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialMipMapFilterMode?)
    } else {
        try обработать("ModelIO.MDLMaterialMipMapFilterMode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialMipMapFilterMode.!=(MDLMaterialMipMapFilterMode,MDLMaterialMipMapFilterMode)", { $0 != $1 } as @Sendable (MDLMaterialMipMapFilterMode, MDLMaterialMipMapFilterMode) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialMipMapFilterMode.!=(MDLMaterialMipMapFilterMode,MDLMaterialMipMapFilterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.URL()", { MDLMaterialPropertyType.URL } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.URL()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.buffer()", { MDLMaterialPropertyType.buffer } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.buffer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.color()", { MDLMaterialPropertyType.color } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.color()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.float()", { MDLMaterialPropertyType.float } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.float()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.float2()", { MDLMaterialPropertyType.float2 } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.float2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.float3()", { MDLMaterialPropertyType.float3 } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.float3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.float4()", { MDLMaterialPropertyType.float4 } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.float4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.matrix44()", { MDLMaterialPropertyType.matrix44 } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.matrix44()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.none()", { MDLMaterialPropertyType.none } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.string()", { MDLMaterialPropertyType.string } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.string()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.texture()", { MDLMaterialPropertyType.texture } as @Sendable () -> MDLMaterialPropertyType)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.texture()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)", { $0.rawValue } as @Sendable (MDLMaterialPropertyType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.rawValue(MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)", { MDLMaterialPropertyType(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialPropertyType?)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)", { $0 != $1 } as @Sendable (MDLMaterialPropertyType, MDLMaterialPropertyType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialPropertyType.!=(MDLMaterialPropertyType,MDLMaterialPropertyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.ambientOcclusion()", { MDLMaterialSemantic.ambientOcclusion } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.ambientOcclusion()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.ambientOcclusionScale()", { MDLMaterialSemantic.ambientOcclusionScale } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.ambientOcclusionScale()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.anisotropic()", { MDLMaterialSemantic.anisotropic } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.anisotropic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.anisotropicRotation()", { MDLMaterialSemantic.anisotropicRotation } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.anisotropicRotation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.baseColor()", { MDLMaterialSemantic.baseColor } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.baseColor()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.bump()", { MDLMaterialSemantic.bump } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.bump()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.clearcoat()", { MDLMaterialSemantic.clearcoat } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.clearcoat()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.clearcoatGloss()", { MDLMaterialSemantic.clearcoatGloss } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.clearcoatGloss()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.displacement()", { MDLMaterialSemantic.displacement } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.displacement()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.displacementScale()", { MDLMaterialSemantic.displacementScale } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.displacementScale()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.emission()", { MDLMaterialSemantic.emission } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.emission()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.interfaceIndexOfRefraction()", { MDLMaterialSemantic.interfaceIndexOfRefraction } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.interfaceIndexOfRefraction()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.materialIndexOfRefraction()", { MDLMaterialSemantic.materialIndexOfRefraction } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.materialIndexOfRefraction()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.metallic()", { MDLMaterialSemantic.metallic } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.metallic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.none()", { MDLMaterialSemantic.none } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.objectSpaceNormal()", { MDLMaterialSemantic.objectSpaceNormal } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.objectSpaceNormal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.opacity()", { MDLMaterialSemantic.opacity } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.opacity()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.roughness()", { MDLMaterialSemantic.roughness } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.roughness()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.sheen()", { MDLMaterialSemantic.sheen } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.sheen()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.sheenTint()", { MDLMaterialSemantic.sheenTint } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.sheenTint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.specular()", { MDLMaterialSemantic.specular } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.specular()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.specularExponent()", { MDLMaterialSemantic.specularExponent } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.specularExponent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.specularTint()", { MDLMaterialSemantic.specularTint } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.specularTint()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.subsurface()", { MDLMaterialSemantic.subsurface } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.subsurface()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.tangentSpaceNormal()", { MDLMaterialSemantic.tangentSpaceNormal } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.tangentSpaceNormal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.userDefined()", { MDLMaterialSemantic.userDefined } as @Sendable () -> MDLMaterialSemantic)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.userDefined()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)", { $0.rawValue } as @Sendable (MDLMaterialSemantic) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.rawValue(MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.init(rawValue:UInt)", { MDLMaterialSemantic(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialSemantic?)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)", { $0 != $1 } as @Sendable (MDLMaterialSemantic, MDLMaterialSemantic) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialSemantic.!=(MDLMaterialSemantic,MDLMaterialSemantic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureFilterMode.linear()", { MDLMaterialTextureFilterMode.linear } as @Sendable () -> MDLMaterialTextureFilterMode)
    } else {
        try обработать("ModelIO.MDLMaterialTextureFilterMode.linear()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureFilterMode.rawValue(MDLMaterialTextureFilterMode)", { $0.rawValue } as @Sendable (MDLMaterialTextureFilterMode) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialTextureFilterMode.rawValue(MDLMaterialTextureFilterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureFilterMode.init(rawValue:UInt)", { MDLMaterialTextureFilterMode(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialTextureFilterMode?)
    } else {
        try обработать("ModelIO.MDLMaterialTextureFilterMode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureFilterMode.!=(MDLMaterialTextureFilterMode,MDLMaterialTextureFilterMode)", { $0 != $1 } as @Sendable (MDLMaterialTextureFilterMode, MDLMaterialTextureFilterMode) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialTextureFilterMode.!=(MDLMaterialTextureFilterMode,MDLMaterialTextureFilterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureFilterMode.nearest()", { MDLMaterialTextureFilterMode.nearest } as @Sendable () -> MDLMaterialTextureFilterMode)
    } else {
        try обработать("ModelIO.MDLMaterialTextureFilterMode.nearest()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureFilterMode.rawValue(MDLMaterialTextureFilterMode)", { $0.rawValue } as @Sendable (MDLMaterialTextureFilterMode) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialTextureFilterMode.rawValue(MDLMaterialTextureFilterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureFilterMode.init(rawValue:UInt)", { MDLMaterialTextureFilterMode(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialTextureFilterMode?)
    } else {
        try обработать("ModelIO.MDLMaterialTextureFilterMode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureFilterMode.!=(MDLMaterialTextureFilterMode,MDLMaterialTextureFilterMode)", { $0 != $1 } as @Sendable (MDLMaterialTextureFilterMode, MDLMaterialTextureFilterMode) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialTextureFilterMode.!=(MDLMaterialTextureFilterMode,MDLMaterialTextureFilterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureWrapMode.clamp()", { MDLMaterialTextureWrapMode.clamp } as @Sendable () -> MDLMaterialTextureWrapMode)
    } else {
        try обработать("ModelIO.MDLMaterialTextureWrapMode.clamp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureWrapMode.rawValue(MDLMaterialTextureWrapMode)", { $0.rawValue } as @Sendable (MDLMaterialTextureWrapMode) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialTextureWrapMode.rawValue(MDLMaterialTextureWrapMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureWrapMode.init(rawValue:UInt)", { MDLMaterialTextureWrapMode(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialTextureWrapMode?)
    } else {
        try обработать("ModelIO.MDLMaterialTextureWrapMode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureWrapMode.!=(MDLMaterialTextureWrapMode,MDLMaterialTextureWrapMode)", { $0 != $1 } as @Sendable (MDLMaterialTextureWrapMode, MDLMaterialTextureWrapMode) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialTextureWrapMode.!=(MDLMaterialTextureWrapMode,MDLMaterialTextureWrapMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureWrapMode.mirror()", { MDLMaterialTextureWrapMode.mirror } as @Sendable () -> MDLMaterialTextureWrapMode)
    } else {
        try обработать("ModelIO.MDLMaterialTextureWrapMode.mirror()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureWrapMode.rawValue(MDLMaterialTextureWrapMode)", { $0.rawValue } as @Sendable (MDLMaterialTextureWrapMode) -> UInt)
    } else {
        try обработать("ModelIO.MDLMaterialTextureWrapMode.rawValue(MDLMaterialTextureWrapMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureWrapMode.init(rawValue:UInt)", { MDLMaterialTextureWrapMode(rawValue: $0) } as @Sendable (UInt) -> MDLMaterialTextureWrapMode?)
    } else {
        try обработать("ModelIO.MDLMaterialTextureWrapMode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMaterialTextureWrapMode.!=(MDLMaterialTextureWrapMode,MDLMaterialTextureWrapMode)", { $0 != $1 } as @Sendable (MDLMaterialTextureWrapMode, MDLMaterialTextureWrapMode) -> Bool)
    } else {
        try обработать("ModelIO.MDLMaterialTextureWrapMode.!=(MDLMaterialTextureWrapMode,MDLMaterialTextureWrapMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.custom()", { MDLMeshBufferType.custom } as @Sendable () -> MDLMeshBufferType)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.custom()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.rawValue(MDLMeshBufferType)", { $0.rawValue } as @Sendable (MDLMeshBufferType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.rawValue(MDLMeshBufferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.init(rawValue:UInt)", { MDLMeshBufferType(rawValue: $0) } as @Sendable (UInt) -> MDLMeshBufferType?)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.!=(MDLMeshBufferType,MDLMeshBufferType)", { $0 != $1 } as @Sendable (MDLMeshBufferType, MDLMeshBufferType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.!=(MDLMeshBufferType,MDLMeshBufferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.index()", { MDLMeshBufferType.index } as @Sendable () -> MDLMeshBufferType)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.index()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.rawValue(MDLMeshBufferType)", { $0.rawValue } as @Sendable (MDLMeshBufferType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.rawValue(MDLMeshBufferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.init(rawValue:UInt)", { MDLMeshBufferType(rawValue: $0) } as @Sendable (UInt) -> MDLMeshBufferType?)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.!=(MDLMeshBufferType,MDLMeshBufferType)", { $0 != $1 } as @Sendable (MDLMeshBufferType, MDLMeshBufferType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.!=(MDLMeshBufferType,MDLMeshBufferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.vertex()", { MDLMeshBufferType.vertex } as @Sendable () -> MDLMeshBufferType)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.vertex()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.rawValue(MDLMeshBufferType)", { $0.rawValue } as @Sendable (MDLMeshBufferType) -> UInt)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.rawValue(MDLMeshBufferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.init(rawValue:UInt)", { MDLMeshBufferType(rawValue: $0) } as @Sendable (UInt) -> MDLMeshBufferType?)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLMeshBufferType.!=(MDLMeshBufferType,MDLMeshBufferType)", { $0 != $1 } as @Sendable (MDLMeshBufferType, MDLMeshBufferType) -> Bool)
    } else {
        try обработать("ModelIO.MDLMeshBufferType.!=(MDLMeshBufferType,MDLMeshBufferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLProbePlacement.irradianceDistribution()", { MDLProbePlacement.irradianceDistribution } as @Sendable () -> MDLProbePlacement)
    } else {
        try обработать("ModelIO.MDLProbePlacement.irradianceDistribution()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLProbePlacement.rawValue(MDLProbePlacement)", { $0.rawValue } as @Sendable (MDLProbePlacement) -> Int)
    } else {
        try обработать("ModelIO.MDLProbePlacement.rawValue(MDLProbePlacement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLProbePlacement.init(rawValue:Int)", { MDLProbePlacement(rawValue: $0) } as @Sendable (Int) -> MDLProbePlacement?)
    } else {
        try обработать("ModelIO.MDLProbePlacement.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLProbePlacement.!=(MDLProbePlacement,MDLProbePlacement)", { $0 != $1 } as @Sendable (MDLProbePlacement, MDLProbePlacement) -> Bool)
    } else {
        try обработать("ModelIO.MDLProbePlacement.!=(MDLProbePlacement,MDLProbePlacement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLProbePlacement.uniformGrid()", { MDLProbePlacement.uniformGrid } as @Sendable () -> MDLProbePlacement)
    } else {
        try обработать("ModelIO.MDLProbePlacement.uniformGrid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLProbePlacement.rawValue(MDLProbePlacement)", { $0.rawValue } as @Sendable (MDLProbePlacement) -> Int)
    } else {
        try обработать("ModelIO.MDLProbePlacement.rawValue(MDLProbePlacement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLProbePlacement.init(rawValue:Int)", { MDLProbePlacement(rawValue: $0) } as @Sendable (Int) -> MDLProbePlacement?)
    } else {
        try обработать("ModelIO.MDLProbePlacement.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLProbePlacement.!=(MDLProbePlacement,MDLProbePlacement)", { $0 != $1 } as @Sendable (MDLProbePlacement, MDLProbePlacement) -> Bool)
    } else {
        try обработать("ModelIO.MDLProbePlacement.!=(MDLProbePlacement,MDLProbePlacement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.float16()", { MDLTextureChannelEncoding.float16 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.float16()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.float16SR()", { MDLTextureChannelEncoding.float16SR } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.float16SR()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.float32()", { MDLTextureChannelEncoding.float32 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.float32()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.uInt16()", { MDLTextureChannelEncoding.uInt16 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.uInt16()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.uInt24()", { MDLTextureChannelEncoding.uInt24 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.uInt24()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.uInt32()", { MDLTextureChannelEncoding.uInt32 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.uInt32()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.uInt8()", { MDLTextureChannelEncoding.uInt8 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.uInt8()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.uint16()", { MDLTextureChannelEncoding.uint16 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.uint16()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.uint24()", { MDLTextureChannelEncoding.uint24 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.uint24()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.uint32()", { MDLTextureChannelEncoding.uint32 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.uint32()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.uint8()", { MDLTextureChannelEncoding.uint8 } as @Sendable () -> MDLTextureChannelEncoding)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.uint8()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)", { $0.rawValue } as @Sendable (MDLTextureChannelEncoding) -> Int)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.rawValue(MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)", { MDLTextureChannelEncoding(rawValue: $0) } as @Sendable (Int) -> MDLTextureChannelEncoding?)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)", { $0 != $1 } as @Sendable (MDLTextureChannelEncoding, MDLTextureChannelEncoding) -> Bool)
    } else {
        try обработать("ModelIO.MDLTextureChannelEncoding.!=(MDLTextureChannelEncoding,MDLTextureChannelEncoding)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.XYZ()", { MDLTransformOpRotationOrder.XYZ } as @Sendable () -> MDLTransformOpRotationOrder)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.XYZ()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)", { $0.rawValue } as @Sendable (MDLTransformOpRotationOrder) -> UInt)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)", { MDLTransformOpRotationOrder(rawValue: $0) } as @Sendable (UInt) -> MDLTransformOpRotationOrder?)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)", { $0 != $1 } as @Sendable (MDLTransformOpRotationOrder, MDLTransformOpRotationOrder) -> Bool)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.XZY()", { MDLTransformOpRotationOrder.XZY } as @Sendable () -> MDLTransformOpRotationOrder)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.XZY()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)", { $0.rawValue } as @Sendable (MDLTransformOpRotationOrder) -> UInt)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)", { MDLTransformOpRotationOrder(rawValue: $0) } as @Sendable (UInt) -> MDLTransformOpRotationOrder?)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)", { $0 != $1 } as @Sendable (MDLTransformOpRotationOrder, MDLTransformOpRotationOrder) -> Bool)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.YXZ()", { MDLTransformOpRotationOrder.YXZ } as @Sendable () -> MDLTransformOpRotationOrder)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.YXZ()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)", { $0.rawValue } as @Sendable (MDLTransformOpRotationOrder) -> UInt)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)", { MDLTransformOpRotationOrder(rawValue: $0) } as @Sendable (UInt) -> MDLTransformOpRotationOrder?)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)", { $0 != $1 } as @Sendable (MDLTransformOpRotationOrder, MDLTransformOpRotationOrder) -> Bool)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.YZX()", { MDLTransformOpRotationOrder.YZX } as @Sendable () -> MDLTransformOpRotationOrder)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.YZX()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)", { $0.rawValue } as @Sendable (MDLTransformOpRotationOrder) -> UInt)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)", { MDLTransformOpRotationOrder(rawValue: $0) } as @Sendable (UInt) -> MDLTransformOpRotationOrder?)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)", { $0 != $1 } as @Sendable (MDLTransformOpRotationOrder, MDLTransformOpRotationOrder) -> Bool)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.ZXY()", { MDLTransformOpRotationOrder.ZXY } as @Sendable () -> MDLTransformOpRotationOrder)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.ZXY()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)", { $0.rawValue } as @Sendable (MDLTransformOpRotationOrder) -> UInt)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)", { MDLTransformOpRotationOrder(rawValue: $0) } as @Sendable (UInt) -> MDLTransformOpRotationOrder?)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)", { $0 != $1 } as @Sendable (MDLTransformOpRotationOrder, MDLTransformOpRotationOrder) -> Bool)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.ZYX()", { MDLTransformOpRotationOrder.ZYX } as @Sendable () -> MDLTransformOpRotationOrder)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.ZYX()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)", { $0.rawValue } as @Sendable (MDLTransformOpRotationOrder) -> UInt)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.rawValue(MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)", { MDLTransformOpRotationOrder(rawValue: $0) } as @Sendable (UInt) -> MDLTransformOpRotationOrder?)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)", { $0 != $1 } as @Sendable (MDLTransformOpRotationOrder, MDLTransformOpRotationOrder) -> Bool)
    } else {
        try обработать("ModelIO.MDLTransformOpRotationOrder.!=(MDLTransformOpRotationOrder,MDLTransformOpRotationOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.char()", { MDLVertexFormat.char } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.char()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.char2()", { MDLVertexFormat.char2 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.char2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.char2Normalized()", { MDLVertexFormat.char2Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.char2Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть720(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.char3()", { MDLVertexFormat.char3 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.char3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.char3Normalized()", { MDLVertexFormat.char3Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.char3Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.char4()", { MDLVertexFormat.char4 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.char4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.char4Normalized()", { MDLVertexFormat.char4Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.char4Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.charBits()", { MDLVertexFormat.charBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.charBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.charNormalized()", { MDLVertexFormat.charNormalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.charNormalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.charNormalizedBits()", { MDLVertexFormat.charNormalizedBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.charNormalizedBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть768(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.float()", { MDLVertexFormat.float } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.float()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.float2()", { MDLVertexFormat.float2 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.float2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.float3()", { MDLVertexFormat.float3 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.float3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.float4()", { MDLVertexFormat.float4 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.float4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.floatBits()", { MDLVertexFormat.floatBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.floatBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.half()", { MDLVertexFormat.half } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.half()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.half2()", { MDLVertexFormat.half2 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.half2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть816(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.half3()", { MDLVertexFormat.half3 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.half3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.half4()", { MDLVertexFormat.half4 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.half4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.halfBits()", { MDLVertexFormat.halfBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.halfBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.int()", { MDLVertexFormat.int } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.int()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.int1010102Normalized()", { MDLVertexFormat.int1010102Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.int1010102Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.int2()", { MDLVertexFormat.int2 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.int2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.int3()", { MDLVertexFormat.int3 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.int3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть864(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.int4()", { MDLVertexFormat.int4 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.int4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.intBits()", { MDLVertexFormat.intBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.intBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.invalid()", { MDLVertexFormat.invalid } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.invalid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.packedBit()", { MDLVertexFormat.packedBit } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.packedBit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.short()", { MDLVertexFormat.short } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.short()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.short2()", { MDLVertexFormat.short2 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.short2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть912(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.short2Normalized()", { MDLVertexFormat.short2Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.short2Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.short3()", { MDLVertexFormat.short3 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.short3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.short3Normalized()", { MDLVertexFormat.short3Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.short3Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.short4()", { MDLVertexFormat.short4 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.short4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.short4Normalized()", { MDLVertexFormat.short4Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.short4Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.shortBits()", { MDLVertexFormat.shortBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.shortBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.shortNormalized()", { MDLVertexFormat.shortNormalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.shortNormalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть960(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.shortNormalizedBits()", { MDLVertexFormat.shortNormalizedBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.shortNormalizedBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uChar()", { MDLVertexFormat.uChar } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uChar()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uChar2()", { MDLVertexFormat.uChar2 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uChar2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uChar2Normalized()", { MDLVertexFormat.uChar2Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uChar2Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uChar3()", { MDLVertexFormat.uChar3 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uChar3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uChar3Normalized()", { MDLVertexFormat.uChar3Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uChar3Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uChar4()", { MDLVertexFormat.uChar4 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uChar4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть1008(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uChar4Normalized()", { MDLVertexFormat.uChar4Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uChar4Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uCharBits()", { MDLVertexFormat.uCharBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uCharBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uCharNormalized()", { MDLVertexFormat.uCharNormalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uCharNormalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uCharNormalizedBits()", { MDLVertexFormat.uCharNormalizedBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uCharNormalizedBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uInt()", { MDLVertexFormat.uInt } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uInt()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uInt1010102Normalized()", { MDLVertexFormat.uInt1010102Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uInt1010102Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uInt2()", { MDLVertexFormat.uInt2 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uInt2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1056(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uInt3()", { MDLVertexFormat.uInt3 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uInt3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uInt4()", { MDLVertexFormat.uInt4 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uInt4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uIntBits()", { MDLVertexFormat.uIntBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uIntBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShort()", { MDLVertexFormat.uShort } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShort()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShort2()", { MDLVertexFormat.uShort2 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShort2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShort2Normalized()", { MDLVertexFormat.uShort2Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShort2Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShort3()", { MDLVertexFormat.uShort3 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShort3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1104(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShort3Normalized()", { MDLVertexFormat.uShort3Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShort3Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShort4()", { MDLVertexFormat.uShort4 } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShort4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShort4Normalized()", { MDLVertexFormat.uShort4Normalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShort4Normalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShortBits()", { MDLVertexFormat.uShortBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShortBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShortNormalized()", { MDLVertexFormat.uShortNormalized } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShortNormalized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.uShortNormalizedBits()", { MDLVertexFormat.uShortNormalizedBits } as @Sendable () -> MDLVertexFormat)
    } else {
        try обработать("ModelIO.MDLVertexFormat.uShortNormalizedBits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)", { $0.rawValue } as @Sendable (MDLVertexFormat) -> UInt)
    } else {
        try обработать("ModelIO.MDLVertexFormat.rawValue(MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.init(rawValue:UInt)", { MDLVertexFormat(rawValue: $0) } as @Sendable (UInt) -> MDLVertexFormat?)
    } else {
        try обработать("ModelIO.MDLVertexFormat.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)", { $0 != $1 } as @Sendable (MDLVertexFormat, MDLVertexFormat) -> Bool)
    } else {
        try обработать("ModelIO.MDLVertexFormat.!=(MDLVertexFormat,MDLVertexFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
