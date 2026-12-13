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
    try выполнить(&память, "Foundation.URL.init(string:String)", { URL(string: $0) } as @Sendable (String) -> URL?)
    try выполнить(&память, "Foundation.URL.absoluteURL(URL)", { $0.absoluteURL } as @Sendable (URL) -> URL)
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    try выполнить(&память, "Foundation.URL.scheme(URL)", { $0.scheme } as @Sendable (URL) -> String?)
    try выполнить(&память, "Foundation.URL.port(URL)", { $0.port } as @Sendable (URL) -> Int?)
    try выполнить(&память, "Foundation.URL.isFileURL(URL)", { $0.isFileURL } as @Sendable (URL) -> Bool)
    try выполнить(&память, "Foundation.URL.hasDirectoryPath(URL)", { $0.hasDirectoryPath } as @Sendable (URL) -> Bool)
    try выполнить(&память, "Foundation.URL.lastPathComponent(URL)", { $0.lastPathComponent } as @Sendable (URL) -> String)
    try выполнить(&память, "Foundation.URL.pathExtension(URL)", { $0.pathExtension } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.pathComponents(URL)", { $0.pathComponents } as @Sendable (URL) -> [String])
    } else {
        try обработать("Foundation.URL.pathComponents(URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.relativePath(URL)", { $0.relativePath } as @Sendable (URL) -> String)
    try выполнить(&память, "Foundation.URL.relativeString(URL)", { $0.relativeString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.description(URL)", { $0.description } as @Sendable (URL) -> String)
    } else {
        try обработать("Foundation.URL.description(URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.host(URL,Bool)", { $0.host(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
    try выполнить(&память, "Foundation.URL.fragment(URL,Bool)", { $0.fragment(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.user(URL,Bool)", { $0.user(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
    } else {
        try обработать("Foundation.URL.user(URL,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.password(URL,Bool)", { $0.password(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
    } else {
        try обработать("Foundation.URL.password(URL,Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.path(URL,Bool)", { $0.path(percentEncoded: $1) } as @Sendable (URL, Bool) -> String)
    try выполнить(&память, "Foundation.URL.query(URL,Bool)", { $0.query(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
    try выполнить(&память, "Foundation.URL.query(URL,Bool)", { $0.query(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.debugDescription(URL)", { $0.debugDescription } as @Sendable (URL) -> String)
    } else {
        try обработать("Foundation.URL.debugDescription(URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.baseURL(URL)", { $0.baseURL } as @Sendable (URL) -> URL?)
    try выполнить(&память, "Foundation.URL.dataRepresentation(URL)", { $0.dataRepresentation } as @Sendable (URL) -> Data)
    try выполнить(&память, "Foundation.URL.init(dataRepresentation:Data,relativeTo:URL?,isAbsolute:Bool)", { URL(dataRepresentation: $0, relativeTo: $1, isAbsolute: $2) } as @Sendable (Data, URL?, Bool) -> URL?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.==(URL,URL)", { $0 == $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.==(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.init(string:String,relativeTo:URL?)", { URL(string: $0, relativeTo: $1) } as @Sendable (String, URL?) -> URL?)
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.!=(URL,URL)", { $0 != $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.!=(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.init(string:String,encodingInvalidCharacters:Bool)", { URL(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URL?)
    try выполнить(&память, "Foundation.URL.init(string:String,encodingInvalidCharacters:Bool)", { URL(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URL?)
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.DirectoryHint.isDirectory()", { URL.DirectoryHint.isDirectory } as @Sendable () -> URL.DirectoryHint)
    } else {
        try обработать("Foundation.URL.DirectoryHint.isDirectory()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.DirectoryHint.notDirectory()", { URL.DirectoryHint.notDirectory } as @Sendable () -> URL.DirectoryHint)
    } else {
        try обработать("Foundation.URL.DirectoryHint.notDirectory()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.DirectoryHint.inferFromPath()", { URL.DirectoryHint.inferFromPath } as @Sendable () -> URL.DirectoryHint)
    } else {
        try обработать("Foundation.URL.DirectoryHint.inferFromPath()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.DirectoryHint.checkFileSystem()", { URL.DirectoryHint.checkFileSystem } as @Sendable () -> URL.DirectoryHint)
    } else {
        try обработать("Foundation.URL.DirectoryHint.checkFileSystem()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.DirectoryHint.!=(URL.DirectoryHint,URL.DirectoryHint)", { $0 != $1 } as @Sendable (URL.DirectoryHint, URL.DirectoryHint) -> Bool)
    } else {
        try обработать("Foundation.URL.DirectoryHint.!=(URL.DirectoryHint,URL.DirectoryHint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(filePath:String,directoryHint:URL.DirectoryHint,relativeTo:URL?)", { URL(filePath: $0, directoryHint: $1, relativeTo: $2) } as @Sendable (String, URL.DirectoryHint, URL?) -> URL)
    } else {
        try обработать("Foundation.URL.init(filePath:String,directoryHint:URL.DirectoryHint,relativeTo:URL?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.isFileURL(URL)", { $0.isFileURL } as @Sendable (URL) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.standardizedFileURL(URL)", { $0.standardizedFileURL } as @Sendable (URL) -> URL)
    } else {
        try обработать("Foundation.URL.standardizedFileURL(URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.path(URL,Bool)", { $0.path(percentEncoded: $1) } as @Sendable (URL, Bool) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.resolvingSymlinksInPath(URL)", { $0.resolvingSymlinksInPath() } as @Sendable (URL) -> URL)
    } else {
        try обработать("Foundation.URL.resolvingSymlinksInPath(URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.resolveSymlinksInPath(URL) mutating", { $0.resolveSymlinksInPath() } as @Sendable (inout URL) -> Void)
    } else {
        try обработать("Foundation.URL.resolveSymlinksInPath(URL) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.==(URL,URL)", { $0 == $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.==(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.standardized(URL)", { $0.standardized } as @Sendable (URL) -> URL)
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.standardize(URL) mutating", { $0.standardize() } as @Sendable (inout URL) -> Void)
    } else {
        try обработать("Foundation.URL.standardize(URL) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.==(URL,URL)", { $0 == $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.==(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.deletingLastPathComponent(URL)", { $0.deletingLastPathComponent() } as @Sendable (URL) -> URL)
    try выполнить(&память, "Foundation.URL.deletingPathExtension(URL)", { $0.deletingPathExtension() } as @Sendable (URL) -> URL)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Foundation.URL.lastPathComponent(URL)", { $0.lastPathComponent } as @Sendable (URL) -> String)
    try выполнить(&память, "Foundation.URL.appendingPathExtension(URL,String)", { $0.appendingPathExtension($1) } as @Sendable (URL, String) -> URL)
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.appendPathExtension(URL,String) mutating", { $0.appendPathExtension($1) } as @Sendable (inout URL, String) -> Void)
    } else {
        try обработать("Foundation.URL.appendPathExtension(URL,String) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.==(URL,URL)", { $0 == $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.==(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.deletePathExtension(URL) mutating", { $0.deletePathExtension() } as @Sendable (inout URL) -> Void)
    } else {
        try обработать("Foundation.URL.deletePathExtension(URL) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.pathExtension(URL)", { $0.pathExtension } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.deleteLastPathComponent(URL) mutating", { $0.deleteLastPathComponent() } as @Sendable (inout URL) -> Void)
    } else {
        try обработать("Foundation.URL.deleteLastPathComponent(URL) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.lastPathComponent(URL)", { $0.lastPathComponent } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.currentDirectory()", { URL.currentDirectory() } as @Sendable () -> URL)
    } else {
        try обработать("Foundation.URL.currentDirectory()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.isFileURL(URL)", { $0.isFileURL } as @Sendable (URL) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.temporaryDirectory()", { URL.temporaryDirectory } as @Sendable () -> URL)
    } else {
        try обработать("Foundation.URL.temporaryDirectory()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.isFileURL(URL)", { $0.isFileURL } as @Sendable (URL) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.homeDirectory()", { URL.homeDirectory } as @Sendable () -> URL)
    } else {
        try обработать("Foundation.URL.homeDirectory()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.isFileURL(URL)", { $0.isFileURL } as @Sendable (URL) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.homeDirectory(forUser:String)", { URL.homeDirectory(forUser: $0) } as @Sendable (String) -> URL?)
    } else {
        try обработать("Foundation.URL.homeDirectory(forUser:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URLQueryItem.init(name:String,value:String?)", { URLQueryItem(name: $0, value: $1) } as @Sendable (String, String?) -> URLQueryItem)
    try выполнить(&память, "Foundation.URLQueryItem.init(name:String,value:String?)", { URLQueryItem(name: $0, value: $1) } as @Sendable (String, String?) -> URLQueryItem)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLQueryItem.name(URLQueryItem)", { $0.name } as @Sendable (URLQueryItem) -> String)
    } else {
        try обработать("Foundation.URLQueryItem.name(URLQueryItem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLQueryItem.value(URLQueryItem)", { $0.value } as @Sendable (URLQueryItem) -> String?)
    } else {
        try обработать("Foundation.URLQueryItem.value(URLQueryItem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLQueryItem.value(URLQueryItem)", { $0.value } as @Sendable (URLQueryItem) -> String?)
    } else {
        try обработать("Foundation.URLQueryItem.value(URLQueryItem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLQueryItem.==(URLQueryItem,URLQueryItem)", { $0 == $1 } as @Sendable (URLQueryItem, URLQueryItem) -> Bool)
    } else {
        try обработать("Foundation.URLQueryItem.==(URLQueryItem,URLQueryItem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLQueryItem.!=(URLQueryItem,URLQueryItem)", { $0 != $1 } as @Sendable (URLQueryItem, URLQueryItem) -> Bool)
    } else {
        try обработать("Foundation.URLQueryItem.!=(URLQueryItem,URLQueryItem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLQueryItem.debugDescription(URLQueryItem)", { $0.debugDescription } as @Sendable (URLQueryItem) -> String)
    } else {
        try обработать("Foundation.URLQueryItem.debugDescription(URLQueryItem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLQueryItem.description(URLQueryItem)", { $0.description } as @Sendable (URLQueryItem) -> String)
    } else {
        try обработать("Foundation.URLQueryItem.description(URLQueryItem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.appending(URL,[URLQueryItem])", { $0.appending(queryItems: $1) } as @Sendable (URL, [URLQueryItem]) -> URL)
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.append(URL,[URLQueryItem]) mutating", { $0.append(queryItems: $1) } as @Sendable (inout URL, [URLQueryItem]) -> Void)
    } else {
        try обработать("Foundation.URL.append(URL,[URLQueryItem]) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.==(URL,URL)", { $0 == $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.==(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.query(URL,Bool)", { $0.query(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.init()", { URLComponents() } as @Sendable () -> URLComponents)
    } else {
        try обработать("Foundation.URLComponents.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.init(string:String)", { URLComponents(string: $0) } as @Sendable (String) -> URLComponents?)
    } else {
        try обработать("Foundation.URLComponents.init(string:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.init(string:String,encodingInvalidCharacters:Bool)", { URLComponents(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URLComponents?)
    } else {
        try обработать("Foundation.URLComponents.init(string:String,encodingInvalidCharacters:Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.init(url:URL,resolvingAgainstBaseURL:Bool)", { URLComponents(url: $0, resolvingAgainstBaseURL: $1) } as @Sendable (URL, Bool) -> URLComponents?)
    } else {
        try обработать("Foundation.URLComponents.init(url:URL,resolvingAgainstBaseURL:Bool)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.==(URLComponents,URLComponents)", { $0 == $1 } as @Sendable (URLComponents, URLComponents) -> Bool)
    } else {
        try обработать("Foundation.URLComponents.==(URLComponents,URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.==(URLComponents,URLComponents)", { $0 == $1 } as @Sendable (URLComponents, URLComponents) -> Bool)
    } else {
        try обработать("Foundation.URLComponents.==(URLComponents,URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.!=(URLComponents,URLComponents)", { $0 != $1 } as @Sendable (URLComponents, URLComponents) -> Bool)
    } else {
        try обработать("Foundation.URLComponents.!=(URLComponents,URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.description(URLComponents)", { $0.description } as @Sendable (URLComponents) -> String)
    } else {
        try обработать("Foundation.URLComponents.description(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.debugDescription(URLComponents)", { $0.debugDescription } as @Sendable (URLComponents) -> String)
    } else {
        try обработать("Foundation.URLComponents.debugDescription(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.scheme(URLComponents,String?) set", { if let value = $1 { let letter = { (byte: UInt8) in (65...90).contains(byte) || (97...122).contains(byte) }; guard let first = value.utf8.first, letter(first), value.utf8.dropFirst().allSatisfy({ letter($0) || (48...57).contains($0) || [43, 45, 46].contains($0) }) else { throw NSError(domain: "FUMA.URLComponents", code: 1) } }; $0.scheme = $1 } as @Sendable (inout URLComponents, String?) throws -> Void)
    } else {
        try обработать("Foundation.URLComponents.scheme(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.scheme(URLComponents)", { $0.scheme } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.scheme(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.host(URLComponents,String?) set", { $0.host = $1 } as @Sendable (inout URLComponents, String?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.host(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.host(URLComponents)", { $0.host } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.host(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.encodedHost(URLComponents,String?) set", { $0.encodedHost = $1 } as @Sendable (inout URLComponents, String?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.encodedHost(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.encodedHost(URLComponents)", { $0.encodedHost } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.encodedHost(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.port(URLComponents,Int?) set", { if let value = $1, value < 0 { throw NSError(domain: "FUMA.URLComponents", code: 2) }; $0.port = $1 } as @Sendable (inout URLComponents, Int?) throws -> Void)
    } else {
        try обработать("Foundation.URLComponents.port(URLComponents,Int?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.port(URLComponents)", { $0.port } as @Sendable (URLComponents) -> Int?)
    } else {
        try обработать("Foundation.URLComponents.port(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.user(URLComponents,String?) set", { $0.user = $1 } as @Sendable (inout URLComponents, String?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.user(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.user(URLComponents)", { $0.user } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.user(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.password(URLComponents,String?) set", { $0.password = $1 } as @Sendable (inout URLComponents, String?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.password(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.password(URLComponents)", { $0.password } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.password(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.path(URLComponents,String) set", { $0.path = $1 } as @Sendable (inout URLComponents, String) -> Void)
    } else {
        try обработать("Foundation.URLComponents.path(URLComponents,String) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.path(URLComponents)", { $0.path } as @Sendable (URLComponents) -> String)
    } else {
        try обработать("Foundation.URLComponents.path(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.query(URLComponents,String?) set", { $0.query = $1 } as @Sendable (inout URLComponents, String?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.query(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.query(URLComponents)", { $0.query } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.query(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.fragment(URLComponents,String?) set", { $0.fragment = $1 } as @Sendable (inout URLComponents, String?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.fragment(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.fragment(URLComponents)", { $0.fragment } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.fragment(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.percentEncodedUser(URLComponents,String?) set", { if let value = $1, !({ (value: String, level: UInt8) -> Bool in let classes: [UInt8] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,1,5,1,1,1,1,1,1,1,1,1,3,2,2,2,2,2,2,2,2,2,2,1,1,0,1,0,4,3,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,1,0,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,0]; var remaining = 0; for byte in value.utf8 { guard byte < 128 else { return false }; let kind = classes[Int(byte)]; if remaining > 0 { guard kind == 2 else { return false }; remaining -= 1 } else if kind == 5 { remaining = 2 } else if kind == 0 || kind > level { return false } }; return remaining == 0 })(value, 2) { throw NSError(domain: "FUMA.URLComponents", code: 3) }; $0.percentEncodedUser = $1 } as @Sendable (inout URLComponents, String?) throws -> Void)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedUser(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.percentEncodedUser(URLComponents)", { $0.percentEncodedUser } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedUser(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.percentEncodedPassword(URLComponents,String?) set", { if let value = $1, !({ (value: String, level: UInt8) -> Bool in let classes: [UInt8] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,1,5,1,1,1,1,1,1,1,1,1,3,2,2,2,2,2,2,2,2,2,2,1,1,0,1,0,4,3,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,1,0,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,0]; var remaining = 0; for byte in value.utf8 { guard byte < 128 else { return false }; let kind = classes[Int(byte)]; if remaining > 0 { guard kind == 2 else { return false }; remaining -= 1 } else if kind == 5 { remaining = 2 } else if kind == 0 || kind > level { return false } }; return remaining == 0 })(value, 2) { throw NSError(domain: "FUMA.URLComponents", code: 3) }; $0.percentEncodedPassword = $1 } as @Sendable (inout URLComponents, String?) throws -> Void)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedPassword(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.percentEncodedPassword(URLComponents)", { $0.percentEncodedPassword } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedPassword(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.percentEncodedPath(URLComponents,String) set", { if !({ (value: String, level: UInt8) -> Bool in let classes: [UInt8] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,1,5,1,1,1,1,1,1,1,1,1,3,2,2,2,2,2,2,2,2,2,2,1,1,0,1,0,4,3,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,1,0,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,0]; var remaining = 0; for byte in value.utf8 { guard byte < 128 else { return false }; let kind = classes[Int(byte)]; if remaining > 0 { guard kind == 2 else { return false }; remaining -= 1 } else if kind == 5 { remaining = 2 } else if kind == 0 || kind > level { return false } }; return remaining == 0 })($1, 3) { throw NSError(domain: "FUMA.URLComponents", code: 3) }; $0.percentEncodedPath = $1 } as @Sendable (inout URLComponents, String) throws -> Void)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedPath(URLComponents,String) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.percentEncodedPath(URLComponents)", { $0.percentEncodedPath } as @Sendable (URLComponents) -> String)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedPath(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.percentEncodedQuery(URLComponents,String?) set", { if let value = $1, !({ (value: String, level: UInt8) -> Bool in let classes: [UInt8] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,1,5,1,1,1,1,1,1,1,1,1,3,2,2,2,2,2,2,2,2,2,2,1,1,0,1,0,4,3,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,1,0,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,0]; var remaining = 0; for byte in value.utf8 { guard byte < 128 else { return false }; let kind = classes[Int(byte)]; if remaining > 0 { guard kind == 2 else { return false }; remaining -= 1 } else if kind == 5 { remaining = 2 } else if kind == 0 || kind > level { return false } }; return remaining == 0 })(value, 4) { throw NSError(domain: "FUMA.URLComponents", code: 3) }; $0.percentEncodedQuery = $1 } as @Sendable (inout URLComponents, String?) throws -> Void)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedQuery(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.percentEncodedQuery(URLComponents)", { $0.percentEncodedQuery } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedQuery(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.percentEncodedFragment(URLComponents,String?) set", { if let value = $1, !({ (value: String, level: UInt8) -> Bool in let classes: [UInt8] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,1,5,1,1,1,1,1,1,1,1,1,3,2,2,2,2,2,2,2,2,2,2,1,1,0,1,0,4,3,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,1,0,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,0]; var remaining = 0; for byte in value.utf8 { guard byte < 128 else { return false }; let kind = classes[Int(byte)]; if remaining > 0 { guard kind == 2 else { return false }; remaining -= 1 } else if kind == 5 { remaining = 2 } else if kind == 0 || kind > level { return false } }; return remaining == 0 })(value, 4) { throw NSError(domain: "FUMA.URLComponents", code: 3) }; $0.percentEncodedFragment = $1 } as @Sendable (inout URLComponents, String?) throws -> Void)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedFragment(URLComponents,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.percentEncodedFragment(URLComponents)", { $0.percentEncodedFragment } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedFragment(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.string(URLComponents)", { $0.string } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.string(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.url(URLComponents)", { $0.url } as @Sendable (URLComponents) -> URL?)
    } else {
        try обработать("Foundation.URLComponents.url(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.url(URLComponents,URL?)", { $0.url(relativeTo: $1) } as @Sendable (URLComponents, URL?) -> URL?)
    } else {
        try обработать("Foundation.URLComponents.url(URLComponents,URL?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.==(URL,URL)", { $0 == $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.==(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.queryItems(URLComponents)", { $0.queryItems } as @Sendable (URLComponents) -> [URLQueryItem]?)
    } else {
        try обработать("Foundation.URLComponents.queryItems(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.queryItems(URLComponents,[URLQueryItem]?) set", { $0.queryItems = $1 } as @Sendable (inout URLComponents, [URLQueryItem]?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.queryItems(URLComponents,[URLQueryItem]?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.query(URLComponents)", { $0.query } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.query(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.queryItems(URLComponents,[URLQueryItem]?) set", { $0.queryItems = $1 } as @Sendable (inout URLComponents, [URLQueryItem]?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.queryItems(URLComponents,[URLQueryItem]?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.percentEncodedQuery(URLComponents)", { $0.percentEncodedQuery } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedQuery(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.percentEncodedQueryItems(URLComponents)", { $0.percentEncodedQueryItems } as @Sendable (URLComponents) -> [URLQueryItem]?)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedQueryItems(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.percentEncodedQueryItems(URLComponents,[URLQueryItem]?) set", { $0.percentEncodedQueryItems = $1 } as @Sendable (inout URLComponents, [URLQueryItem]?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedQueryItems(URLComponents,[URLQueryItem]?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.query(URLComponents)", { $0.query } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.query(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLComponents.percentEncodedQueryItems(URLComponents,[URLQueryItem]?) set", { $0.percentEncodedQueryItems = $1 } as @Sendable (inout URLComponents, [URLQueryItem]?) -> Void)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedQueryItems(URLComponents,[URLQueryItem]?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.percentEncodedQuery(URLComponents)", { $0.percentEncodedQuery } as @Sendable (URLComponents) -> String?)
    } else {
        try обработать("Foundation.URLComponents.percentEncodedQuery(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.UUID.init(uuidString:String)", { UUID(uuidString: $0) } as @Sendable (String) -> UUID?)
    try выполнить(&память, "Foundation.UUID.uuidString(UUID)", { $0.uuidString } as @Sendable (UUID) -> String)
    try выполнить(&память, "Foundation.UUID.description(UUID)", { $0.description } as @Sendable (UUID) -> String)
    try выполнить(&память, "Foundation.UUID.debugDescription(UUID)", { $0.debugDescription } as @Sendable (UUID) -> String)
    try выполнить(&память, "Foundation.UUID.init(uuidString:String)", { UUID(uuidString: $0) } as @Sendable (String) -> UUID?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.==(UUID,UUID)", { $0 == $1 } as @Sendable (UUID, UUID) -> Bool)
    } else {
        try обработать("Foundation.UUID.==(UUID,UUID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.!=(UUID,UUID)", { $0 != $1 } as @Sendable (UUID, UUID) -> Bool)
    } else {
        try обработать("Foundation.UUID.!=(UUID,UUID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.<(UUID,UUID)", { $0 < $1 } as @Sendable (UUID, UUID) -> Bool)
    } else {
        try обработать("Foundation.UUID.<(UUID,UUID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.<=(UUID,UUID)", { $0 <= $1 } as @Sendable (UUID, UUID) -> Bool)
    } else {
        try обработать("Foundation.UUID.<=(UUID,UUID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.>(UUID,UUID)", { $0 > $1 } as @Sendable (UUID, UUID) -> Bool)
    } else {
        try обработать("Foundation.UUID.>(UUID,UUID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.>=(UUID,UUID)", { $0 >= $1 } as @Sendable (UUID, UUID) -> Bool)
    } else {
        try обработать("Foundation.UUID.>=(UUID,UUID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.init()", { UUID() } as @Sendable () -> UUID)
    } else {
        try обработать("Foundation.UUID.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.==(UUID,UUID)", { $0 == $1 } as @Sendable (UUID, UUID) -> Bool)
    } else {
        try обработать("Foundation.UUID.==(UUID,UUID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.UUID.init(uuidString:String)", { UUID(uuidString: $0) } as @Sendable (String) -> UUID?)
    try выполнить(&память, "Foundation.UUID.init(uuidString:String)", { UUID(uuidString: $0) } as @Sendable (String) -> UUID?)
    try выполнить(&память, "Foundation.UUID.uuidString(UUID)", { $0.uuidString } as @Sendable (UUID) -> String)
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "Foundation.UUID.uuidString(UUID)", { $0.uuidString } as @Sendable (UUID) -> String)
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.append(URL,[URLQueryItem]) mutating", { $0.append(queryItems: $1) } as @Sendable (inout URL, [URLQueryItem]) -> Void)
    } else {
        try обработать("Foundation.URL.append(URL,[URLQueryItem]) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.==(URL,URL)", { $0 == $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.==(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.init(String)", { URL.Template($0) } as @Sendable (String) -> URL.Template?)
    } else {
        try обработать("Foundation.URL.Template.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.VariableName.init(String)", { URL.Template.VariableName($0) } as @Sendable (String) -> URL.Template.VariableName)
    } else {
        try обработать("Foundation.URL.Template.VariableName.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.Value.text(String)", { URL.Template.Value.text($0) } as @Sendable (String) -> URL.Template.Value)
    } else {
        try обработать("Foundation.URL.Template.Value.text(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.Value.init(stringLiteral:String)", { URL.Template.Value(stringLiteral: $0) } as @Sendable (String) -> URL.Template.Value)
    } else {
        try обработать("Foundation.URL.Template.Value.init(stringLiteral:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.description(URL.Template)", { $0.description } as @Sendable (URL.Template) -> String)
    } else {
        try обработать("Foundation.URL.Template.description(URL.Template)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.==(URL.Template,URL.Template)", { $0 == $1 } as @Sendable (URL.Template, URL.Template) -> Bool)
    } else {
        try обработать("Foundation.URL.Template.==(URL.Template,URL.Template)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.!=(URL.Template,URL.Template)", { $0 != $1 } as @Sendable (URL.Template, URL.Template) -> Bool)
    } else {
        try обработать("Foundation.URL.Template.!=(URL.Template,URL.Template)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.VariableName.description(URL.Template.VariableName)", { $0.description } as @Sendable (URL.Template.VariableName) -> String)
    } else {
        try обработать("Foundation.URL.Template.VariableName.description(URL.Template.VariableName)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.VariableName.==(URL.Template.VariableName,URL.Template.VariableName)", { $0 == $1 } as @Sendable (URL.Template.VariableName, URL.Template.VariableName) -> Bool)
    } else {
        try обработать("Foundation.URL.Template.VariableName.==(URL.Template.VariableName,URL.Template.VariableName)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.VariableName.!=(URL.Template.VariableName,URL.Template.VariableName)", { $0 != $1 } as @Sendable (URL.Template.VariableName, URL.Template.VariableName) -> Bool)
    } else {
        try обработать("Foundation.URL.Template.VariableName.!=(URL.Template.VariableName,URL.Template.VariableName)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.Value.description(URL.Template.Value)", { $0.description } as @Sendable (URL.Template.Value) -> String)
    } else {
        try обработать("Foundation.URL.Template.Value.description(URL.Template.Value)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.Value.==(URL.Template.Value,URL.Template.Value)", { $0 == $1 } as @Sendable (URL.Template.Value, URL.Template.Value) -> Bool)
    } else {
        try обработать("Foundation.URL.Template.Value.==(URL.Template.Value,URL.Template.Value)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.Value.!=(URL.Template.Value,URL.Template.Value)", { $0 != $1 } as @Sendable (URL.Template.Value, URL.Template.Value) -> Bool)
    } else {
        try обработать("Foundation.URL.Template.Value.!=(URL.Template.Value,URL.Template.Value)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.DirectoryHint.==(URL.DirectoryHint,URL.DirectoryHint)", { $0 == $1 } as @Sendable (URL.DirectoryHint, URL.DirectoryHint) -> Bool)
    } else {
        try обработать("Foundation.URL.DirectoryHint.==(URL.DirectoryHint,URL.DirectoryHint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.hashValue(URL.Template)", { $0.hashValue } as @Sendable (URL.Template) -> Int)
    } else {
        try обработать("Foundation.URL.Template.hashValue(URL.Template)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.VariableName.hashValue(URL.Template.VariableName)", { $0.hashValue } as @Sendable (URL.Template.VariableName) -> Int)
    } else {
        try обработать("Foundation.URL.Template.VariableName.hashValue(URL.Template.VariableName)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.Value.hashValue(URL.Template.Value)", { $0.hashValue } as @Sendable (URL.Template.Value) -> Int)
    } else {
        try обработать("Foundation.URL.Template.Value.hashValue(URL.Template.Value)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.DirectoryHint.hashValue(URL.DirectoryHint)", { $0.hashValue } as @Sendable (URL.DirectoryHint) -> Int)
    } else {
        try обработать("Foundation.URL.DirectoryHint.hashValue(URL.DirectoryHint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.hashValue(URL)", { $0.hashValue } as @Sendable (URL) -> Int)
    } else {
        try обработать("Foundation.URL.hashValue(URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLComponents.hashValue(URLComponents)", { $0.hashValue } as @Sendable (URLComponents) -> Int)
    } else {
        try обработать("Foundation.URLComponents.hashValue(URLComponents)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLQueryItem.hashValue(URLQueryItem)", { $0.hashValue } as @Sendable (URLQueryItem) -> Int)
    } else {
        try обработать("Foundation.URLQueryItem.hashValue(URLQueryItem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.UUID.hashValue(UUID)", { $0.hashValue } as @Sendable (UUID) -> Int)
    } else {
        try обработать("Foundation.UUID.hashValue(UUID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.removeAllCachedResourceValues(URL) mutating", { $0.removeAllCachedResourceValues() } as @Sendable (inout URL) -> Void)
    } else {
        try обработать("Foundation.URL.removeAllCachedResourceValues(URL) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])", { URL(template: $0, variables: $1) } as @Sendable (URL.Template, [URL.Template.VariableName : URL.Template.Value]) -> URL?)
    } else {
        try обработать("Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.VariableName.init(String)", { URL.Template.VariableName($0) } as @Sendable (String) -> URL.Template.VariableName)
    } else {
        try обработать("Foundation.URL.Template.VariableName.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.VariableName.init(String)", { URL.Template.VariableName($0) } as @Sendable (String) -> URL.Template.VariableName)
    } else {
        try обработать("Foundation.URL.Template.VariableName.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.Value.text(String)", { URL.Template.Value.text($0) } as @Sendable (String) -> URL.Template.Value)
    } else {
        try обработать("Foundation.URL.Template.Value.text(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.Value.text(String)", { URL.Template.Value.text($0) } as @Sendable (String) -> URL.Template.Value)
    } else {
        try обработать("Foundation.URL.Template.Value.text(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.init(String)", { URL.Template($0) } as @Sendable (String) -> URL.Template?)
    } else {
        try обработать("Foundation.URL.Template.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])", { URL(template: $0, variables: $1) } as @Sendable (URL.Template, [URL.Template.VariableName : URL.Template.Value]) -> URL?)
    } else {
        try обработать("Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.Template.init(String)", { URL.Template($0) } as @Sendable (String) -> URL.Template?)
    } else {
        try обработать("Foundation.URL.Template.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])", { URL(template: $0, variables: $1) } as @Sendable (URL.Template, [URL.Template.VariableName : URL.Template.Value]) -> URL?)
    } else {
        try обработать("Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])", { URL(template: $0, variables: $1) } as @Sendable (URL.Template, [URL.Template.VariableName : URL.Template.Value]) -> URL?)
    } else {
        try обработать("Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value])
    } else {
        try обработать("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])", { URL(template: $0, variables: $1) } as @Sendable (URL.Template, [URL.Template.VariableName : URL.Template.Value]) -> URL?)
    } else {
        try обработать("Foundation.URL.init(template:URL.Template,variables:[URL.Template.VariableName : URL.Template.Value])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.absoluteString(URL)", { $0.absoluteString } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.addedToDirectoryDateKey()", { URLResourceKey.addedToDirectoryDateKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.addedToDirectoryDateKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.attributeModificationDateKey()", { URLResourceKey.attributeModificationDateKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.attributeModificationDateKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.canonicalPathKey()", { URLResourceKey.canonicalPathKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.canonicalPathKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.contentAccessDateKey()", { URLResourceKey.contentAccessDateKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.contentAccessDateKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.contentModificationDateKey()", { URLResourceKey.contentModificationDateKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.contentModificationDateKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.creationDateKey()", { URLResourceKey.creationDateKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.creationDateKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.customIconKey()", { URLResourceKey.customIconKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.customIconKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.documentIdentifierKey()", { URLResourceKey.documentIdentifierKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.documentIdentifierKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.effectiveIconKey()", { URLResourceKey.effectiveIconKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.effectiveIconKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.fileAllocatedSizeKey()", { URLResourceKey.fileAllocatedSizeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.fileAllocatedSizeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.fileResourceIdentifierKey()", { URLResourceKey.fileResourceIdentifierKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.fileResourceIdentifierKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.fileResourceTypeKey()", { URLResourceKey.fileResourceTypeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.fileResourceTypeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.fileSecurityKey()", { URLResourceKey.fileSecurityKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.fileSecurityKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.fileSizeKey()", { URLResourceKey.fileSizeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.fileSizeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.generationIdentifierKey()", { URLResourceKey.generationIdentifierKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.generationIdentifierKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.hasHiddenExtensionKey()", { URLResourceKey.hasHiddenExtensionKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.hasHiddenExtensionKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isAliasFileKey()", { URLResourceKey.isAliasFileKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isAliasFileKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isApplicationKey()", { URLResourceKey.isApplicationKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isApplicationKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isDirectoryKey()", { URLResourceKey.isDirectoryKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isDirectoryKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isExcludedFromBackupKey()", { URLResourceKey.isExcludedFromBackupKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isExcludedFromBackupKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isExecutableKey()", { URLResourceKey.isExecutableKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isExecutableKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isHiddenKey()", { URLResourceKey.isHiddenKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isHiddenKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isMountTriggerKey()", { URLResourceKey.isMountTriggerKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isMountTriggerKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isPackageKey()", { URLResourceKey.isPackageKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isPackageKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isReadableKey()", { URLResourceKey.isReadableKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isReadableKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isRegularFileKey()", { URLResourceKey.isRegularFileKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isRegularFileKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isSymbolicLinkKey()", { URLResourceKey.isSymbolicLinkKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isSymbolicLinkKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isSystemImmutableKey()", { URLResourceKey.isSystemImmutableKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isSystemImmutableKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isUbiquitousItemKey()", { URLResourceKey.isUbiquitousItemKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isUbiquitousItemKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isUserImmutableKey()", { URLResourceKey.isUserImmutableKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isUserImmutableKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isVolumeKey()", { URLResourceKey.isVolumeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isVolumeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isWritableKey()", { URLResourceKey.isWritableKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isWritableKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.keysOfUnsetValuesKey()", { URLResourceKey.keysOfUnsetValuesKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.keysOfUnsetValuesKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.labelColorKey()", { URLResourceKey.labelColorKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.labelColorKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.labelNumberKey()", { URLResourceKey.labelNumberKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.labelNumberKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.linkCountKey()", { URLResourceKey.linkCountKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.linkCountKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.localizedLabelKey()", { URLResourceKey.localizedLabelKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.localizedLabelKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.localizedNameKey()", { URLResourceKey.localizedNameKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.localizedNameKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.localizedTypeDescriptionKey()", { URLResourceKey.localizedTypeDescriptionKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.localizedTypeDescriptionKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.nameKey()", { URLResourceKey.nameKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.nameKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.parentDirectoryURLKey()", { URLResourceKey.parentDirectoryURLKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.parentDirectoryURLKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.pathKey()", { URLResourceKey.pathKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.pathKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.preferredIOBlockSizeKey()", { URLResourceKey.preferredIOBlockSizeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.preferredIOBlockSizeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.totalFileAllocatedSizeKey()", { URLResourceKey.totalFileAllocatedSizeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.totalFileAllocatedSizeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.totalFileSizeKey()", { URLResourceKey.totalFileSizeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.totalFileSizeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemContainerDisplayNameKey()", { URLResourceKey.ubiquitousItemContainerDisplayNameKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemContainerDisplayNameKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemDownloadRequestedKey()", { URLResourceKey.ubiquitousItemDownloadRequestedKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemDownloadRequestedKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemDownloadingErrorKey()", { URLResourceKey.ubiquitousItemDownloadingErrorKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemDownloadingErrorKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemDownloadingStatusKey()", { URLResourceKey.ubiquitousItemDownloadingStatusKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemDownloadingStatusKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemHasUnresolvedConflictsKey()", { URLResourceKey.ubiquitousItemHasUnresolvedConflictsKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemHasUnresolvedConflictsKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemIsDownloadingKey()", { URLResourceKey.ubiquitousItemIsDownloadingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemIsDownloadingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemIsUploadedKey()", { URLResourceKey.ubiquitousItemIsUploadedKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemIsUploadedKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemIsUploadingKey()", { URLResourceKey.ubiquitousItemIsUploadingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemIsUploadingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.ubiquitousItemUploadingErrorKey()", { URLResourceKey.ubiquitousItemUploadingErrorKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.ubiquitousItemUploadingErrorKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeAvailableCapacityKey()", { URLResourceKey.volumeAvailableCapacityKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeAvailableCapacityKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeCreationDateKey()", { URLResourceKey.volumeCreationDateKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeCreationDateKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIdentifierKey()", { URLResourceKey.volumeIdentifierKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIdentifierKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsAutomountedKey()", { URLResourceKey.volumeIsAutomountedKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsAutomountedKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsBrowsableKey()", { URLResourceKey.volumeIsBrowsableKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsBrowsableKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsEjectableKey()", { URLResourceKey.volumeIsEjectableKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsEjectableKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsEncryptedKey()", { URLResourceKey.volumeIsEncryptedKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsEncryptedKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsInternalKey()", { URLResourceKey.volumeIsInternalKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsInternalKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsJournalingKey()", { URLResourceKey.volumeIsJournalingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsJournalingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsLocalKey()", { URLResourceKey.volumeIsLocalKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsLocalKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsReadOnlyKey()", { URLResourceKey.volumeIsReadOnlyKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsReadOnlyKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsRemovableKey()", { URLResourceKey.volumeIsRemovableKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsRemovableKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeIsRootFileSystemKey()", { URLResourceKey.volumeIsRootFileSystemKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeIsRootFileSystemKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeLocalizedFormatDescriptionKey()", { URLResourceKey.volumeLocalizedFormatDescriptionKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeLocalizedFormatDescriptionKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeLocalizedNameKey()", { URLResourceKey.volumeLocalizedNameKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeLocalizedNameKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeMaximumFileSizeKey()", { URLResourceKey.volumeMaximumFileSizeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeMaximumFileSizeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeNameKey()", { URLResourceKey.volumeNameKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeNameKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeResourceCountKey()", { URLResourceKey.volumeResourceCountKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeResourceCountKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsAdvisoryFileLockingKey()", { URLResourceKey.volumeSupportsAdvisoryFileLockingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsAdvisoryFileLockingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsCasePreservedNamesKey()", { URLResourceKey.volumeSupportsCasePreservedNamesKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsCasePreservedNamesKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsCaseSensitiveNamesKey()", { URLResourceKey.volumeSupportsCaseSensitiveNamesKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsCaseSensitiveNamesKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsCompressionKey()", { URLResourceKey.volumeSupportsCompressionKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsCompressionKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsExclusiveRenamingKey()", { URLResourceKey.volumeSupportsExclusiveRenamingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsExclusiveRenamingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsExtendedSecurityKey()", { URLResourceKey.volumeSupportsExtendedSecurityKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsExtendedSecurityKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsFileCloningKey()", { URLResourceKey.volumeSupportsFileCloningKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsFileCloningKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsHardLinksKey()", { URLResourceKey.volumeSupportsHardLinksKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsHardLinksKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsJournalingKey()", { URLResourceKey.volumeSupportsJournalingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsJournalingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsPersistentIDsKey()", { URLResourceKey.volumeSupportsPersistentIDsKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsPersistentIDsKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsRenamingKey()", { URLResourceKey.volumeSupportsRenamingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsRenamingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsRootDirectoryDatesKey()", { URLResourceKey.volumeSupportsRootDirectoryDatesKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsRootDirectoryDatesKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsSparseFilesKey()", { URLResourceKey.volumeSupportsSparseFilesKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsSparseFilesKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsSwapRenamingKey()", { URLResourceKey.volumeSupportsSwapRenamingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsSwapRenamingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsSymbolicLinksKey()", { URLResourceKey.volumeSupportsSymbolicLinksKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsSymbolicLinksKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsVolumeSizesKey()", { URLResourceKey.volumeSupportsVolumeSizesKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsVolumeSizesKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeSupportsZeroRunsKey()", { URLResourceKey.volumeSupportsZeroRunsKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeSupportsZeroRunsKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeTotalCapacityKey()", { URLResourceKey.volumeTotalCapacityKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeTotalCapacityKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeURLForRemountingKey()", { URLResourceKey.volumeURLForRemountingKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeURLForRemountingKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeURLKey()", { URLResourceKey.volumeURLKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeURLKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.volumeUUIDStringKey()", { URLResourceKey.volumeUUIDStringKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.volumeUUIDStringKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.init(String)", { URLResourceKey($0) } as @Sendable (String) -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.init(String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.init(rawValue:String)", { URLResourceKey(rawValue: $0) } as @Sendable (String) -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.!=(URLResourceKey,URLResourceKey)", { $0 != $1 } as @Sendable (URLResourceKey, URLResourceKey) -> Bool)
    } else {
        try обработать("Foundation.URLResourceKey.!=(URLResourceKey,URLResourceKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.hashValue(URLResourceKey)", { $0.hashValue } as @Sendable (URLResourceKey) -> Int)
    } else {
        try обработать("Foundation.URLResourceKey.hashValue(URLResourceKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.init()", { URLResourceValues() } as @MainActor @Sendable () -> URLResourceValues)
    } else {
        try обработать("Foundation.URLResourceValues.init()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.addedToDirectoryDate(URLResourceValues)", { $0.addedToDirectoryDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.addedToDirectoryDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.attributeModificationDate(URLResourceValues)", { $0.attributeModificationDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.attributeModificationDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.canonicalPath(URLResourceValues)", { $0.canonicalPath } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.canonicalPath(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.contentAccessDate(URLResourceValues)", { $0.contentAccessDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.contentAccessDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.contentModificationDate(URLResourceValues)", { $0.contentModificationDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.contentModificationDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.creationDate(URLResourceValues)", { $0.creationDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.creationDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.documentIdentifier(URLResourceValues)", { $0.documentIdentifier } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.documentIdentifier(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.fileAllocatedSize(URLResourceValues)", { $0.fileAllocatedSize } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.fileAllocatedSize(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.fileResourceType(URLResourceValues)", { $0.fileResourceType } as @MainActor @Sendable (URLResourceValues) -> URLFileResourceType?)
    } else {
        try обработать("Foundation.URLResourceValues.fileResourceType(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.fileSize(URLResourceValues)", { $0.fileSize } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.fileSize(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.hasHiddenExtension(URLResourceValues)", { $0.hasHiddenExtension } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.hasHiddenExtension(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isAliasFile(URLResourceValues)", { $0.isAliasFile } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isAliasFile(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isApplication(URLResourceValues)", { $0.isApplication } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isApplication(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isDirectory(URLResourceValues)", { $0.isDirectory } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isDirectory(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isExcludedFromBackup(URLResourceValues)", { $0.isExcludedFromBackup } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isExcludedFromBackup(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isExecutable(URLResourceValues)", { $0.isExecutable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isExecutable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isHidden(URLResourceValues)", { $0.isHidden } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isHidden(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isMountTrigger(URLResourceValues)", { $0.isMountTrigger } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isMountTrigger(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isPackage(URLResourceValues)", { $0.isPackage } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isPackage(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isReadable(URLResourceValues)", { $0.isReadable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isReadable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isRegularFile(URLResourceValues)", { $0.isRegularFile } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isRegularFile(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isSymbolicLink(URLResourceValues)", { $0.isSymbolicLink } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isSymbolicLink(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isSystemImmutable(URLResourceValues)", { $0.isSystemImmutable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isSystemImmutable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isUbiquitousItem(URLResourceValues)", { $0.isUbiquitousItem } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isUbiquitousItem(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isUserImmutable(URLResourceValues)", { $0.isUserImmutable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isUserImmutable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isVolume(URLResourceValues)", { $0.isVolume } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isVolume(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isWritable(URLResourceValues)", { $0.isWritable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isWritable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.labelNumber(URLResourceValues)", { $0.labelNumber } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.labelNumber(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.linkCount(URLResourceValues)", { $0.linkCount } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.linkCount(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.localizedLabel(URLResourceValues)", { $0.localizedLabel } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.localizedLabel(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.localizedName(URLResourceValues)", { $0.localizedName } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.localizedName(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.localizedTypeDescription(URLResourceValues)", { $0.localizedTypeDescription } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.localizedTypeDescription(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.name(URLResourceValues)", { $0.name } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.name(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.parentDirectory(URLResourceValues)", { $0.parentDirectory } as @MainActor @Sendable (URLResourceValues) -> URL?)
    } else {
        try обработать("Foundation.URLResourceValues.parentDirectory(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.path(URLResourceValues)", { $0.path } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.path(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.preferredIOBlockSize(URLResourceValues)", { $0.preferredIOBlockSize } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.preferredIOBlockSize(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.totalFileAllocatedSize(URLResourceValues)", { $0.totalFileAllocatedSize } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.totalFileAllocatedSize(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.totalFileSize(URLResourceValues)", { $0.totalFileSize } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.totalFileSize(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.ubiquitousItemContainerDisplayName(URLResourceValues)", { $0.ubiquitousItemContainerDisplayName } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.ubiquitousItemContainerDisplayName(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.ubiquitousItemDownloadRequested(URLResourceValues)", { $0.ubiquitousItemDownloadRequested } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.ubiquitousItemDownloadRequested(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.ubiquitousItemDownloadingError(URLResourceValues)", { $0.ubiquitousItemDownloadingError } as @MainActor @Sendable (URLResourceValues) -> NSError?)
    } else {
        try обработать("Foundation.URLResourceValues.ubiquitousItemDownloadingError(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.ubiquitousItemHasUnresolvedConflicts(URLResourceValues)", { $0.ubiquitousItemHasUnresolvedConflicts } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.ubiquitousItemHasUnresolvedConflicts(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.ubiquitousItemIsDownloading(URLResourceValues)", { $0.ubiquitousItemIsDownloading } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.ubiquitousItemIsDownloading(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.ubiquitousItemIsUploaded(URLResourceValues)", { $0.ubiquitousItemIsUploaded } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.ubiquitousItemIsUploaded(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.ubiquitousItemIsUploading(URLResourceValues)", { $0.ubiquitousItemIsUploading } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.ubiquitousItemIsUploading(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.ubiquitousItemUploadingError(URLResourceValues)", { $0.ubiquitousItemUploadingError } as @MainActor @Sendable (URLResourceValues) -> NSError?)
    } else {
        try обработать("Foundation.URLResourceValues.ubiquitousItemUploadingError(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volume(URLResourceValues)", { $0.volume } as @MainActor @Sendable (URLResourceValues) -> URL?)
    } else {
        try обработать("Foundation.URLResourceValues.volume(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeAvailableCapacity(URLResourceValues)", { $0.volumeAvailableCapacity } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeAvailableCapacity(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeCreationDate(URLResourceValues)", { $0.volumeCreationDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeCreationDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsAutomounted(URLResourceValues)", { $0.volumeIsAutomounted } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsAutomounted(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsBrowsable(URLResourceValues)", { $0.volumeIsBrowsable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsBrowsable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsEjectable(URLResourceValues)", { $0.volumeIsEjectable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsEjectable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsEncrypted(URLResourceValues)", { $0.volumeIsEncrypted } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsEncrypted(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsInternal(URLResourceValues)", { $0.volumeIsInternal } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsInternal(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsJournaling(URLResourceValues)", { $0.volumeIsJournaling } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsJournaling(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsLocal(URLResourceValues)", { $0.volumeIsLocal } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsLocal(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsReadOnly(URLResourceValues)", { $0.volumeIsReadOnly } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsReadOnly(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsRemovable(URLResourceValues)", { $0.volumeIsRemovable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsRemovable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeIsRootFileSystem(URLResourceValues)", { $0.volumeIsRootFileSystem } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeIsRootFileSystem(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeLocalizedFormatDescription(URLResourceValues)", { $0.volumeLocalizedFormatDescription } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeLocalizedFormatDescription(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeLocalizedName(URLResourceValues)", { $0.volumeLocalizedName } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeLocalizedName(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeMaximumFileSize(URLResourceValues)", { $0.volumeMaximumFileSize } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeMaximumFileSize(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeName(URLResourceValues)", { $0.volumeName } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeName(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeResourceCount(URLResourceValues)", { $0.volumeResourceCount } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeResourceCount(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsAdvisoryFileLocking(URLResourceValues)", { $0.volumeSupportsAdvisoryFileLocking } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsAdvisoryFileLocking(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsCasePreservedNames(URLResourceValues)", { $0.volumeSupportsCasePreservedNames } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsCasePreservedNames(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsCaseSensitiveNames(URLResourceValues)", { $0.volumeSupportsCaseSensitiveNames } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsCaseSensitiveNames(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsCompression(URLResourceValues)", { $0.volumeSupportsCompression } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsCompression(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsExtendedSecurity(URLResourceValues)", { $0.volumeSupportsExtendedSecurity } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsExtendedSecurity(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsHardLinks(URLResourceValues)", { $0.volumeSupportsHardLinks } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsHardLinks(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsJournaling(URLResourceValues)", { $0.volumeSupportsJournaling } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsJournaling(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsPersistentIDs(URLResourceValues)", { $0.volumeSupportsPersistentIDs } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsPersistentIDs(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsRenaming(URLResourceValues)", { $0.volumeSupportsRenaming } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsRenaming(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsRootDirectoryDates(URLResourceValues)", { $0.volumeSupportsRootDirectoryDates } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsRootDirectoryDates(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsSparseFiles(URLResourceValues)", { $0.volumeSupportsSparseFiles } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsSparseFiles(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsSymbolicLinks(URLResourceValues)", { $0.volumeSupportsSymbolicLinks } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsSymbolicLinks(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsVolumeSizes(URLResourceValues)", { $0.volumeSupportsVolumeSizes } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsVolumeSizes(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeSupportsZeroRuns(URLResourceValues)", { $0.volumeSupportsZeroRuns } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeSupportsZeroRuns(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeTotalCapacity(URLResourceValues)", { $0.volumeTotalCapacity } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeTotalCapacity(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeURLForRemounting(URLResourceValues)", { $0.volumeURLForRemounting } as @MainActor @Sendable (URLResourceValues) -> URL?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeURLForRemounting(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeUUIDString(URLResourceValues)", { $0.volumeUUIDString } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeUUIDString(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.contentAccessDate(URLResourceValues,Date?) set", { $0.contentAccessDate = $1 } as @MainActor @Sendable (inout URLResourceValues, Date?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.contentAccessDate(URLResourceValues,Date?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.contentAccessDate(URLResourceValues)", { $0.contentAccessDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.contentAccessDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.contentModificationDate(URLResourceValues,Date?) set", { $0.contentModificationDate = $1 } as @MainActor @Sendable (inout URLResourceValues, Date?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.contentModificationDate(URLResourceValues,Date?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.contentModificationDate(URLResourceValues)", { $0.contentModificationDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.contentModificationDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.creationDate(URLResourceValues,Date?) set", { $0.creationDate = $1 } as @MainActor @Sendable (inout URLResourceValues, Date?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.creationDate(URLResourceValues,Date?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.creationDate(URLResourceValues)", { $0.creationDate } as @MainActor @Sendable (URLResourceValues) -> Date?)
    } else {
        try обработать("Foundation.URLResourceValues.creationDate(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.hasHiddenExtension(URLResourceValues,Bool?) set", { $0.hasHiddenExtension = $1 } as @MainActor @Sendable (inout URLResourceValues, Bool?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.hasHiddenExtension(URLResourceValues,Bool?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.hasHiddenExtension(URLResourceValues)", { $0.hasHiddenExtension } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.hasHiddenExtension(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.isExcludedFromBackup(URLResourceValues,Bool?) set", { $0.isExcludedFromBackup = $1 } as @MainActor @Sendable (inout URLResourceValues, Bool?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.isExcludedFromBackup(URLResourceValues,Bool?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isExcludedFromBackup(URLResourceValues)", { $0.isExcludedFromBackup } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isExcludedFromBackup(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.isHidden(URLResourceValues,Bool?) set", { $0.isHidden = $1 } as @MainActor @Sendable (inout URLResourceValues, Bool?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.isHidden(URLResourceValues,Bool?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isHidden(URLResourceValues)", { $0.isHidden } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isHidden(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.isPackage(URLResourceValues,Bool?) set", { $0.isPackage = $1 } as @MainActor @Sendable (inout URLResourceValues, Bool?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.isPackage(URLResourceValues,Bool?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isPackage(URLResourceValues)", { $0.isPackage } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isPackage(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.isUserImmutable(URLResourceValues,Bool?) set", { $0.isUserImmutable = $1 } as @MainActor @Sendable (inout URLResourceValues, Bool?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.isUserImmutable(URLResourceValues,Bool?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isUserImmutable(URLResourceValues)", { $0.isUserImmutable } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isUserImmutable(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.labelNumber(URLResourceValues,Int?) set", { $0.labelNumber = $1 } as @MainActor @Sendable (inout URLResourceValues, Int?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.labelNumber(URLResourceValues,Int?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.labelNumber(URLResourceValues)", { $0.labelNumber } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.labelNumber(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.name(URLResourceValues,String?) set", { $0.name = $1 } as @MainActor @Sendable (inout URLResourceValues, String?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.name(URLResourceValues,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.name(URLResourceValues)", { $0.name } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.name(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URLResourceValues.volumeName(URLResourceValues,String?) set", { $0.volumeName = $1 } as @MainActor @Sendable (inout URLResourceValues, String?) -> Void)
    } else {
        try обработать("Foundation.URLResourceValues.volumeName(URLResourceValues,String?) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.volumeName(URLResourceValues)", { $0.volumeName } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.volumeName(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Set.fromArray([URLResourceKey])", { Set($0) } as @Sendable ([URLResourceKey]) -> Set<URLResourceKey>)
    } else {
        try обработать("FUMA.Set.fromArray([URLResourceKey])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Set.fromArray([URLResourceKey])", { Set($0) } as @Sendable ([URLResourceKey]) -> Set<URLResourceKey>)
    } else {
        try обработать("FUMA.Set.fromArray([URLResourceKey])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Set.fromArray([URLResourceKey])", { Set($0) } as @Sendable ([URLResourceKey]) -> Set<URLResourceKey>)
    } else {
        try обработать("FUMA.Set.fromArray([URLResourceKey])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Set.fromArray([URLResourceKey])", { Set($0) } as @Sendable ([URLResourceKey]) -> Set<URLResourceKey>)
    } else {
        try обработать("FUMA.Set.fromArray([URLResourceKey])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(filePath:String,directoryHint:URL.DirectoryHint,relativeTo:URL?)", { URL(filePath: $0, directoryHint: $1, relativeTo: $2) } as @Sendable (String, URL.DirectoryHint, URL?) -> URL)
    } else {
        try обработать("Foundation.URL.init(filePath:String,directoryHint:URL.DirectoryHint,relativeTo:URL?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.checkResourceIsReachable(URL) throws", { try $0.checkResourceIsReachable() } as @Sendable (URL) throws -> Bool)
    } else {
        try обработать("Foundation.URL.checkResourceIsReachable(URL) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.resourceValues(URL,Set<URLResourceKey>) throws", { try $0.resourceValues(forKeys: $1) } as @MainActor @Sendable (URL, Set<URLResourceKey>) throws -> URLResourceValues)
    } else {
        try обработать("Foundation.URL.resourceValues(URL,Set<URLResourceKey>) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isDirectory(URLResourceValues)", { $0.isDirectory } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isDirectory(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isRegularFile(URLResourceValues)", { $0.isRegularFile } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isRegularFile(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isSymbolicLink(URLResourceValues)", { $0.isSymbolicLink } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isSymbolicLink(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.fileSize(URLResourceValues)", { $0.fileSize } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.fileSize(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.name(URLResourceValues)", { $0.name } as @MainActor @Sendable (URLResourceValues) -> String?)
    } else {
        try обработать("Foundation.URLResourceValues.name(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.URL.removeCachedResourceValue(URL,URLResourceKey) mutating", { $0.removeCachedResourceValue(forKey: $1) } as @Sendable (inout URL, URLResourceKey) -> Void)
    } else {
        try обработать("Foundation.URL.removeCachedResourceValue(URL,URLResourceKey) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.resourceValues(URL,Set<URLResourceKey>) throws", { try $0.resourceValues(forKeys: $1) } as @MainActor @Sendable (URL, Set<URLResourceKey>) throws -> URLResourceValues)
    } else {
        try обработать("Foundation.URL.resourceValues(URL,Set<URLResourceKey>) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isDirectory(URLResourceValues)", { $0.isDirectory } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isDirectory(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
