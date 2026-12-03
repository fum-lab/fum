// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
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
    try выполнить(&память, "Foundation.Date.init(timeIntervalSinceReferenceDate:TimeInterval)", { Date(timeIntervalSinceReferenceDate: $0) } as @Sendable (TimeInterval) -> Date)
    try выполнить(&память, "Foundation.Date.init(timeIntervalSince1970:TimeInterval)", { Date(timeIntervalSince1970: $0) } as @Sendable (TimeInterval) -> Date)
    try выполнить(&память, "Foundation.Date.timeIntervalBetween1970AndReferenceDate()", { Date.timeIntervalBetween1970AndReferenceDate } as @Sendable () -> Double)
    try выполнить(&память, "Foundation.Date.timeIntervalSince1970(Date)", { $0.timeIntervalSince1970 } as @Sendable (Date) -> TimeInterval)
    try выполнить(&память, "Foundation.Date.timeIntervalSinceReferenceDate(Date)", { $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval)
    try выполнить(&память, "Foundation.Date.init(timeInterval:TimeInterval,since:Date)", { Date(timeInterval: $0, since: $1) } as @Sendable (TimeInterval, Date) -> Date)
    try выполнить(&память, "Foundation.Date.timeIntervalSince(Date,Date)", { $0.timeIntervalSince($1) } as @Sendable (Date, Date) -> TimeInterval)
    try выполнить(&память, "Foundation.Date.distance(Date,Date)", { $0.distance(to: $1) } as @Sendable (Date, Date) -> TimeInterval)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.!=(Date,Date)", { $0 != $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.!=(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.<(Date,Date)", { $0 < $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.<(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.<=(Date,Date)", { $0 <= $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.<=(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.==(Date,Date)", { $0 == $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.==(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.>(Date,Date)", { $0 > $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.>(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.>=(Date,Date)", { $0 >= $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.>=(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.+(Date,TimeInterval)", { $0 + $1 } as @Sendable (Date, TimeInterval) -> Date)
    } else {
        try обработать("Foundation.Date.+(Date,TimeInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.-(Date,TimeInterval)", { $0 - $1 } as @Sendable (Date, TimeInterval) -> Date)
    } else {
        try обработать("Foundation.Date.-(Date,TimeInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.Date.advanced(Date,TimeInterval)", { $0.advanced(by: $1) } as @Sendable (Date, TimeInterval) -> Date)
    try выполнить(&память, "Foundation.Date.addingTimeInterval(Date,TimeInterval)", { $0.addingTimeInterval($1) } as @Sendable (Date, TimeInterval) -> Date)
    try выполнить(&память, "Foundation.Date.init(timeIntervalSinceReferenceDate:TimeInterval)", { Date(timeIntervalSinceReferenceDate: $0) } as @Sendable (TimeInterval) -> Date)
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.+=(Date,TimeInterval) mutating", { $0 += $1 } as @Sendable (inout Date, TimeInterval) -> Void)
    } else {
        try обработать("Foundation.Date.+=(Date,TimeInterval) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.Date.timeIntervalSinceReferenceDate(Date)", { $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval)
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.-=(Date,TimeInterval) mutating", { $0 -= $1 } as @Sendable (inout Date, TimeInterval) -> Void)
    } else {
        try обработать("Foundation.Date.-=(Date,TimeInterval) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.Date.timeIntervalSinceReferenceDate(Date)", { $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval)
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.addTimeInterval(Date,TimeInterval) mutating", { $0.addTimeInterval($1) } as @Sendable (inout Date, TimeInterval) -> Void)
    } else {
        try обработать("Foundation.Date.addTimeInterval(Date,TimeInterval) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.Date.timeIntervalSinceReferenceDate(Date)", { $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval)
    try выполнить(&память, "Foundation.Date.distantPast()", { Date.distantPast } as @Sendable () -> Date)
    try выполнить(&память, "Foundation.Date.distantFuture()", { Date.distantFuture } as @Sendable () -> Date)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.<(Date,Date)", { $0 < $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.<(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.>(Date,Date)", { $0 > $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.>(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.init()", { Date() } as @Sendable () -> Date)
    } else {
        try обработать("Foundation.Date.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.init(timeIntervalSinceNow:TimeInterval)", { Date(timeIntervalSinceNow: $0) } as @Sendable (TimeInterval) -> Date)
    } else {
        try обработать("Foundation.Date.init(timeIntervalSinceNow:TimeInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.timeIntervalSinceNow(Date)", { $0.timeIntervalSinceNow } as @Sendable (Date) -> TimeInterval)
    } else {
        try обработать("Foundation.Date.timeIntervalSinceNow(Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.timeIntervalSinceReferenceDate()", { Date.timeIntervalSinceReferenceDate } as @Sendable () -> TimeInterval)
    } else {
        try обработать("Foundation.Date.timeIntervalSinceReferenceDate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.==(Date,Date)", { $0 == $1 } as @Sendable (Date, Date) -> Bool)
    } else {
        try обработать("Foundation.Date.==(Date,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.Date.compare(Date,Date)", { $0.compare($1) } as @Sendable (Date, Date) -> ComparisonResult)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.hashValue(Date)", { $0.hashValue } as @Sendable (Date) -> Int)
    } else {
        try обработать("Foundation.Date.hashValue(Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.debugDescription(Date)", { $0.debugDescription } as @Sendable (Date) -> String)
    } else {
        try обработать("Foundation.Date.debugDescription(Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.description(Date)", { $0.description } as @Sendable (Date) -> String)
    } else {
        try обработать("Foundation.Date.description(Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.description(Date,Locale?)", { $0.description(with: $1) } as @Sendable (Date, Locale?) -> String)
    } else {
        try обработать("Foundation.Date.description(Date,Locale?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.formatted(Date)", { $0.formatted() } as @Sendable (Date) -> String)
    } else {
        try обработать("Foundation.Date.formatted(Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.init()", { DateInterval() } as @Sendable () -> DateInterval)
    } else {
        try обработать("Foundation.DateInterval.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.init(start:Date,end:Date)", { DateInterval(start: $0, end: $1) } as @Sendable (Date, Date) -> DateInterval)
    } else {
        try обработать("Foundation.DateInterval.init(start:Date,end:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.init(start:Date,duration:TimeInterval)", { DateInterval(start: $0, duration: $1) } as @Sendable (Date, TimeInterval) -> DateInterval)
    } else {
        try обработать("Foundation.DateInterval.init(start:Date,duration:TimeInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.!=(DateInterval,DateInterval)", { $0 != $1 } as @Sendable (DateInterval, DateInterval) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.!=(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.<(DateInterval,DateInterval)", { $0 < $1 } as @Sendable (DateInterval, DateInterval) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.<(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.<=(DateInterval,DateInterval)", { $0 <= $1 } as @Sendable (DateInterval, DateInterval) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.<=(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.==(DateInterval,DateInterval)", { $0 == $1 } as @Sendable (DateInterval, DateInterval) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.==(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.>(DateInterval,DateInterval)", { $0 > $1 } as @Sendable (DateInterval, DateInterval) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.>(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.>=(DateInterval,DateInterval)", { $0 >= $1 } as @Sendable (DateInterval, DateInterval) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.>=(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.compare(DateInterval,DateInterval)", { $0.compare($1) } as @Sendable (DateInterval, DateInterval) -> ComparisonResult)
    } else {
        try обработать("Foundation.DateInterval.compare(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.debugDescription(DateInterval)", { $0.debugDescription } as @Sendable (DateInterval) -> String)
    } else {
        try обработать("Foundation.DateInterval.debugDescription(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.description(DateInterval)", { $0.description } as @Sendable (DateInterval) -> String)
    } else {
        try обработать("Foundation.DateInterval.description(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.hashValue(DateInterval)", { $0.hashValue } as @Sendable (DateInterval) -> Int)
    } else {
        try обработать("Foundation.DateInterval.hashValue(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.start(DateInterval)", { $0.start } as @Sendable (DateInterval) -> Date)
    } else {
        try обработать("Foundation.DateInterval.start(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.end(DateInterval)", { $0.end } as @Sendable (DateInterval) -> Date)
    } else {
        try обработать("Foundation.DateInterval.end(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.duration(DateInterval)", { $0.duration } as @Sendable (DateInterval) -> TimeInterval)
    } else {
        try обработать("Foundation.DateInterval.duration(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.contains(DateInterval,Date)", { $0.contains($1) } as @Sendable (DateInterval, Date) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.contains(DateInterval,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.contains(DateInterval,Date)", { $0.contains($1) } as @Sendable (DateInterval, Date) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.contains(DateInterval,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.intersects(DateInterval,DateInterval)", { $0.intersects($1) } as @Sendable (DateInterval, DateInterval) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.intersects(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.intersection(DateInterval,DateInterval)", { $0.intersection(with: $1) } as @Sendable (DateInterval, DateInterval) -> DateInterval?)
    } else {
        try обработать("Foundation.DateInterval.intersection(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.duration(DateInterval)", { $0.duration } as @Sendable (DateInterval) -> TimeInterval)
    } else {
        try обработать("Foundation.DateInterval.duration(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.start(DateInterval)", { $0.start } as @Sendable (DateInterval) -> Date)
    } else {
        try обработать("Foundation.DateInterval.start(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.DateInterval.end(DateInterval,Date) set", { $0.end = $1 } as @Sendable (inout DateInterval, Date) -> Void)
    } else {
        try обработать("Foundation.DateInterval.end(DateInterval,Date) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.intersection(DateInterval,DateInterval)", { $0.intersection(with: $1) } as @Sendable (DateInterval, DateInterval) -> DateInterval?)
    } else {
        try обработать("Foundation.DateInterval.intersection(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.duration(DateInterval)", { $0.duration } as @Sendable (DateInterval) -> TimeInterval)
    } else {
        try обработать("Foundation.DateInterval.duration(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.DateInterval.duration(DateInterval,TimeInterval) set", { $0.duration = $1 } as @Sendable (inout DateInterval, TimeInterval) -> Void)
    } else {
        try обработать("Foundation.DateInterval.duration(DateInterval,TimeInterval) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.end(DateInterval)", { $0.end } as @Sendable (DateInterval) -> Date)
    } else {
        try обработать("Foundation.DateInterval.end(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.intersects(DateInterval,DateInterval)", { $0.intersects($1) } as @Sendable (DateInterval, DateInterval) -> Bool)
    } else {
        try обработать("Foundation.DateInterval.intersects(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.intersection(DateInterval,DateInterval)", { $0.intersection(with: $1) } as @Sendable (DateInterval, DateInterval) -> DateInterval?)
    } else {
        try обработать("Foundation.DateInterval.intersection(DateInterval,DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.start(DateInterval)", { $0.start } as @Sendable (DateInterval) -> Date)
    } else {
        try обработать("Foundation.DateInterval.start(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.start(DateInterval)", { $0.start } as @Sendable (DateInterval) -> Date)
    } else {
        try обработать("Foundation.DateInterval.start(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.start(DateInterval)", { $0.start } as @Sendable (DateInterval) -> Date)
    } else {
        try обработать("Foundation.DateInterval.start(DateInterval)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.DateStyle.numeric()", { Date.FormatStyle.DateStyle.numeric } as @Sendable () -> Date.FormatStyle.DateStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.DateStyle.numeric()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.DateStyle.abbreviated()", { Date.FormatStyle.DateStyle.abbreviated } as @Sendable () -> Date.FormatStyle.DateStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.DateStyle.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.DateStyle.complete()", { Date.FormatStyle.DateStyle.complete } as @Sendable () -> Date.FormatStyle.DateStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.DateStyle.complete()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.DateStyle.long()", { Date.FormatStyle.DateStyle.long } as @Sendable () -> Date.FormatStyle.DateStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.DateStyle.long()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.DateStyle.omitted()", { Date.FormatStyle.DateStyle.omitted } as @Sendable () -> Date.FormatStyle.DateStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.DateStyle.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.DateStyle.==(Date.FormatStyle.DateStyle,Date.FormatStyle.DateStyle)", { $0 == $1 } as @Sendable (Date.FormatStyle.DateStyle, Date.FormatStyle.DateStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.DateStyle.==(Date.FormatStyle.DateStyle,Date.FormatStyle.DateStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.DateStyle.!=(Date.FormatStyle.DateStyle,Date.FormatStyle.DateStyle)", { $0 != $1 } as @Sendable (Date.FormatStyle.DateStyle, Date.FormatStyle.DateStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.DateStyle.!=(Date.FormatStyle.DateStyle,Date.FormatStyle.DateStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.DateStyle.hashValue(Date.FormatStyle.DateStyle)", { $0.hashValue } as @Sendable (Date.FormatStyle.DateStyle) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.DateStyle.hashValue(Date.FormatStyle.DateStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.TimeStyle.standard()", { Date.FormatStyle.TimeStyle.standard } as @Sendable () -> Date.FormatStyle.TimeStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.TimeStyle.standard()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.TimeStyle.shortened()", { Date.FormatStyle.TimeStyle.shortened } as @Sendable () -> Date.FormatStyle.TimeStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.TimeStyle.shortened()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.TimeStyle.complete()", { Date.FormatStyle.TimeStyle.complete } as @Sendable () -> Date.FormatStyle.TimeStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.TimeStyle.complete()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.TimeStyle.omitted()", { Date.FormatStyle.TimeStyle.omitted } as @Sendable () -> Date.FormatStyle.TimeStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.TimeStyle.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.TimeStyle.==(Date.FormatStyle.TimeStyle,Date.FormatStyle.TimeStyle)", { $0 == $1 } as @Sendable (Date.FormatStyle.TimeStyle, Date.FormatStyle.TimeStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.TimeStyle.==(Date.FormatStyle.TimeStyle,Date.FormatStyle.TimeStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.TimeStyle.!=(Date.FormatStyle.TimeStyle,Date.FormatStyle.TimeStyle)", { $0 != $1 } as @Sendable (Date.FormatStyle.TimeStyle, Date.FormatStyle.TimeStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.TimeStyle.!=(Date.FormatStyle.TimeStyle,Date.FormatStyle.TimeStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.TimeStyle.hashValue(Date.FormatStyle.TimeStyle)", { $0.hashValue } as @Sendable (Date.FormatStyle.TimeStyle) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.TimeStyle.hashValue(Date.FormatStyle.TimeStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.formatted(Date,Date.FormatStyle.DateStyle,Date.FormatStyle.TimeStyle)", { $0.formatted(date: $1, time: $2) } as @Sendable (Date, Date.FormatStyle.DateStyle, Date.FormatStyle.TimeStyle) -> String)
    } else {
        try обработать("Foundation.Date.formatted(Date,Date.FormatStyle.DateStyle,Date.FormatStyle.TimeStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.iso8601()", { Date.ISO8601FormatStyle.iso8601 } as @Sendable () -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.iso8601()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.==(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)", { $0 == $1 } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.==(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.hashValue(Date.ISO8601FormatStyle)", { $0.hashValue } as @Sendable (Date.ISO8601FormatStyle) -> Int)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.hashValue(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.includingFractionalSeconds(Date.ISO8601FormatStyle)", { $0.includingFractionalSeconds } as @Sendable (Date.ISO8601FormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.includingFractionalSeconds(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateSeparator.dash()", { Date.ISO8601FormatStyle.DateSeparator.dash } as @Sendable () -> Date.ISO8601FormatStyle.DateSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateSeparator.dash()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateSeparator.omitted()", { Date.ISO8601FormatStyle.DateSeparator.omitted } as @Sendable () -> Date.ISO8601FormatStyle.DateSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateSeparator.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateSeparator.!=(Date.ISO8601FormatStyle.DateSeparator,Date.ISO8601FormatStyle.DateSeparator)", { $0 != $1 } as @Sendable (Date.ISO8601FormatStyle.DateSeparator, Date.ISO8601FormatStyle.DateSeparator) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateSeparator.!=(Date.ISO8601FormatStyle.DateSeparator,Date.ISO8601FormatStyle.DateSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateSeparator.hashValue(Date.ISO8601FormatStyle.DateSeparator)", { $0.hashValue } as @Sendable (Date.ISO8601FormatStyle.DateSeparator) -> Int)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateSeparator.hashValue(Date.ISO8601FormatStyle.DateSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateSeparator.rawValue(Date.ISO8601FormatStyle.DateSeparator)", { $0.rawValue } as @Sendable (Date.ISO8601FormatStyle.DateSeparator) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateSeparator.rawValue(Date.ISO8601FormatStyle.DateSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateSeparator.init(rawValue:String)", { Date.ISO8601FormatStyle.DateSeparator(rawValue: $0) } as @Sendable (String) -> Date.ISO8601FormatStyle.DateSeparator?)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateSeparator.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateSeparator.rawValue(Date.ISO8601FormatStyle.DateSeparator)", { $0.rawValue } as @Sendable (Date.ISO8601FormatStyle.DateSeparator) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateSeparator.rawValue(Date.ISO8601FormatStyle.DateSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.dateSeparator(Date.ISO8601FormatStyle)", { $0.dateSeparator } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle.DateSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.dateSeparator(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.dateSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.DateSeparator)", { $0.dateSeparator($1) } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.DateSeparator) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.dateSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.DateSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.!=(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)", { $0 != $1 } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.!=(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.standard()", { Date.ISO8601FormatStyle.DateTimeSeparator.standard } as @Sendable () -> Date.ISO8601FormatStyle.DateTimeSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.standard()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.space()", { Date.ISO8601FormatStyle.DateTimeSeparator.space } as @Sendable () -> Date.ISO8601FormatStyle.DateTimeSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.space()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.!=(Date.ISO8601FormatStyle.DateTimeSeparator,Date.ISO8601FormatStyle.DateTimeSeparator)", { $0 != $1 } as @Sendable (Date.ISO8601FormatStyle.DateTimeSeparator, Date.ISO8601FormatStyle.DateTimeSeparator) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.!=(Date.ISO8601FormatStyle.DateTimeSeparator,Date.ISO8601FormatStyle.DateTimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.hashValue(Date.ISO8601FormatStyle.DateTimeSeparator)", { $0.hashValue } as @Sendable (Date.ISO8601FormatStyle.DateTimeSeparator) -> Int)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.hashValue(Date.ISO8601FormatStyle.DateTimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.rawValue(Date.ISO8601FormatStyle.DateTimeSeparator)", { $0.rawValue } as @Sendable (Date.ISO8601FormatStyle.DateTimeSeparator) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.rawValue(Date.ISO8601FormatStyle.DateTimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.init(rawValue:String)", { Date.ISO8601FormatStyle.DateTimeSeparator(rawValue: $0) } as @Sendable (String) -> Date.ISO8601FormatStyle.DateTimeSeparator?)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.rawValue(Date.ISO8601FormatStyle.DateTimeSeparator)", { $0.rawValue } as @Sendable (Date.ISO8601FormatStyle.DateTimeSeparator) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.DateTimeSeparator.rawValue(Date.ISO8601FormatStyle.DateTimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.dateTimeSeparator(Date.ISO8601FormatStyle)", { $0.dateTimeSeparator } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle.DateTimeSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.dateTimeSeparator(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.dateTimeSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.DateTimeSeparator)", { $0.dateTimeSeparator($1) } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.DateTimeSeparator) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.dateTimeSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.DateTimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.!=(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)", { $0 != $1 } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.!=(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeSeparator.colon()", { Date.ISO8601FormatStyle.TimeSeparator.colon } as @Sendable () -> Date.ISO8601FormatStyle.TimeSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeSeparator.colon()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeSeparator.omitted()", { Date.ISO8601FormatStyle.TimeSeparator.omitted } as @Sendable () -> Date.ISO8601FormatStyle.TimeSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeSeparator.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeSeparator.!=(Date.ISO8601FormatStyle.TimeSeparator,Date.ISO8601FormatStyle.TimeSeparator)", { $0 != $1 } as @Sendable (Date.ISO8601FormatStyle.TimeSeparator, Date.ISO8601FormatStyle.TimeSeparator) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeSeparator.!=(Date.ISO8601FormatStyle.TimeSeparator,Date.ISO8601FormatStyle.TimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeSeparator.hashValue(Date.ISO8601FormatStyle.TimeSeparator)", { $0.hashValue } as @Sendable (Date.ISO8601FormatStyle.TimeSeparator) -> Int)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeSeparator.hashValue(Date.ISO8601FormatStyle.TimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeSeparator.rawValue(Date.ISO8601FormatStyle.TimeSeparator)", { $0.rawValue } as @Sendable (Date.ISO8601FormatStyle.TimeSeparator) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeSeparator.rawValue(Date.ISO8601FormatStyle.TimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeSeparator.init(rawValue:String)", { Date.ISO8601FormatStyle.TimeSeparator(rawValue: $0) } as @Sendable (String) -> Date.ISO8601FormatStyle.TimeSeparator?)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeSeparator.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeSeparator.rawValue(Date.ISO8601FormatStyle.TimeSeparator)", { $0.rawValue } as @Sendable (Date.ISO8601FormatStyle.TimeSeparator) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeSeparator.rawValue(Date.ISO8601FormatStyle.TimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.timeSeparator(Date.ISO8601FormatStyle)", { $0.timeSeparator } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle.TimeSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.timeSeparator(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.timeSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.TimeSeparator)", { $0.timeSeparator($1) } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.TimeSeparator) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.timeSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.TimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.!=(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)", { $0 != $1 } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.!=(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.colon()", { Date.ISO8601FormatStyle.TimeZoneSeparator.colon } as @Sendable () -> Date.ISO8601FormatStyle.TimeZoneSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.colon()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.omitted()", { Date.ISO8601FormatStyle.TimeZoneSeparator.omitted } as @Sendable () -> Date.ISO8601FormatStyle.TimeZoneSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.!=(Date.ISO8601FormatStyle.TimeZoneSeparator,Date.ISO8601FormatStyle.TimeZoneSeparator)", { $0 != $1 } as @Sendable (Date.ISO8601FormatStyle.TimeZoneSeparator, Date.ISO8601FormatStyle.TimeZoneSeparator) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.!=(Date.ISO8601FormatStyle.TimeZoneSeparator,Date.ISO8601FormatStyle.TimeZoneSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.hashValue(Date.ISO8601FormatStyle.TimeZoneSeparator)", { $0.hashValue } as @Sendable (Date.ISO8601FormatStyle.TimeZoneSeparator) -> Int)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.hashValue(Date.ISO8601FormatStyle.TimeZoneSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.rawValue(Date.ISO8601FormatStyle.TimeZoneSeparator)", { $0.rawValue } as @Sendable (Date.ISO8601FormatStyle.TimeZoneSeparator) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.rawValue(Date.ISO8601FormatStyle.TimeZoneSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.init(rawValue:String)", { Date.ISO8601FormatStyle.TimeZoneSeparator(rawValue: $0) } as @Sendable (String) -> Date.ISO8601FormatStyle.TimeZoneSeparator?)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.rawValue(Date.ISO8601FormatStyle.TimeZoneSeparator)", { $0.rawValue } as @Sendable (Date.ISO8601FormatStyle.TimeZoneSeparator) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.TimeZoneSeparator.rawValue(Date.ISO8601FormatStyle.TimeZoneSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.timeZoneSeparator(Date.ISO8601FormatStyle)", { $0.timeZoneSeparator } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle.TimeZoneSeparator)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.timeZoneSeparator(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.timeZone(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.TimeZoneSeparator)", { $0.timeZone(separator: $1) } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.TimeZoneSeparator) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.timeZone(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.TimeZoneSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.!=(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)", { $0 != $1 } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.!=(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.timeZoneSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.TimeZoneSeparator)", { $0.timeZoneSeparator($1) } as @Sendable (Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.TimeZoneSeparator) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.timeZoneSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.TimeZoneSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.timeZone(Date.ISO8601FormatStyle)", { $0.timeZone } as @Sendable (Date.ISO8601FormatStyle) -> TimeZone)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.timeZone(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.ISO8601FormatStyle.timeZone(Date.ISO8601FormatStyle,TimeZone) set", { $0.timeZone = $1 } as @Sendable (inout Date.ISO8601FormatStyle, TimeZone) -> Void)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.timeZone(Date.ISO8601FormatStyle,TimeZone) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.locale(Date.ISO8601FormatStyle,Locale)", { $0.locale($1) } as @Sendable (Date.ISO8601FormatStyle, Locale) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.locale(Date.ISO8601FormatStyle,Locale)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.year(Date.ISO8601FormatStyle)", { $0.year() } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.year(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.month(Date.ISO8601FormatStyle)", { $0.month() } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.month(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.day(Date.ISO8601FormatStyle)", { $0.day() } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.day(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.weekOfYear(Date.ISO8601FormatStyle)", { $0.weekOfYear() } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.weekOfYear(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.time(Date.ISO8601FormatStyle,Bool)", { $0.time(includingFractionalSeconds: $1) } as @Sendable (Date.ISO8601FormatStyle, Bool) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.time(Date.ISO8601FormatStyle,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.init(dateSeparator:Date.ISO8601FormatStyle.DateSeparator,dateTimeSeparator:Date.ISO8601FormatStyle.DateTimeSeparator,timeZone:TimeZone)", { Date.ISO8601FormatStyle(dateSeparator: $0, dateTimeSeparator: $1, timeZone: $2) } as @Sendable (Date.ISO8601FormatStyle.DateSeparator, Date.ISO8601FormatStyle.DateTimeSeparator, TimeZone) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.init(dateSeparator:Date.ISO8601FormatStyle.DateSeparator,dateTimeSeparator:Date.ISO8601FormatStyle.DateTimeSeparator,timeZone:TimeZone)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.init(dateSeparator:Date.ISO8601FormatStyle.DateSeparator,dateTimeSeparator:Date.ISO8601FormatStyle.DateTimeSeparator,timeSeparator:Date.ISO8601FormatStyle.TimeSeparator,timeZoneSeparator:Date.ISO8601FormatStyle.TimeZoneSeparator,includingFractionalSeconds:Bool,timeZone:TimeZone)", { Date.ISO8601FormatStyle(dateSeparator: $0, dateTimeSeparator: $1, timeSeparator: $2, timeZoneSeparator: $3, includingFractionalSeconds: $4, timeZone: $5) } as @Sendable (Date.ISO8601FormatStyle.DateSeparator, Date.ISO8601FormatStyle.DateTimeSeparator, Date.ISO8601FormatStyle.TimeSeparator, Date.ISO8601FormatStyle.TimeZoneSeparator, Bool, TimeZone) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.init(dateSeparator:Date.ISO8601FormatStyle.DateSeparator,dateTimeSeparator:Date.ISO8601FormatStyle.DateTimeSeparator,timeSeparator:Date.ISO8601FormatStyle.TimeSeparator,timeZoneSeparator:Date.ISO8601FormatStyle.TimeZoneSeparator,includingFractionalSeconds:Bool,timeZone:TimeZone)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.iso8601(timeZone:TimeZone,includingFractionalSeconds:Bool,dateSeparator:Date.ISO8601FormatStyle.DateSeparator,dateTimeSeparator:Date.ISO8601FormatStyle.DateTimeSeparator,timeSeparator:Date.ISO8601FormatStyle.TimeSeparator)", { Date.ISO8601FormatStyle.iso8601(timeZone: $0, includingFractionalSeconds: $1, dateSeparator: $2, dateTimeSeparator: $3, timeSeparator: $4) } as @Sendable (TimeZone, Bool, Date.ISO8601FormatStyle.DateSeparator, Date.ISO8601FormatStyle.DateTimeSeparator, Date.ISO8601FormatStyle.TimeSeparator) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.iso8601(timeZone:TimeZone,includingFractionalSeconds:Bool,dateSeparator:Date.ISO8601FormatStyle.DateSeparator,dateTimeSeparator:Date.ISO8601FormatStyle.DateTimeSeparator,timeSeparator:Date.ISO8601FormatStyle.TimeSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.iso8601Date(timeZone:TimeZone,dateSeparator:Date.ISO8601FormatStyle.DateSeparator)", { Date.ISO8601FormatStyle.iso8601Date(timeZone: $0, dateSeparator: $1) } as @Sendable (TimeZone, Date.ISO8601FormatStyle.DateSeparator) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.iso8601Date(timeZone:TimeZone,dateSeparator:Date.ISO8601FormatStyle.DateSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.iso8601WithTimeZone(includingFractionalSeconds:Bool,dateSeparator:Date.ISO8601FormatStyle.DateSeparator,dateTimeSeparator:Date.ISO8601FormatStyle.DateTimeSeparator,timeSeparator:Date.ISO8601FormatStyle.TimeSeparator,timeZoneSeparator:Date.ISO8601FormatStyle.TimeZoneSeparator)", { Date.ISO8601FormatStyle.iso8601WithTimeZone(includingFractionalSeconds: $0, dateSeparator: $1, dateTimeSeparator: $2, timeSeparator: $3, timeZoneSeparator: $4) } as @Sendable (Bool, Date.ISO8601FormatStyle.DateSeparator, Date.ISO8601FormatStyle.DateTimeSeparator, Date.ISO8601FormatStyle.TimeSeparator, Date.ISO8601FormatStyle.TimeZoneSeparator) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.iso8601WithTimeZone(includingFractionalSeconds:Bool,dateSeparator:Date.ISO8601FormatStyle.DateSeparator,dateTimeSeparator:Date.ISO8601FormatStyle.DateTimeSeparator,timeSeparator:Date.ISO8601FormatStyle.TimeSeparator,timeZoneSeparator:Date.ISO8601FormatStyle.TimeZoneSeparator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601Format(Date,Date.ISO8601FormatStyle)", { $0.ISO8601Format($1) } as @Sendable (Date, Date.ISO8601FormatStyle) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601Format(Date,Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.format(Date.ISO8601FormatStyle,Date)", { $0.format($1) } as @Sendable (Date.ISO8601FormatStyle, Date) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.format(Date.ISO8601FormatStyle,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.format(Date.ISO8601FormatStyle,Date)", { $0.format($1) } as @Sendable (Date.ISO8601FormatStyle, Date) -> String)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.format(Date.ISO8601FormatStyle,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.parseStrategy(Date.ISO8601FormatStyle)", { $0.parseStrategy } as @Sendable (Date.ISO8601FormatStyle) -> Date.ISO8601FormatStyle)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.parseStrategy(Date.ISO8601FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.parse(Date.ISO8601FormatStyle,String) throws", { try $0.parse($1) } as @Sendable (Date.ISO8601FormatStyle, String) throws -> Date)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.parse(Date.ISO8601FormatStyle,String) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.parse(Date.ISO8601FormatStyle,String) throws", { try $0.parse($1) } as @Sendable (Date.ISO8601FormatStyle, String) throws -> Date)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.parse(Date.ISO8601FormatStyle,String) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ISO8601FormatStyle.parse(Date.ISO8601FormatStyle,String) throws", { try $0.parse($1) } as @Sendable (Date.ISO8601FormatStyle, String) throws -> Date)
    } else {
        try обработать("Foundation.Date.ISO8601FormatStyle.parse(Date.ISO8601FormatStyle,String) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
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
