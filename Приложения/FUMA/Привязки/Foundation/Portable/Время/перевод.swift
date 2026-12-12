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
            if Swift.type(of: значение as Any) is any СостояниеВладенияAPI.Type, let владелец = значение as? any СостояниеВладенияAPI {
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
                if Swift.type(of: вход as Any) is any СостояниеВладенияAPI.Type, let владелец = вход as? any СостояниеВладенияAPI, владелец.передано,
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
        try выполнить(&память, "Foundation.DateInterval.init(start:Date,end:Date)", { guard $0 <= $1 && $1.timeIntervalSince($0).isFinite else { throw NSError(domain: "FUMA.DateInterval", code: 1) }; return DateInterval(start: $0, end: $1) } as @Sendable (Date, Date) throws -> DateInterval)
    } else {
        try обработать("Foundation.DateInterval.init(start:Date,end:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.DateInterval.init(start:Date,duration:TimeInterval)", { guard $1.isFinite && $1 >= 0 && ($0.timeIntervalSinceReferenceDate + $1).isFinite else { throw NSError(domain: "FUMA.DateInterval", code: 1) }; return DateInterval(start: $0, duration: $1) } as @Sendable (Date, TimeInterval) throws -> DateInterval)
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
        try выполнитьИзменение(&память, "Foundation.DateInterval.end(DateInterval,Date) set", { guard $0.duration >= 0 && $0.end.timeIntervalSinceReferenceDate.isFinite && $0.start <= $1 && $1.timeIntervalSince($0.start).isFinite else { throw NSError(domain: "FUMA.DateInterval", code: 1) }; $0.end = $1 } as @Sendable (inout DateInterval, Date) throws -> Void)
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
        try выполнитьИзменение(&память, "Foundation.DateInterval.duration(DateInterval,TimeInterval) set", { guard $0.duration >= 0 && $0.end.timeIntervalSinceReferenceDate.isFinite && $1.isFinite && $1 >= 0 && ($0.start.timeIntervalSinceReferenceDate + $1).isFinite else { throw NSError(domain: "FUMA.DateInterval", code: 1) }; $0.duration = $1 } as @Sendable (inout DateInterval, TimeInterval) throws -> Void)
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
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.day()", { Date.ComponentsFormatStyle.Field.day } as @Sendable () -> Date.ComponentsFormatStyle.Field)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.day()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.hour()", { Date.ComponentsFormatStyle.Field.hour } as @Sendable () -> Date.ComponentsFormatStyle.Field)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.hour()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.minute()", { Date.ComponentsFormatStyle.Field.minute } as @Sendable () -> Date.ComponentsFormatStyle.Field)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.minute()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.month()", { Date.ComponentsFormatStyle.Field.month } as @Sendable () -> Date.ComponentsFormatStyle.Field)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.month()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.second()", { Date.ComponentsFormatStyle.Field.second } as @Sendable () -> Date.ComponentsFormatStyle.Field)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.second()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.week()", { Date.ComponentsFormatStyle.Field.week } as @Sendable () -> Date.ComponentsFormatStyle.Field)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.week()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.year()", { Date.ComponentsFormatStyle.Field.year } as @Sendable () -> Date.ComponentsFormatStyle.Field)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.year()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.==(Date.ComponentsFormatStyle.Field,Date.ComponentsFormatStyle.Field)", { $0 == $1 } as @Sendable (Date.ComponentsFormatStyle.Field, Date.ComponentsFormatStyle.Field) -> Bool)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.==(Date.ComponentsFormatStyle.Field,Date.ComponentsFormatStyle.Field)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.!=(Date.ComponentsFormatStyle.Field,Date.ComponentsFormatStyle.Field)", { $0 != $1 } as @Sendable (Date.ComponentsFormatStyle.Field, Date.ComponentsFormatStyle.Field) -> Bool)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.!=(Date.ComponentsFormatStyle.Field,Date.ComponentsFormatStyle.Field)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.Field.hashValue(Date.ComponentsFormatStyle.Field)", { $0.hashValue } as @Sendable (Date.ComponentsFormatStyle.Field) -> Int)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.Field.hashValue(Date.ComponentsFormatStyle.Field)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.CyclicYear.abbreviated()", { Date.FormatStyle.Symbol.CyclicYear.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.CyclicYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.CyclicYear.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.CyclicYear.narrow()", { Date.FormatStyle.Symbol.CyclicYear.narrow } as @Sendable () -> Date.FormatStyle.Symbol.CyclicYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.CyclicYear.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.CyclicYear.omitted()", { Date.FormatStyle.Symbol.CyclicYear.omitted } as @Sendable () -> Date.FormatStyle.Symbol.CyclicYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.CyclicYear.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.CyclicYear.wide()", { Date.FormatStyle.Symbol.CyclicYear.wide } as @Sendable () -> Date.FormatStyle.Symbol.CyclicYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.CyclicYear.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.CyclicYear.==(Date.FormatStyle.Symbol.CyclicYear,Date.FormatStyle.Symbol.CyclicYear)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.CyclicYear, Date.FormatStyle.Symbol.CyclicYear) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.CyclicYear.==(Date.FormatStyle.Symbol.CyclicYear,Date.FormatStyle.Symbol.CyclicYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.CyclicYear.!=(Date.FormatStyle.Symbol.CyclicYear,Date.FormatStyle.Symbol.CyclicYear)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.CyclicYear, Date.FormatStyle.Symbol.CyclicYear) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.CyclicYear.!=(Date.FormatStyle.Symbol.CyclicYear,Date.FormatStyle.Symbol.CyclicYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.CyclicYear.hashValue(Date.FormatStyle.Symbol.CyclicYear)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.CyclicYear) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.CyclicYear.hashValue(Date.FormatStyle.Symbol.CyclicYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Day.defaultDigits()", { Date.FormatStyle.Symbol.Day.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.Day)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Day.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Day.omitted()", { Date.FormatStyle.Symbol.Day.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Day)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Day.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Day.ordinalOfDayInMonth()", { Date.FormatStyle.Symbol.Day.ordinalOfDayInMonth } as @Sendable () -> Date.FormatStyle.Symbol.Day)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Day.ordinalOfDayInMonth()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Day.twoDigits()", { Date.FormatStyle.Symbol.Day.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.Day)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Day.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Day.==(Date.FormatStyle.Symbol.Day,Date.FormatStyle.Symbol.Day)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Day, Date.FormatStyle.Symbol.Day) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Day.==(Date.FormatStyle.Symbol.Day,Date.FormatStyle.Symbol.Day)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Day.!=(Date.FormatStyle.Symbol.Day,Date.FormatStyle.Symbol.Day)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Day, Date.FormatStyle.Symbol.Day) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Day.!=(Date.FormatStyle.Symbol.Day,Date.FormatStyle.Symbol.Day)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Day.hashValue(Date.FormatStyle.Symbol.Day)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Day) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Day.hashValue(Date.FormatStyle.Symbol.Day)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayOfYear.defaultDigits()", { Date.FormatStyle.Symbol.DayOfYear.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.DayOfYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayOfYear.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayOfYear.omitted()", { Date.FormatStyle.Symbol.DayOfYear.omitted } as @Sendable () -> Date.FormatStyle.Symbol.DayOfYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayOfYear.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayOfYear.threeDigits()", { Date.FormatStyle.Symbol.DayOfYear.threeDigits } as @Sendable () -> Date.FormatStyle.Symbol.DayOfYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayOfYear.threeDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayOfYear.twoDigits()", { Date.FormatStyle.Symbol.DayOfYear.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.DayOfYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayOfYear.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayOfYear.==(Date.FormatStyle.Symbol.DayOfYear,Date.FormatStyle.Symbol.DayOfYear)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.DayOfYear, Date.FormatStyle.Symbol.DayOfYear) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayOfYear.==(Date.FormatStyle.Symbol.DayOfYear,Date.FormatStyle.Symbol.DayOfYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayOfYear.!=(Date.FormatStyle.Symbol.DayOfYear,Date.FormatStyle.Symbol.DayOfYear)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.DayOfYear, Date.FormatStyle.Symbol.DayOfYear) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayOfYear.!=(Date.FormatStyle.Symbol.DayOfYear,Date.FormatStyle.Symbol.DayOfYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayOfYear.hashValue(Date.FormatStyle.Symbol.DayOfYear)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.DayOfYear) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayOfYear.hashValue(Date.FormatStyle.Symbol.DayOfYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.omitted()", { Date.FormatStyle.Symbol.DayPeriod.omitted } as @Sendable () -> Date.FormatStyle.Symbol.DayPeriod)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.==(Date.FormatStyle.Symbol.DayPeriod,Date.FormatStyle.Symbol.DayPeriod)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.DayPeriod, Date.FormatStyle.Symbol.DayPeriod) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.==(Date.FormatStyle.Symbol.DayPeriod,Date.FormatStyle.Symbol.DayPeriod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.!=(Date.FormatStyle.Symbol.DayPeriod,Date.FormatStyle.Symbol.DayPeriod)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.DayPeriod, Date.FormatStyle.Symbol.DayPeriod) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.!=(Date.FormatStyle.Symbol.DayPeriod,Date.FormatStyle.Symbol.DayPeriod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.hashValue(Date.FormatStyle.Symbol.DayPeriod)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.DayPeriod) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.hashValue(Date.FormatStyle.Symbol.DayPeriod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.abbreviated()", { Date.FormatStyle.Symbol.DayPeriod.Width.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.DayPeriod.Width)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.narrow()", { Date.FormatStyle.Symbol.DayPeriod.Width.narrow } as @Sendable () -> Date.FormatStyle.Symbol.DayPeriod.Width)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.wide()", { Date.FormatStyle.Symbol.DayPeriod.Width.wide } as @Sendable () -> Date.FormatStyle.Symbol.DayPeriod.Width)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.==(Date.FormatStyle.Symbol.DayPeriod.Width,Date.FormatStyle.Symbol.DayPeriod.Width)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.DayPeriod.Width, Date.FormatStyle.Symbol.DayPeriod.Width) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.==(Date.FormatStyle.Symbol.DayPeriod.Width,Date.FormatStyle.Symbol.DayPeriod.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.!=(Date.FormatStyle.Symbol.DayPeriod.Width,Date.FormatStyle.Symbol.DayPeriod.Width)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.DayPeriod.Width, Date.FormatStyle.Symbol.DayPeriod.Width) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.!=(Date.FormatStyle.Symbol.DayPeriod.Width,Date.FormatStyle.Symbol.DayPeriod.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.hashValue(Date.FormatStyle.Symbol.DayPeriod.Width)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.DayPeriod.Width) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.Width.hashValue(Date.FormatStyle.Symbol.DayPeriod.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Era.abbreviated()", { Date.FormatStyle.Symbol.Era.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.Era)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Era.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Era.narrow()", { Date.FormatStyle.Symbol.Era.narrow } as @Sendable () -> Date.FormatStyle.Symbol.Era)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Era.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Era.omitted()", { Date.FormatStyle.Symbol.Era.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Era)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Era.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Era.wide()", { Date.FormatStyle.Symbol.Era.wide } as @Sendable () -> Date.FormatStyle.Symbol.Era)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Era.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Era.==(Date.FormatStyle.Symbol.Era,Date.FormatStyle.Symbol.Era)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Era, Date.FormatStyle.Symbol.Era) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Era.==(Date.FormatStyle.Symbol.Era,Date.FormatStyle.Symbol.Era)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Era.!=(Date.FormatStyle.Symbol.Era,Date.FormatStyle.Symbol.Era)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Era, Date.FormatStyle.Symbol.Era) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Era.!=(Date.FormatStyle.Symbol.Era,Date.FormatStyle.Symbol.Era)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Era.hashValue(Date.FormatStyle.Symbol.Era)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Era) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Era.hashValue(Date.FormatStyle.Symbol.Era)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.omitted()", { Date.FormatStyle.Symbol.Hour.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Hour)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.==(Date.FormatStyle.Symbol.Hour,Date.FormatStyle.Symbol.Hour)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Hour, Date.FormatStyle.Symbol.Hour) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.==(Date.FormatStyle.Symbol.Hour,Date.FormatStyle.Symbol.Hour)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.!=(Date.FormatStyle.Symbol.Hour,Date.FormatStyle.Symbol.Hour)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Hour, Date.FormatStyle.Symbol.Hour) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.!=(Date.FormatStyle.Symbol.Hour,Date.FormatStyle.Symbol.Hour)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.hashValue(Date.FormatStyle.Symbol.Hour)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Hour) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.hashValue(Date.FormatStyle.Symbol.Hour)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.abbreviated()", { Date.FormatStyle.Symbol.Hour.AMPMStyle.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.Hour.AMPMStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.narrow()", { Date.FormatStyle.Symbol.Hour.AMPMStyle.narrow } as @Sendable () -> Date.FormatStyle.Symbol.Hour.AMPMStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.omitted()", { Date.FormatStyle.Symbol.Hour.AMPMStyle.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Hour.AMPMStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.wide()", { Date.FormatStyle.Symbol.Hour.AMPMStyle.wide } as @Sendable () -> Date.FormatStyle.Symbol.Hour.AMPMStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.==(Date.FormatStyle.Symbol.Hour.AMPMStyle,Date.FormatStyle.Symbol.Hour.AMPMStyle)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Hour.AMPMStyle, Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.==(Date.FormatStyle.Symbol.Hour.AMPMStyle,Date.FormatStyle.Symbol.Hour.AMPMStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.!=(Date.FormatStyle.Symbol.Hour.AMPMStyle,Date.FormatStyle.Symbol.Hour.AMPMStyle)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Hour.AMPMStyle, Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.!=(Date.FormatStyle.Symbol.Hour.AMPMStyle,Date.FormatStyle.Symbol.Hour.AMPMStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.hashValue(Date.FormatStyle.Symbol.Hour.AMPMStyle)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.AMPMStyle.hashValue(Date.FormatStyle.Symbol.Hour.AMPMStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Minute.defaultDigits()", { Date.FormatStyle.Symbol.Minute.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.Minute)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Minute.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Minute.omitted()", { Date.FormatStyle.Symbol.Minute.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Minute)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Minute.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Minute.twoDigits()", { Date.FormatStyle.Symbol.Minute.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.Minute)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Minute.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Minute.==(Date.FormatStyle.Symbol.Minute,Date.FormatStyle.Symbol.Minute)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Minute, Date.FormatStyle.Symbol.Minute) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Minute.==(Date.FormatStyle.Symbol.Minute,Date.FormatStyle.Symbol.Minute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Minute.!=(Date.FormatStyle.Symbol.Minute,Date.FormatStyle.Symbol.Minute)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Minute, Date.FormatStyle.Symbol.Minute) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Minute.!=(Date.FormatStyle.Symbol.Minute,Date.FormatStyle.Symbol.Minute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Minute.hashValue(Date.FormatStyle.Symbol.Minute)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Minute) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Minute.hashValue(Date.FormatStyle.Symbol.Minute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.abbreviated()", { Date.FormatStyle.Symbol.Month.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.Month)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.defaultDigits()", { Date.FormatStyle.Symbol.Month.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.Month)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.narrow()", { Date.FormatStyle.Symbol.Month.narrow } as @Sendable () -> Date.FormatStyle.Symbol.Month)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.omitted()", { Date.FormatStyle.Symbol.Month.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Month)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.twoDigits()", { Date.FormatStyle.Symbol.Month.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.Month)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.wide()", { Date.FormatStyle.Symbol.Month.wide } as @Sendable () -> Date.FormatStyle.Symbol.Month)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.==(Date.FormatStyle.Symbol.Month,Date.FormatStyle.Symbol.Month)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Month, Date.FormatStyle.Symbol.Month) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.==(Date.FormatStyle.Symbol.Month,Date.FormatStyle.Symbol.Month)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.!=(Date.FormatStyle.Symbol.Month,Date.FormatStyle.Symbol.Month)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Month, Date.FormatStyle.Symbol.Month) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.!=(Date.FormatStyle.Symbol.Month,Date.FormatStyle.Symbol.Month)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.hashValue(Date.FormatStyle.Symbol.Month)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Month) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.hashValue(Date.FormatStyle.Symbol.Month)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.abbreviated()", { Date.FormatStyle.Symbol.Quarter.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.Quarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.narrow()", { Date.FormatStyle.Symbol.Quarter.narrow } as @Sendable () -> Date.FormatStyle.Symbol.Quarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.omitted()", { Date.FormatStyle.Symbol.Quarter.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Quarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.oneDigit()", { Date.FormatStyle.Symbol.Quarter.oneDigit } as @Sendable () -> Date.FormatStyle.Symbol.Quarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.oneDigit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.twoDigits()", { Date.FormatStyle.Symbol.Quarter.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.Quarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.wide()", { Date.FormatStyle.Symbol.Quarter.wide } as @Sendable () -> Date.FormatStyle.Symbol.Quarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.==(Date.FormatStyle.Symbol.Quarter,Date.FormatStyle.Symbol.Quarter)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Quarter, Date.FormatStyle.Symbol.Quarter) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.==(Date.FormatStyle.Symbol.Quarter,Date.FormatStyle.Symbol.Quarter)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.!=(Date.FormatStyle.Symbol.Quarter,Date.FormatStyle.Symbol.Quarter)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Quarter, Date.FormatStyle.Symbol.Quarter) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.!=(Date.FormatStyle.Symbol.Quarter,Date.FormatStyle.Symbol.Quarter)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Quarter.hashValue(Date.FormatStyle.Symbol.Quarter)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Quarter) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Quarter.hashValue(Date.FormatStyle.Symbol.Quarter)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Second.defaultDigits()", { Date.FormatStyle.Symbol.Second.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.Second)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Second.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Second.omitted()", { Date.FormatStyle.Symbol.Second.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Second)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Second.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Second.twoDigits()", { Date.FormatStyle.Symbol.Second.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.Second)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Second.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Second.==(Date.FormatStyle.Symbol.Second,Date.FormatStyle.Symbol.Second)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Second, Date.FormatStyle.Symbol.Second) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Second.==(Date.FormatStyle.Symbol.Second,Date.FormatStyle.Symbol.Second)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Second.!=(Date.FormatStyle.Symbol.Second,Date.FormatStyle.Symbol.Second)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Second, Date.FormatStyle.Symbol.Second) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Second.!=(Date.FormatStyle.Symbol.Second,Date.FormatStyle.Symbol.Second)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Second.hashValue(Date.FormatStyle.Symbol.Second)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Second) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Second.hashValue(Date.FormatStyle.Symbol.Second)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.SecondFraction.omitted()", { Date.FormatStyle.Symbol.SecondFraction.omitted } as @Sendable () -> Date.FormatStyle.Symbol.SecondFraction)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.SecondFraction.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.SecondFraction.==(Date.FormatStyle.Symbol.SecondFraction,Date.FormatStyle.Symbol.SecondFraction)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.SecondFraction, Date.FormatStyle.Symbol.SecondFraction) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.SecondFraction.==(Date.FormatStyle.Symbol.SecondFraction,Date.FormatStyle.Symbol.SecondFraction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.SecondFraction.!=(Date.FormatStyle.Symbol.SecondFraction,Date.FormatStyle.Symbol.SecondFraction)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.SecondFraction, Date.FormatStyle.Symbol.SecondFraction) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.SecondFraction.!=(Date.FormatStyle.Symbol.SecondFraction,Date.FormatStyle.Symbol.SecondFraction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.SecondFraction.hashValue(Date.FormatStyle.Symbol.SecondFraction)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.SecondFraction) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.SecondFraction.hashValue(Date.FormatStyle.Symbol.SecondFraction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneMonth.abbreviated()", { Date.FormatStyle.Symbol.StandaloneMonth.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneMonth)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneMonth.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneMonth.defaultDigits()", { Date.FormatStyle.Symbol.StandaloneMonth.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneMonth)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneMonth.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneMonth.narrow()", { Date.FormatStyle.Symbol.StandaloneMonth.narrow } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneMonth)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneMonth.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneMonth.twoDigits()", { Date.FormatStyle.Symbol.StandaloneMonth.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneMonth)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneMonth.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneMonth.wide()", { Date.FormatStyle.Symbol.StandaloneMonth.wide } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneMonth)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneMonth.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneMonth.==(Date.FormatStyle.Symbol.StandaloneMonth,Date.FormatStyle.Symbol.StandaloneMonth)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.StandaloneMonth, Date.FormatStyle.Symbol.StandaloneMonth) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneMonth.==(Date.FormatStyle.Symbol.StandaloneMonth,Date.FormatStyle.Symbol.StandaloneMonth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneMonth.!=(Date.FormatStyle.Symbol.StandaloneMonth,Date.FormatStyle.Symbol.StandaloneMonth)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.StandaloneMonth, Date.FormatStyle.Symbol.StandaloneMonth) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneMonth.!=(Date.FormatStyle.Symbol.StandaloneMonth,Date.FormatStyle.Symbol.StandaloneMonth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneMonth.hashValue(Date.FormatStyle.Symbol.StandaloneMonth)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.StandaloneMonth) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneMonth.hashValue(Date.FormatStyle.Symbol.StandaloneMonth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.abbreviated()", { Date.FormatStyle.Symbol.StandaloneQuarter.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneQuarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.narrow()", { Date.FormatStyle.Symbol.StandaloneQuarter.narrow } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneQuarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.oneDigit()", { Date.FormatStyle.Symbol.StandaloneQuarter.oneDigit } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneQuarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.oneDigit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.twoDigits()", { Date.FormatStyle.Symbol.StandaloneQuarter.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneQuarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.wide()", { Date.FormatStyle.Symbol.StandaloneQuarter.wide } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneQuarter)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.==(Date.FormatStyle.Symbol.StandaloneQuarter,Date.FormatStyle.Symbol.StandaloneQuarter)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.StandaloneQuarter, Date.FormatStyle.Symbol.StandaloneQuarter) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.==(Date.FormatStyle.Symbol.StandaloneQuarter,Date.FormatStyle.Symbol.StandaloneQuarter)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.!=(Date.FormatStyle.Symbol.StandaloneQuarter,Date.FormatStyle.Symbol.StandaloneQuarter)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.StandaloneQuarter, Date.FormatStyle.Symbol.StandaloneQuarter) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.!=(Date.FormatStyle.Symbol.StandaloneQuarter,Date.FormatStyle.Symbol.StandaloneQuarter)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.hashValue(Date.FormatStyle.Symbol.StandaloneQuarter)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.StandaloneQuarter) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneQuarter.hashValue(Date.FormatStyle.Symbol.StandaloneQuarter)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.abbreviated()", { Date.FormatStyle.Symbol.StandaloneWeekday.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneWeekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.narrow()", { Date.FormatStyle.Symbol.StandaloneWeekday.narrow } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneWeekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.oneDigit()", { Date.FormatStyle.Symbol.StandaloneWeekday.oneDigit } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneWeekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.oneDigit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.short()", { Date.FormatStyle.Symbol.StandaloneWeekday.short } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneWeekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.short()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.wide()", { Date.FormatStyle.Symbol.StandaloneWeekday.wide } as @Sendable () -> Date.FormatStyle.Symbol.StandaloneWeekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.==(Date.FormatStyle.Symbol.StandaloneWeekday,Date.FormatStyle.Symbol.StandaloneWeekday)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.StandaloneWeekday, Date.FormatStyle.Symbol.StandaloneWeekday) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.==(Date.FormatStyle.Symbol.StandaloneWeekday,Date.FormatStyle.Symbol.StandaloneWeekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.!=(Date.FormatStyle.Symbol.StandaloneWeekday,Date.FormatStyle.Symbol.StandaloneWeekday)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.StandaloneWeekday, Date.FormatStyle.Symbol.StandaloneWeekday) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.!=(Date.FormatStyle.Symbol.StandaloneWeekday,Date.FormatStyle.Symbol.StandaloneWeekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.hashValue(Date.FormatStyle.Symbol.StandaloneWeekday)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.StandaloneWeekday) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.StandaloneWeekday.hashValue(Date.FormatStyle.Symbol.StandaloneWeekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.exemplarLocation()", { Date.FormatStyle.Symbol.TimeZone.exemplarLocation } as @Sendable () -> Date.FormatStyle.Symbol.TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.exemplarLocation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.genericLocation()", { Date.FormatStyle.Symbol.TimeZone.genericLocation } as @Sendable () -> Date.FormatStyle.Symbol.TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.genericLocation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.omitted()", { Date.FormatStyle.Symbol.TimeZone.omitted } as @Sendable () -> Date.FormatStyle.Symbol.TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.==(Date.FormatStyle.Symbol.TimeZone,Date.FormatStyle.Symbol.TimeZone)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.TimeZone, Date.FormatStyle.Symbol.TimeZone) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.==(Date.FormatStyle.Symbol.TimeZone,Date.FormatStyle.Symbol.TimeZone)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.!=(Date.FormatStyle.Symbol.TimeZone,Date.FormatStyle.Symbol.TimeZone)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.TimeZone, Date.FormatStyle.Symbol.TimeZone) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.!=(Date.FormatStyle.Symbol.TimeZone,Date.FormatStyle.Symbol.TimeZone)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.hashValue(Date.FormatStyle.Symbol.TimeZone)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.TimeZone) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.hashValue(Date.FormatStyle.Symbol.TimeZone)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.Width.long()", { Date.FormatStyle.Symbol.TimeZone.Width.long } as @Sendable () -> Date.FormatStyle.Symbol.TimeZone.Width)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.Width.long()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.Width.short()", { Date.FormatStyle.Symbol.TimeZone.Width.short } as @Sendable () -> Date.FormatStyle.Symbol.TimeZone.Width)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.Width.short()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.Width.==(Date.FormatStyle.Symbol.TimeZone.Width,Date.FormatStyle.Symbol.TimeZone.Width)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.TimeZone.Width, Date.FormatStyle.Symbol.TimeZone.Width) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.Width.==(Date.FormatStyle.Symbol.TimeZone.Width,Date.FormatStyle.Symbol.TimeZone.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.Width.!=(Date.FormatStyle.Symbol.TimeZone.Width,Date.FormatStyle.Symbol.TimeZone.Width)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.TimeZone.Width, Date.FormatStyle.Symbol.TimeZone.Width) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.Width.!=(Date.FormatStyle.Symbol.TimeZone.Width,Date.FormatStyle.Symbol.TimeZone.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.Width.hashValue(Date.FormatStyle.Symbol.TimeZone.Width)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.TimeZone.Width) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.Width.hashValue(Date.FormatStyle.Symbol.TimeZone.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.twelveHour()", { Date.FormatStyle.Symbol.VerbatimHour.Clock.twelveHour } as @Sendable () -> Date.FormatStyle.Symbol.VerbatimHour.Clock)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.twelveHour()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.twentyFourHour()", { Date.FormatStyle.Symbol.VerbatimHour.Clock.twentyFourHour } as @Sendable () -> Date.FormatStyle.Symbol.VerbatimHour.Clock)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.twentyFourHour()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.==(Date.FormatStyle.Symbol.VerbatimHour.Clock,Date.FormatStyle.Symbol.VerbatimHour.Clock)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour.Clock, Date.FormatStyle.Symbol.VerbatimHour.Clock) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.==(Date.FormatStyle.Symbol.VerbatimHour.Clock,Date.FormatStyle.Symbol.VerbatimHour.Clock)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.!=(Date.FormatStyle.Symbol.VerbatimHour.Clock,Date.FormatStyle.Symbol.VerbatimHour.Clock)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour.Clock, Date.FormatStyle.Symbol.VerbatimHour.Clock) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.!=(Date.FormatStyle.Symbol.VerbatimHour.Clock,Date.FormatStyle.Symbol.VerbatimHour.Clock)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.hashValue(Date.FormatStyle.Symbol.VerbatimHour.Clock)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour.Clock) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.Clock.hashValue(Date.FormatStyle.Symbol.VerbatimHour.Clock)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.oneBased()", { Date.FormatStyle.Symbol.VerbatimHour.HourCycle.oneBased } as @Sendable () -> Date.FormatStyle.Symbol.VerbatimHour.HourCycle)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.oneBased()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.zeroBased()", { Date.FormatStyle.Symbol.VerbatimHour.HourCycle.zeroBased } as @Sendable () -> Date.FormatStyle.Symbol.VerbatimHour.HourCycle)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.zeroBased()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.==(Date.FormatStyle.Symbol.VerbatimHour.HourCycle,Date.FormatStyle.Symbol.VerbatimHour.HourCycle)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour.HourCycle, Date.FormatStyle.Symbol.VerbatimHour.HourCycle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.==(Date.FormatStyle.Symbol.VerbatimHour.HourCycle,Date.FormatStyle.Symbol.VerbatimHour.HourCycle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.!=(Date.FormatStyle.Symbol.VerbatimHour.HourCycle,Date.FormatStyle.Symbol.VerbatimHour.HourCycle)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour.HourCycle, Date.FormatStyle.Symbol.VerbatimHour.HourCycle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.!=(Date.FormatStyle.Symbol.VerbatimHour.HourCycle,Date.FormatStyle.Symbol.VerbatimHour.HourCycle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.hashValue(Date.FormatStyle.Symbol.VerbatimHour.HourCycle)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour.HourCycle) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.HourCycle.hashValue(Date.FormatStyle.Symbol.VerbatimHour.HourCycle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Week.defaultDigits()", { Date.FormatStyle.Symbol.Week.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.Week)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Week.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Week.omitted()", { Date.FormatStyle.Symbol.Week.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Week)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Week.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Week.twoDigits()", { Date.FormatStyle.Symbol.Week.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.Week)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Week.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Week.weekOfMonth()", { Date.FormatStyle.Symbol.Week.weekOfMonth } as @Sendable () -> Date.FormatStyle.Symbol.Week)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Week.weekOfMonth()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Week.==(Date.FormatStyle.Symbol.Week,Date.FormatStyle.Symbol.Week)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Week, Date.FormatStyle.Symbol.Week) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Week.==(Date.FormatStyle.Symbol.Week,Date.FormatStyle.Symbol.Week)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Week.!=(Date.FormatStyle.Symbol.Week,Date.FormatStyle.Symbol.Week)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Week, Date.FormatStyle.Symbol.Week) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Week.!=(Date.FormatStyle.Symbol.Week,Date.FormatStyle.Symbol.Week)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Week.hashValue(Date.FormatStyle.Symbol.Week)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Week) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Week.hashValue(Date.FormatStyle.Symbol.Week)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.abbreviated()", { Date.FormatStyle.Symbol.Weekday.abbreviated } as @Sendable () -> Date.FormatStyle.Symbol.Weekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.narrow()", { Date.FormatStyle.Symbol.Weekday.narrow } as @Sendable () -> Date.FormatStyle.Symbol.Weekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.omitted()", { Date.FormatStyle.Symbol.Weekday.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Weekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.oneDigit()", { Date.FormatStyle.Symbol.Weekday.oneDigit } as @Sendable () -> Date.FormatStyle.Symbol.Weekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.oneDigit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.short()", { Date.FormatStyle.Symbol.Weekday.short } as @Sendable () -> Date.FormatStyle.Symbol.Weekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.short()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.twoDigits()", { Date.FormatStyle.Symbol.Weekday.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.Weekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.wide()", { Date.FormatStyle.Symbol.Weekday.wide } as @Sendable () -> Date.FormatStyle.Symbol.Weekday)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.==(Date.FormatStyle.Symbol.Weekday,Date.FormatStyle.Symbol.Weekday)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Weekday, Date.FormatStyle.Symbol.Weekday) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.==(Date.FormatStyle.Symbol.Weekday,Date.FormatStyle.Symbol.Weekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.!=(Date.FormatStyle.Symbol.Weekday,Date.FormatStyle.Symbol.Weekday)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Weekday, Date.FormatStyle.Symbol.Weekday) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.!=(Date.FormatStyle.Symbol.Weekday,Date.FormatStyle.Symbol.Weekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Weekday.hashValue(Date.FormatStyle.Symbol.Weekday)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Weekday) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Weekday.hashValue(Date.FormatStyle.Symbol.Weekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.defaultDigits()", { Date.FormatStyle.Symbol.Year.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.Year)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.omitted()", { Date.FormatStyle.Symbol.Year.omitted } as @Sendable () -> Date.FormatStyle.Symbol.Year)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.twoDigits()", { Date.FormatStyle.Symbol.Year.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.Year)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.==(Date.FormatStyle.Symbol.Year,Date.FormatStyle.Symbol.Year)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.Year, Date.FormatStyle.Symbol.Year) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.==(Date.FormatStyle.Symbol.Year,Date.FormatStyle.Symbol.Year)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.!=(Date.FormatStyle.Symbol.Year,Date.FormatStyle.Symbol.Year)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Year, Date.FormatStyle.Symbol.Year) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.!=(Date.FormatStyle.Symbol.Year,Date.FormatStyle.Symbol.Year)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.hashValue(Date.FormatStyle.Symbol.Year)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.Year) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.hashValue(Date.FormatStyle.Symbol.Year)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.defaultDigits()", { Date.FormatStyle.Symbol.YearForWeekOfYear.defaultDigits } as @Sendable () -> Date.FormatStyle.Symbol.YearForWeekOfYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.defaultDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.omitted()", { Date.FormatStyle.Symbol.YearForWeekOfYear.omitted } as @Sendable () -> Date.FormatStyle.Symbol.YearForWeekOfYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.omitted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.twoDigits()", { Date.FormatStyle.Symbol.YearForWeekOfYear.twoDigits } as @Sendable () -> Date.FormatStyle.Symbol.YearForWeekOfYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.twoDigits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.==(Date.FormatStyle.Symbol.YearForWeekOfYear,Date.FormatStyle.Symbol.YearForWeekOfYear)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.YearForWeekOfYear, Date.FormatStyle.Symbol.YearForWeekOfYear) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.==(Date.FormatStyle.Symbol.YearForWeekOfYear,Date.FormatStyle.Symbol.YearForWeekOfYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.!=(Date.FormatStyle.Symbol.YearForWeekOfYear,Date.FormatStyle.Symbol.YearForWeekOfYear)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.YearForWeekOfYear, Date.FormatStyle.Symbol.YearForWeekOfYear) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.!=(Date.FormatStyle.Symbol.YearForWeekOfYear,Date.FormatStyle.Symbol.YearForWeekOfYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.hashValue(Date.FormatStyle.Symbol.YearForWeekOfYear)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.YearForWeekOfYear) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.hashValue(Date.FormatStyle.Symbol.YearForWeekOfYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.Presentation.named()", { Date.RelativeFormatStyle.Presentation.named } as @Sendable () -> Date.RelativeFormatStyle.Presentation)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.Presentation.named()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.Presentation.numeric()", { Date.RelativeFormatStyle.Presentation.numeric } as @Sendable () -> Date.RelativeFormatStyle.Presentation)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.Presentation.numeric()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.Presentation.==(Date.RelativeFormatStyle.Presentation,Date.RelativeFormatStyle.Presentation)", { $0 == $1 } as @Sendable (Date.RelativeFormatStyle.Presentation, Date.RelativeFormatStyle.Presentation) -> Bool)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.Presentation.==(Date.RelativeFormatStyle.Presentation,Date.RelativeFormatStyle.Presentation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.Presentation.!=(Date.RelativeFormatStyle.Presentation,Date.RelativeFormatStyle.Presentation)", { $0 != $1 } as @Sendable (Date.RelativeFormatStyle.Presentation, Date.RelativeFormatStyle.Presentation) -> Bool)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.Presentation.!=(Date.RelativeFormatStyle.Presentation,Date.RelativeFormatStyle.Presentation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.Presentation.hashValue(Date.RelativeFormatStyle.Presentation)", { $0.hashValue } as @Sendable (Date.RelativeFormatStyle.Presentation) -> Int)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.Presentation.hashValue(Date.RelativeFormatStyle.Presentation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.UnitsStyle.abbreviated()", { Date.RelativeFormatStyle.UnitsStyle.abbreviated } as @Sendable () -> Date.RelativeFormatStyle.UnitsStyle)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.UnitsStyle.abbreviated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.UnitsStyle.narrow()", { Date.RelativeFormatStyle.UnitsStyle.narrow } as @Sendable () -> Date.RelativeFormatStyle.UnitsStyle)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.UnitsStyle.narrow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.UnitsStyle.spellOut()", { Date.RelativeFormatStyle.UnitsStyle.spellOut } as @Sendable () -> Date.RelativeFormatStyle.UnitsStyle)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.UnitsStyle.spellOut()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.UnitsStyle.wide()", { Date.RelativeFormatStyle.UnitsStyle.wide } as @Sendable () -> Date.RelativeFormatStyle.UnitsStyle)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.UnitsStyle.wide()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.UnitsStyle.==(Date.RelativeFormatStyle.UnitsStyle,Date.RelativeFormatStyle.UnitsStyle)", { $0 == $1 } as @Sendable (Date.RelativeFormatStyle.UnitsStyle, Date.RelativeFormatStyle.UnitsStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.UnitsStyle.==(Date.RelativeFormatStyle.UnitsStyle,Date.RelativeFormatStyle.UnitsStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.UnitsStyle.!=(Date.RelativeFormatStyle.UnitsStyle,Date.RelativeFormatStyle.UnitsStyle)", { $0 != $1 } as @Sendable (Date.RelativeFormatStyle.UnitsStyle, Date.RelativeFormatStyle.UnitsStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.UnitsStyle.!=(Date.RelativeFormatStyle.UnitsStyle,Date.RelativeFormatStyle.UnitsStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.UnitsStyle.hashValue(Date.RelativeFormatStyle.UnitsStyle)", { $0.hashValue } as @Sendable (Date.RelativeFormatStyle.UnitsStyle) -> Int)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.UnitsStyle.hashValue(Date.RelativeFormatStyle.UnitsStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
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
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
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
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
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
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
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
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Day.julianModified(minimumLength:Int)", { Date.FormatStyle.Symbol.Day.julianModified(minimumLength: $0) } as @Sendable (Int) -> Date.FormatStyle.Symbol.Day)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Day.julianModified(minimumLength:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.SecondFraction.fractional(Int)", { Date.FormatStyle.Symbol.SecondFraction.fractional($0) } as @Sendable (Int) -> Date.FormatStyle.Symbol.SecondFraction)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.SecondFraction.fractional(Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.SecondFraction.milliseconds(Int)", { Date.FormatStyle.Symbol.SecondFraction.milliseconds($0) } as @Sendable (Int) -> Date.FormatStyle.Symbol.SecondFraction)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.SecondFraction.milliseconds(Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.extended(minimumLength:Int)", { Date.FormatStyle.Symbol.Year.extended(minimumLength: $0) } as @Sendable (Int) -> Date.FormatStyle.Symbol.Year)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.extended(minimumLength:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.padded(Int)", { Date.FormatStyle.Symbol.Year.padded($0) } as @Sendable (Int) -> Date.FormatStyle.Symbol.Year)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.padded(Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Year.relatedGregorian(minimumLength:Int)", { Date.FormatStyle.Symbol.Year.relatedGregorian(minimumLength: $0) } as @Sendable (Int) -> Date.FormatStyle.Symbol.Year)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Year.relatedGregorian(minimumLength:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.padded(Int)", { Date.FormatStyle.Symbol.YearForWeekOfYear.padded($0) } as @Sendable (Int) -> Date.FormatStyle.Symbol.YearForWeekOfYear)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.YearForWeekOfYear.padded(Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.standard(Date.FormatStyle.Symbol.DayPeriod.Width)", { Date.FormatStyle.Symbol.DayPeriod.standard($0) } as @Sendable (Date.FormatStyle.Symbol.DayPeriod.Width) -> Date.FormatStyle.Symbol.DayPeriod)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.standard(Date.FormatStyle.Symbol.DayPeriod.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.conversational(Date.FormatStyle.Symbol.DayPeriod.Width)", { Date.FormatStyle.Symbol.DayPeriod.conversational($0) } as @Sendable (Date.FormatStyle.Symbol.DayPeriod.Width) -> Date.FormatStyle.Symbol.DayPeriod)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.conversational(Date.FormatStyle.Symbol.DayPeriod.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.DayPeriod.with12s(Date.FormatStyle.Symbol.DayPeriod.Width)", { Date.FormatStyle.Symbol.DayPeriod.with12s($0) } as @Sendable (Date.FormatStyle.Symbol.DayPeriod.Width) -> Date.FormatStyle.Symbol.DayPeriod)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.DayPeriod.with12s(Date.FormatStyle.Symbol.DayPeriod.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.defaultDigits(amPM:Date.FormatStyle.Symbol.Hour.AMPMStyle)", { Date.FormatStyle.Symbol.Hour.defaultDigits(amPM: $0) } as @Sendable (Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Date.FormatStyle.Symbol.Hour)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.defaultDigits(amPM:Date.FormatStyle.Symbol.Hour.AMPMStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.twoDigits(amPM:Date.FormatStyle.Symbol.Hour.AMPMStyle)", { Date.FormatStyle.Symbol.Hour.twoDigits(amPM: $0) } as @Sendable (Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Date.FormatStyle.Symbol.Hour)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.twoDigits(amPM:Date.FormatStyle.Symbol.Hour.AMPMStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.conversationalDefaultDigits(amPM:Date.FormatStyle.Symbol.Hour.AMPMStyle)", { Date.FormatStyle.Symbol.Hour.conversationalDefaultDigits(amPM: $0) } as @Sendable (Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Date.FormatStyle.Symbol.Hour)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.conversationalDefaultDigits(amPM:Date.FormatStyle.Symbol.Hour.AMPMStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Hour.conversationalTwoDigits(amPM:Date.FormatStyle.Symbol.Hour.AMPMStyle)", { Date.FormatStyle.Symbol.Hour.conversationalTwoDigits(amPM: $0) } as @Sendable (Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Date.FormatStyle.Symbol.Hour)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Hour.conversationalTwoDigits(amPM:Date.FormatStyle.Symbol.Hour.AMPMStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.genericName(Date.FormatStyle.Symbol.TimeZone.Width)", { Date.FormatStyle.Symbol.TimeZone.genericName($0) } as @Sendable (Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.genericName(Date.FormatStyle.Symbol.TimeZone.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.identifier(Date.FormatStyle.Symbol.TimeZone.Width)", { Date.FormatStyle.Symbol.TimeZone.identifier($0) } as @Sendable (Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.identifier(Date.FormatStyle.Symbol.TimeZone.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.iso8601(Date.FormatStyle.Symbol.TimeZone.Width)", { Date.FormatStyle.Symbol.TimeZone.iso8601($0) } as @Sendable (Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.iso8601(Date.FormatStyle.Symbol.TimeZone.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.localizedGMT(Date.FormatStyle.Symbol.TimeZone.Width)", { Date.FormatStyle.Symbol.TimeZone.localizedGMT($0) } as @Sendable (Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.localizedGMT(Date.FormatStyle.Symbol.TimeZone.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.TimeZone.specificName(Date.FormatStyle.Symbol.TimeZone.Width)", { Date.FormatStyle.Symbol.TimeZone.specificName($0) } as @Sendable (Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.TimeZone.specificName(Date.FormatStyle.Symbol.TimeZone.Width)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.defaultDigits(clock:Date.FormatStyle.Symbol.VerbatimHour.Clock,hourCycle:Date.FormatStyle.Symbol.VerbatimHour.HourCycle)", { Date.FormatStyle.Symbol.VerbatimHour.defaultDigits(clock: $0, hourCycle: $1) } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour.Clock, Date.FormatStyle.Symbol.VerbatimHour.HourCycle) -> Date.FormatStyle.Symbol.VerbatimHour)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.defaultDigits(clock:Date.FormatStyle.Symbol.VerbatimHour.Clock,hourCycle:Date.FormatStyle.Symbol.VerbatimHour.HourCycle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.twoDigits(clock:Date.FormatStyle.Symbol.VerbatimHour.Clock,hourCycle:Date.FormatStyle.Symbol.VerbatimHour.HourCycle)", { Date.FormatStyle.Symbol.VerbatimHour.twoDigits(clock: $0, hourCycle: $1) } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour.Clock, Date.FormatStyle.Symbol.VerbatimHour.HourCycle) -> Date.FormatStyle.Symbol.VerbatimHour)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.twoDigits(clock:Date.FormatStyle.Symbol.VerbatimHour.Clock,hourCycle:Date.FormatStyle.Symbol.VerbatimHour.HourCycle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.==(Date.FormatStyle.Symbol.VerbatimHour,Date.FormatStyle.Symbol.VerbatimHour)", { $0 == $1 } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour, Date.FormatStyle.Symbol.VerbatimHour) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.==(Date.FormatStyle.Symbol.VerbatimHour,Date.FormatStyle.Symbol.VerbatimHour)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.!=(Date.FormatStyle.Symbol.VerbatimHour,Date.FormatStyle.Symbol.VerbatimHour)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour, Date.FormatStyle.Symbol.VerbatimHour) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.!=(Date.FormatStyle.Symbol.VerbatimHour,Date.FormatStyle.Symbol.VerbatimHour)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.VerbatimHour.hashValue(Date.FormatStyle.Symbol.VerbatimHour)", { $0.hashValue } as @Sendable (Date.FormatStyle.Symbol.VerbatimHour) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.VerbatimHour.hashValue(Date.FormatStyle.Symbol.VerbatimHour)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Symbol.Month.!=(Date.FormatStyle.Symbol.Month,Date.FormatStyle.Symbol.Month)", { $0 != $1 } as @Sendable (Date.FormatStyle.Symbol.Month, Date.FormatStyle.Symbol.Month) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Symbol.Month.!=(Date.FormatStyle.Symbol.Month,Date.FormatStyle.Symbol.Month)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.StringInterpolation.init(literalCapacity:Int,interpolationCount:Int)", { Date.FormatString.StringInterpolation(literalCapacity: $0, interpolationCount: $1) } as @Sendable (Int, Int) -> Date.FormatString.StringInterpolation)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.init(literalCapacity:Int,interpolationCount:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Year) mutating", { $0.appendInterpolation(year: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Year) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Year) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating", { $0.appendLiteral($1) } as @Sendable (inout Date.FormatString.StringInterpolation, String) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Month) mutating", { $0.appendInterpolation(month: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Month) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Month) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating", { $0.appendLiteral($1) } as @Sendable (inout Date.FormatString.StringInterpolation, String) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Day) mutating", { $0.appendInterpolation(day: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Day) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Day) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating", { $0.appendLiteral($1) } as @Sendable (inout Date.FormatString.StringInterpolation, String) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.VerbatimHour) mutating", { $0.appendInterpolation(hour: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.VerbatimHour) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.VerbatimHour) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating", { $0.appendLiteral($1) } as @Sendable (inout Date.FormatString.StringInterpolation, String) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Minute) mutating", { $0.appendInterpolation(minute: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Minute) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Minute) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating", { $0.appendLiteral($1) } as @Sendable (inout Date.FormatString.StringInterpolation, String) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendLiteral(Date.FormatString.StringInterpolation,String) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Second) mutating", { $0.appendInterpolation(second: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Second) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Second) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.init(stringInterpolation:Date.FormatString.StringInterpolation)", { Date.FormatString(stringInterpolation: $0) } as @Sendable (Date.FormatString.StringInterpolation) -> Date.FormatString)
    } else {
        try обработать("Foundation.Date.FormatString.init(stringInterpolation:Date.FormatString.StringInterpolation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.==(Date.FormatString,Date.FormatString)", { $0 == $1 } as @Sendable (Date.FormatString, Date.FormatString) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatString.==(Date.FormatString,Date.FormatString)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.!=(Date.FormatString,Date.FormatString)", { $0 != $1 } as @Sendable (Date.FormatString, Date.FormatString) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatString.!=(Date.FormatString,Date.FormatString)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.hashValue(Date.FormatString)", { $0.hashValue } as @Sendable (Date.FormatString) -> Int)
    } else {
        try обработать("Foundation.Date.FormatString.hashValue(Date.FormatString)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.init(stringLiteral:String)", { Date.FormatString(stringLiteral: $0) } as @Sendable (String) -> Date.FormatString)
    } else {
        try обработать("Foundation.Date.FormatString.init(stringLiteral:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.!=(Date.FormatString,Date.FormatString)", { $0 != $1 } as @Sendable (Date.FormatString, Date.FormatString) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatString.!=(Date.FormatString,Date.FormatString)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.StringInterpolation.init(literalCapacity:Int,interpolationCount:Int)", { Date.FormatString.StringInterpolation(literalCapacity: $0, interpolationCount: $1) } as @Sendable (Int, Int) -> Date.FormatString.StringInterpolation)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.init(literalCapacity:Int,interpolationCount:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.DayOfYear) mutating", { $0.appendInterpolation(dayOfYear: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.DayOfYear) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.DayOfYear) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.CyclicYear) mutating", { $0.appendInterpolation(cyclicYear: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.CyclicYear) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.CyclicYear) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.DayPeriod) mutating", { $0.appendInterpolation(dayPeriod: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.DayPeriod) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.DayPeriod) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Era) mutating", { $0.appendInterpolation(era: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Era) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Era) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Quarter) mutating", { $0.appendInterpolation(quarter: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Quarter) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Quarter) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.SecondFraction) mutating", { $0.appendInterpolation(secondFraction: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.SecondFraction) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.SecondFraction) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.StandaloneMonth) mutating", { $0.appendInterpolation(standaloneMonth: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.StandaloneMonth) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.StandaloneMonth) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.StandaloneQuarter) mutating", { $0.appendInterpolation(standaloneQuarter: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.StandaloneQuarter) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.StandaloneQuarter) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.StandaloneWeekday) mutating", { $0.appendInterpolation(standaloneWeekday: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.StandaloneWeekday) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.StandaloneWeekday) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.TimeZone) mutating", { $0.appendInterpolation(timeZone: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.TimeZone) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.TimeZone) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Week) mutating", { $0.appendInterpolation(week: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Week) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Week) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Weekday) mutating", { $0.appendInterpolation(weekday: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.Weekday) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.Weekday) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.YearForWeekOfYear) mutating", { $0.appendInterpolation(yearForWeekOfYear: $1) } as @Sendable (inout Date.FormatString.StringInterpolation, Date.FormatStyle.Symbol.YearForWeekOfYear) -> Void)
    } else {
        try обработать("Foundation.Date.FormatString.StringInterpolation.appendInterpolation(Date.FormatString.StringInterpolation,Date.FormatStyle.Symbol.YearForWeekOfYear) mutating") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatString.init(stringInterpolation:Date.FormatString.StringInterpolation)", { Date.FormatString(stringInterpolation: $0) } as @Sendable (Date.FormatString.StringInterpolation) -> Date.FormatString)
    } else {
        try обработать("Foundation.Date.FormatString.init(stringInterpolation:Date.FormatString.StringInterpolation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.init(format:Date.FormatString,locale:Locale?,timeZone:TimeZone,calendar:Calendar)", { Date.VerbatimFormatStyle(format: $0, locale: $1, timeZone: $2, calendar: $3) } as @Sendable (Date.FormatString, Locale?, TimeZone, Calendar) -> Date.VerbatimFormatStyle)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.init(format:Date.FormatString,locale:Locale?,timeZone:TimeZone,calendar:Calendar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.==(Date.VerbatimFormatStyle,Date.VerbatimFormatStyle)", { $0 == $1 } as @Sendable (Date.VerbatimFormatStyle, Date.VerbatimFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.==(Date.VerbatimFormatStyle,Date.VerbatimFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.!=(Date.VerbatimFormatStyle,Date.VerbatimFormatStyle)", { $0 != $1 } as @Sendable (Date.VerbatimFormatStyle, Date.VerbatimFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.!=(Date.VerbatimFormatStyle,Date.VerbatimFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.hashValue(Date.VerbatimFormatStyle)", { $0.hashValue } as @Sendable (Date.VerbatimFormatStyle) -> Int)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.hashValue(Date.VerbatimFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.verbatim(Date.FormatString,locale:Locale?,timeZone:TimeZone,calendar:Calendar)", { Date.VerbatimFormatStyle.verbatim($0, locale: $1, timeZone: $2, calendar: $3) } as @Sendable (Date.FormatString, Locale?, TimeZone, Calendar) -> Date.VerbatimFormatStyle)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.verbatim(Date.FormatString,locale:Locale?,timeZone:TimeZone,calendar:Calendar)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.format(Date.VerbatimFormatStyle,Date)", { $0.format($1) } as @Sendable (Date.VerbatimFormatStyle, Date) -> String)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.format(Date.VerbatimFormatStyle,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.format(Date.VerbatimFormatStyle,Date)", { $0.format($1) } as @Sendable (Date.VerbatimFormatStyle, Date) -> String)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.format(Date.VerbatimFormatStyle,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.format(Date.VerbatimFormatStyle,Date)", { $0.format($1) } as @Sendable (Date.VerbatimFormatStyle, Date) -> String)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.format(Date.VerbatimFormatStyle,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.parseStrategy(Date.VerbatimFormatStyle)", { $0.parseStrategy } as @Sendable (Date.VerbatimFormatStyle) -> Date.ParseStrategy)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.parseStrategy(Date.VerbatimFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.parse(Date.ParseStrategy,String) throws", { try $0.parse($1) } as @Sendable (Date.ParseStrategy, String) throws -> Date)
    } else {
        try обработать("Foundation.Date.ParseStrategy.parse(Date.ParseStrategy,String) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.attributedStyle(Date.VerbatimFormatStyle)", { $0.attributedStyle } as @Sendable (Date.VerbatimFormatStyle) -> Date.VerbatimFormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.attributedStyle(Date.VerbatimFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.==(Date.VerbatimFormatStyle.Attributed,Date.VerbatimFormatStyle.Attributed)", { $0 == $1 } as @Sendable (Date.VerbatimFormatStyle.Attributed, Date.VerbatimFormatStyle.Attributed) -> Bool)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.==(Date.VerbatimFormatStyle.Attributed,Date.VerbatimFormatStyle.Attributed)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.!=(Date.VerbatimFormatStyle.Attributed,Date.VerbatimFormatStyle.Attributed)", { $0 != $1 } as @Sendable (Date.VerbatimFormatStyle.Attributed, Date.VerbatimFormatStyle.Attributed) -> Bool)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.!=(Date.VerbatimFormatStyle.Attributed,Date.VerbatimFormatStyle.Attributed)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.hashValue(Date.VerbatimFormatStyle.Attributed)", { $0.hashValue } as @Sendable (Date.VerbatimFormatStyle.Attributed) -> Int)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.hashValue(Date.VerbatimFormatStyle.Attributed)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.format(Date.VerbatimFormatStyle.Attributed,Date)", { $0.format($1) } as @Sendable (Date.VerbatimFormatStyle.Attributed, Date) -> AttributedString)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.format(Date.VerbatimFormatStyle.Attributed,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.locale(Date.VerbatimFormatStyle.Attributed,Locale)", { $0.locale($1) } as @Sendable (Date.VerbatimFormatStyle.Attributed, Locale) -> Date.VerbatimFormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.locale(Date.VerbatimFormatStyle.Attributed,Locale)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.calendar(Date.VerbatimFormatStyle)", { $0.calendar } as @Sendable (Date.VerbatimFormatStyle) -> Calendar)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.calendar(Date.VerbatimFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.timeZone(Date.VerbatimFormatStyle)", { $0.timeZone } as @Sendable (Date.VerbatimFormatStyle) -> TimeZone)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.timeZone(Date.VerbatimFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.locale(Date.VerbatimFormatStyle)", { $0.locale } as @Sendable (Date.VerbatimFormatStyle) -> Locale?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.locale(Date.VerbatimFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.locale(Date.VerbatimFormatStyle,Locale)", { $0.locale($1) } as @Sendable (Date.VerbatimFormatStyle, Locale) -> Date.VerbatimFormatStyle)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.locale(Date.VerbatimFormatStyle,Locale)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.init(format:Date.FormatString,locale:Locale?,timeZone:TimeZone,calendar:Calendar,isLenient:Bool,twoDigitStartDate:Date)", { Date.ParseStrategy(format: $0, locale: $1, timeZone: $2, calendar: $3, isLenient: $4, twoDigitStartDate: $5) } as @Sendable (Date.FormatString, Locale?, TimeZone, Calendar, Bool, Date) -> Date.ParseStrategy)
    } else {
        try обработать("Foundation.Date.ParseStrategy.init(format:Date.FormatString,locale:Locale?,timeZone:TimeZone,calendar:Calendar,isLenient:Bool,twoDigitStartDate:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.==(Date.ParseStrategy,Date.ParseStrategy)", { $0 == $1 } as @Sendable (Date.ParseStrategy, Date.ParseStrategy) -> Bool)
    } else {
        try обработать("Foundation.Date.ParseStrategy.==(Date.ParseStrategy,Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.!=(Date.ParseStrategy,Date.ParseStrategy)", { $0 != $1 } as @Sendable (Date.ParseStrategy, Date.ParseStrategy) -> Bool)
    } else {
        try обработать("Foundation.Date.ParseStrategy.!=(Date.ParseStrategy,Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.hashValue(Date.ParseStrategy)", { $0.hashValue } as @Sendable (Date.ParseStrategy) -> Int)
    } else {
        try обработать("Foundation.Date.ParseStrategy.hashValue(Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.isLenient(Date.ParseStrategy)", { $0.isLenient } as @Sendable (Date.ParseStrategy) -> Bool)
    } else {
        try обработать("Foundation.Date.ParseStrategy.isLenient(Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.twoDigitStartDate(Date.ParseStrategy)", { $0.twoDigitStartDate } as @Sendable (Date.ParseStrategy) -> Date)
    } else {
        try обработать("Foundation.Date.ParseStrategy.twoDigitStartDate(Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.parse(Date.ParseStrategy,String) throws", { try $0.parse($1) } as @Sendable (Date.ParseStrategy, String) throws -> Date)
    } else {
        try обработать("Foundation.Date.ParseStrategy.parse(Date.ParseStrategy,String) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.calendar(Date.ParseStrategy)", { $0.calendar } as @Sendable (Date.ParseStrategy) -> Calendar)
    } else {
        try обработать("Foundation.Date.ParseStrategy.calendar(Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.timeZone(Date.ParseStrategy)", { $0.timeZone } as @Sendable (Date.ParseStrategy) -> TimeZone)
    } else {
        try обработать("Foundation.Date.ParseStrategy.timeZone(Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.locale(Date.ParseStrategy)", { $0.locale } as @Sendable (Date.ParseStrategy) -> Locale?)
    } else {
        try обработать("Foundation.Date.ParseStrategy.locale(Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.format(Date.ParseStrategy)", { $0.format } as @Sendable (Date.ParseStrategy) -> String)
    } else {
        try обработать("Foundation.Date.ParseStrategy.format(Date.ParseStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.date(Date.FormatStyle.DateStyle,locale:Locale,timeZone:TimeZone,calendar:Calendar?)", { Date.ParseStrategy.date($0, locale: $1, timeZone: $2, calendar: $3) } as @Sendable (Date.FormatStyle.DateStyle, Locale, TimeZone, Calendar?) -> Date.ParseStrategy)
    } else {
        try обработать("Foundation.Date.ParseStrategy.date(Date.FormatStyle.DateStyle,locale:Locale,timeZone:TimeZone,calendar:Calendar?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.date(format:Date.FormatString,locale:Locale,timeZone:TimeZone,calendar:Calendar?,twoDigitStartDate:Date)", { Date.ParseStrategy.date(format: $0, locale: $1, timeZone: $2, calendar: $3, twoDigitStartDate: $4) } as @Sendable (Date.FormatString, Locale, TimeZone, Calendar?, Date) -> Date.ParseStrategy)
    } else {
        try обработать("Foundation.Date.ParseStrategy.date(format:Date.FormatString,locale:Locale,timeZone:TimeZone,calendar:Calendar?,twoDigitStartDate:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.dateTime(date:Date.FormatStyle.DateStyle,time:Date.FormatStyle.TimeStyle,locale:Locale,timeZone:TimeZone,calendar:Calendar?)", { Date.ParseStrategy.dateTime(date: $0, time: $1, locale: $2, timeZone: $3, calendar: $4) } as @Sendable (Date.FormatStyle.DateStyle, Date.FormatStyle.TimeStyle, Locale, TimeZone, Calendar?) -> Date.ParseStrategy)
    } else {
        try обработать("Foundation.Date.ParseStrategy.dateTime(date:Date.FormatStyle.DateStyle,time:Date.FormatStyle.TimeStyle,locale:Locale,timeZone:TimeZone,calendar:Calendar?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.fixed(format:Date.FormatString,timeZone:TimeZone,locale:Locale?)", { Date.ParseStrategy.fixed(format: $0, timeZone: $1, locale: $2) } as @Sendable (Date.FormatString, TimeZone, Locale?) -> Date.ParseStrategy)
    } else {
        try обработать("Foundation.Date.ParseStrategy.fixed(format:Date.FormatString,timeZone:TimeZone,locale:Locale?)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ParseStrategy.parse(Date.ParseStrategy,String) throws", { try $0.parse($1) } as @Sendable (Date.ParseStrategy, String) throws -> Date)
    } else {
        try обработать("Foundation.Date.ParseStrategy.parse(Date.ParseStrategy,String) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.init(date:Date.FormatStyle.DateStyle?,time:Date.FormatStyle.TimeStyle?,locale:Locale,calendar:Calendar,timeZone:TimeZone,capitalizationContext:FormatStyleCapitalizationContext)", { Date.FormatStyle(date: $0, time: $1, locale: $2, calendar: $3, timeZone: $4, capitalizationContext: $5) } as @Sendable (Date.FormatStyle.DateStyle?, Date.FormatStyle.TimeStyle?, Locale, Calendar, TimeZone, FormatStyleCapitalizationContext) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.init(date:Date.FormatStyle.DateStyle?,time:Date.FormatStyle.TimeStyle?,locale:Locale,calendar:Calendar,timeZone:TimeZone,capitalizationContext:FormatStyleCapitalizationContext)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.==(Date.FormatStyle,Date.FormatStyle)", { $0 == $1 } as @Sendable (Date.FormatStyle, Date.FormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.==(Date.FormatStyle,Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.!=(Date.FormatStyle,Date.FormatStyle)", { $0 != $1 } as @Sendable (Date.FormatStyle, Date.FormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.!=(Date.FormatStyle,Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.hashValue(Date.FormatStyle)", { $0.hashValue } as @Sendable (Date.FormatStyle) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.hashValue(Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.dateTime()", { Date.FormatStyle.dateTime } as @Sendable () -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.dateTime()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.calendar(Date.FormatStyle)", { $0.calendar } as @Sendable (Date.FormatStyle) -> Calendar)
    } else {
        try обработать("Foundation.Date.FormatStyle.calendar(Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.capitalizationContext(Date.FormatStyle)", { $0.capitalizationContext } as @Sendable (Date.FormatStyle) -> FormatStyleCapitalizationContext)
    } else {
        try обработать("Foundation.Date.FormatStyle.capitalizationContext(Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.locale(Date.FormatStyle)", { $0.locale } as @Sendable (Date.FormatStyle) -> Locale)
    } else {
        try обработать("Foundation.Date.FormatStyle.locale(Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.timeZone(Date.FormatStyle)", { $0.timeZone } as @Sendable (Date.FormatStyle) -> TimeZone)
    } else {
        try обработать("Foundation.Date.FormatStyle.timeZone(Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.locale(Date.FormatStyle,Locale)", { $0.locale($1) } as @Sendable (Date.FormatStyle, Locale) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.locale(Date.FormatStyle,Locale)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.attributedStyle(Date.FormatStyle)", { $0.attributedStyle } as @Sendable (Date.FormatStyle) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.attributedStyle(Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.==(Date.FormatStyle.Attributed,Date.FormatStyle.Attributed)", { $0 == $1 } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Attributed) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.==(Date.FormatStyle.Attributed,Date.FormatStyle.Attributed)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.!=(Date.FormatStyle.Attributed,Date.FormatStyle.Attributed)", { $0 != $1 } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Attributed) -> Bool)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.!=(Date.FormatStyle.Attributed,Date.FormatStyle.Attributed)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.hashValue(Date.FormatStyle.Attributed)", { $0.hashValue } as @Sendable (Date.FormatStyle.Attributed) -> Int)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.hashValue(Date.FormatStyle.Attributed)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.locale(Date.FormatStyle.Attributed,Locale)", { $0.locale($1) } as @Sendable (Date.FormatStyle.Attributed, Locale) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.locale(Date.FormatStyle.Attributed,Locale)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.format(Date.FormatStyle.Attributed,Date)", { $0.format($1) } as @Sendable (Date.FormatStyle.Attributed, Date) -> AttributedString)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.format(Date.FormatStyle.Attributed,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.day(Date.FormatStyle,Date.FormatStyle.Symbol.Day)", { $0.day($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Day) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.day(Date.FormatStyle,Date.FormatStyle.Symbol.Day)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.dayOfYear(Date.FormatStyle,Date.FormatStyle.Symbol.DayOfYear)", { $0.dayOfYear($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.DayOfYear) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.dayOfYear(Date.FormatStyle,Date.FormatStyle.Symbol.DayOfYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.era(Date.FormatStyle,Date.FormatStyle.Symbol.Era)", { $0.era($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Era) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.era(Date.FormatStyle,Date.FormatStyle.Symbol.Era)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.hour(Date.FormatStyle,Date.FormatStyle.Symbol.Hour)", { $0.hour($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Hour) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.hour(Date.FormatStyle,Date.FormatStyle.Symbol.Hour)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.minute(Date.FormatStyle,Date.FormatStyle.Symbol.Minute)", { $0.minute($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Minute) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.minute(Date.FormatStyle,Date.FormatStyle.Symbol.Minute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.month(Date.FormatStyle,Date.FormatStyle.Symbol.Month)", { $0.month($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Month) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.month(Date.FormatStyle,Date.FormatStyle.Symbol.Month)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.quarter(Date.FormatStyle,Date.FormatStyle.Symbol.Quarter)", { $0.quarter($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Quarter) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.quarter(Date.FormatStyle,Date.FormatStyle.Symbol.Quarter)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.second(Date.FormatStyle,Date.FormatStyle.Symbol.Second)", { $0.second($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Second) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.second(Date.FormatStyle,Date.FormatStyle.Symbol.Second)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.secondFraction(Date.FormatStyle,Date.FormatStyle.Symbol.SecondFraction)", { $0.secondFraction($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.SecondFraction) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.secondFraction(Date.FormatStyle,Date.FormatStyle.Symbol.SecondFraction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.timeZone(Date.FormatStyle,Date.FormatStyle.Symbol.TimeZone)", { $0.timeZone($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.TimeZone) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.timeZone(Date.FormatStyle,Date.FormatStyle.Symbol.TimeZone)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.week(Date.FormatStyle,Date.FormatStyle.Symbol.Week)", { $0.week($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Week) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.week(Date.FormatStyle,Date.FormatStyle.Symbol.Week)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.weekday(Date.FormatStyle,Date.FormatStyle.Symbol.Weekday)", { $0.weekday($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Weekday) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.weekday(Date.FormatStyle,Date.FormatStyle.Symbol.Weekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.year(Date.FormatStyle,Date.FormatStyle.Symbol.Year)", { $0.year($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Year) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.year(Date.FormatStyle,Date.FormatStyle.Symbol.Year)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.day(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Day)", { $0.day($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Day) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.day(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Day)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.dayOfYear(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.DayOfYear)", { $0.dayOfYear($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.DayOfYear) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.dayOfYear(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.DayOfYear)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.era(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Era)", { $0.era($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Era) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.era(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Era)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.hour(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Hour)", { $0.hour($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Hour) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.hour(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Hour)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.minute(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Minute)", { $0.minute($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Minute) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.minute(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Minute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.month(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Month)", { $0.month($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Month) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.month(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Month)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.quarter(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Quarter)", { $0.quarter($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Quarter) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.quarter(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Quarter)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.second(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Second)", { $0.second($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Second) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.second(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Second)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.secondFraction(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.SecondFraction)", { $0.secondFraction($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.SecondFraction) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.secondFraction(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.SecondFraction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.timeZone(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.TimeZone)", { $0.timeZone($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.TimeZone) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.timeZone(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.TimeZone)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.week(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Week)", { $0.week($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Week) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.week(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Week)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.weekday(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Weekday)", { $0.weekday($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Weekday) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.weekday(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Weekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.year(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Year)", { $0.year($1) } as @Sendable (Date.FormatStyle.Attributed, Date.FormatStyle.Symbol.Year) -> Date.FormatStyle.Attributed)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.year(Date.FormatStyle.Attributed,Date.FormatStyle.Symbol.Year)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.month(Date.FormatStyle,Date.FormatStyle.Symbol.Month)", { $0.month($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Month) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.month(Date.FormatStyle,Date.FormatStyle.Symbol.Month)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.day(Date.FormatStyle,Date.FormatStyle.Symbol.Day)", { $0.day($1) } as @Sendable (Date.FormatStyle, Date.FormatStyle.Symbol.Day) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.day(Date.FormatStyle,Date.FormatStyle.Symbol.Day)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.format(Date.FormatStyle,Date)", { $0.format($1) } as @Sendable (Date.FormatStyle, Date) -> String)
    } else {
        try обработать("Foundation.Date.FormatStyle.format(Date.FormatStyle,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.parseStrategy(Date.FormatStyle)", { $0.parseStrategy } as @Sendable (Date.FormatStyle) -> Date.FormatStyle)
    } else {
        try обработать("Foundation.Date.FormatStyle.parseStrategy(Date.FormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.parse(Date.FormatStyle,String) throws", { try $0.parse($1) } as @Sendable (Date.FormatStyle, String) throws -> Date)
    } else {
        try обработать("Foundation.Date.FormatStyle.parse(Date.FormatStyle,String) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.locale(Date.AnchoredRelativeFormatStyle,Locale)", { $0.locale($1) } as @Sendable (Date.AnchoredRelativeFormatStyle, Locale) -> Date.AnchoredRelativeFormatStyle)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.locale(Date.AnchoredRelativeFormatStyle,Locale)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.==(Date.AnchoredRelativeFormatStyle,Date.AnchoredRelativeFormatStyle)", { $0 == $1 } as @Sendable (Date.AnchoredRelativeFormatStyle, Date.AnchoredRelativeFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.==(Date.AnchoredRelativeFormatStyle,Date.AnchoredRelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.!=(Date.AnchoredRelativeFormatStyle,Date.AnchoredRelativeFormatStyle)", { $0 != $1 } as @Sendable (Date.AnchoredRelativeFormatStyle, Date.AnchoredRelativeFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.!=(Date.AnchoredRelativeFormatStyle,Date.AnchoredRelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.hashValue(Date.AnchoredRelativeFormatStyle)", { $0.hashValue } as @Sendable (Date.AnchoredRelativeFormatStyle) -> Int)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.hashValue(Date.AnchoredRelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.anchor(Date.AnchoredRelativeFormatStyle)", { $0.anchor } as @Sendable (Date.AnchoredRelativeFormatStyle) -> Date)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.anchor(Date.AnchoredRelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.calendar(Date.AnchoredRelativeFormatStyle)", { $0.calendar } as @Sendable (Date.AnchoredRelativeFormatStyle) -> Calendar)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.calendar(Date.AnchoredRelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.capitalizationContext(Date.AnchoredRelativeFormatStyle)", { $0.capitalizationContext } as @Sendable (Date.AnchoredRelativeFormatStyle) -> FormatStyleCapitalizationContext)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.capitalizationContext(Date.AnchoredRelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.locale(Date.AnchoredRelativeFormatStyle)", { $0.locale } as @Sendable (Date.AnchoredRelativeFormatStyle) -> Locale)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.locale(Date.AnchoredRelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.AnchoredRelativeFormatStyle.calendar(Date.AnchoredRelativeFormatStyle,Calendar) set", { $0.calendar = $1 } as @Sendable (inout Date.AnchoredRelativeFormatStyle, Calendar) -> Void)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.calendar(Date.AnchoredRelativeFormatStyle,Calendar) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.AnchoredRelativeFormatStyle.capitalizationContext(Date.AnchoredRelativeFormatStyle,FormatStyleCapitalizationContext) set", { $0.capitalizationContext = $1 } as @Sendable (inout Date.AnchoredRelativeFormatStyle, FormatStyleCapitalizationContext) -> Void)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.capitalizationContext(Date.AnchoredRelativeFormatStyle,FormatStyleCapitalizationContext) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнитьИзменение(&память, "Foundation.Date.AnchoredRelativeFormatStyle.locale(Date.AnchoredRelativeFormatStyle,Locale) set", { $0.locale = $1 } as @Sendable (inout Date.AnchoredRelativeFormatStyle, Locale) -> Void)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.locale(Date.AnchoredRelativeFormatStyle,Locale) set") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.format(Date.AnchoredRelativeFormatStyle,Date)", { $0.format($1) } as @Sendable (Date.AnchoredRelativeFormatStyle, Date) -> String)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.format(Date.AnchoredRelativeFormatStyle,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.discreteInput(Date.FormatStyle,after:Date)", { $0.discreteInput(after: $1) } as @Sendable (Date.FormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.FormatStyle.discreteInput(Date.FormatStyle,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.discreteInput(Date.FormatStyle,before:Date)", { $0.discreteInput(before: $1) } as @Sendable (Date.FormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.FormatStyle.discreteInput(Date.FormatStyle,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.input(Date.FormatStyle,after:Date)", { $0.input(after: $1) } as @Sendable (Date.FormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.FormatStyle.input(Date.FormatStyle,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.input(Date.FormatStyle,before:Date)", { $0.input(before: $1) } as @Sendable (Date.FormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.FormatStyle.input(Date.FormatStyle,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.discreteInput(Date.FormatStyle.Attributed,after:Date)", { $0.discreteInput(after: $1) } as @Sendable (Date.FormatStyle.Attributed, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.discreteInput(Date.FormatStyle.Attributed,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.discreteInput(Date.FormatStyle.Attributed,before:Date)", { $0.discreteInput(before: $1) } as @Sendable (Date.FormatStyle.Attributed, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.discreteInput(Date.FormatStyle.Attributed,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.input(Date.FormatStyle.Attributed,after:Date)", { $0.input(after: $1) } as @Sendable (Date.FormatStyle.Attributed, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.input(Date.FormatStyle.Attributed,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.FormatStyle.Attributed.input(Date.FormatStyle.Attributed,before:Date)", { $0.input(before: $1) } as @Sendable (Date.FormatStyle.Attributed, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.FormatStyle.Attributed.input(Date.FormatStyle.Attributed,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.discreteInput(Date.VerbatimFormatStyle,after:Date)", { $0.discreteInput(after: $1) } as @Sendable (Date.VerbatimFormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.discreteInput(Date.VerbatimFormatStyle,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.discreteInput(Date.VerbatimFormatStyle,before:Date)", { $0.discreteInput(before: $1) } as @Sendable (Date.VerbatimFormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.discreteInput(Date.VerbatimFormatStyle,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.input(Date.VerbatimFormatStyle,after:Date)", { $0.input(after: $1) } as @Sendable (Date.VerbatimFormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.input(Date.VerbatimFormatStyle,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.input(Date.VerbatimFormatStyle,before:Date)", { $0.input(before: $1) } as @Sendable (Date.VerbatimFormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.input(Date.VerbatimFormatStyle,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.discreteInput(Date.VerbatimFormatStyle.Attributed,after:Date)", { $0.discreteInput(after: $1) } as @Sendable (Date.VerbatimFormatStyle.Attributed, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.discreteInput(Date.VerbatimFormatStyle.Attributed,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.discreteInput(Date.VerbatimFormatStyle.Attributed,before:Date)", { $0.discreteInput(before: $1) } as @Sendable (Date.VerbatimFormatStyle.Attributed, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.discreteInput(Date.VerbatimFormatStyle.Attributed,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.input(Date.VerbatimFormatStyle.Attributed,after:Date)", { $0.input(after: $1) } as @Sendable (Date.VerbatimFormatStyle.Attributed, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.input(Date.VerbatimFormatStyle.Attributed,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.VerbatimFormatStyle.Attributed.input(Date.VerbatimFormatStyle.Attributed,before:Date)", { $0.input(before: $1) } as @Sendable (Date.VerbatimFormatStyle.Attributed, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.VerbatimFormatStyle.Attributed.input(Date.VerbatimFormatStyle.Attributed,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.discreteInput(Date.AnchoredRelativeFormatStyle,after:Date)", { $0.discreteInput(after: $1) } as @Sendable (Date.AnchoredRelativeFormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.discreteInput(Date.AnchoredRelativeFormatStyle,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.discreteInput(Date.AnchoredRelativeFormatStyle,before:Date)", { $0.discreteInput(before: $1) } as @Sendable (Date.AnchoredRelativeFormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.discreteInput(Date.AnchoredRelativeFormatStyle,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.input(Date.AnchoredRelativeFormatStyle,after:Date)", { $0.input(after: $1) } as @Sendable (Date.AnchoredRelativeFormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.input(Date.AnchoredRelativeFormatStyle,after:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.AnchoredRelativeFormatStyle.input(Date.AnchoredRelativeFormatStyle,before:Date)", { $0.input(before: $1) } as @Sendable (Date.AnchoredRelativeFormatStyle, Date) -> Date?)
    } else {
        try обработать("Foundation.Date.AnchoredRelativeFormatStyle.input(Date.AnchoredRelativeFormatStyle,before:Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.interval()", { Date.IntervalFormatStyle.interval } as @Sendable () -> Date.IntervalFormatStyle)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.interval()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.==(Date.IntervalFormatStyle,Date.IntervalFormatStyle)", { $0 == $1 } as @Sendable (Date.IntervalFormatStyle, Date.IntervalFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.==(Date.IntervalFormatStyle,Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.!=(Date.IntervalFormatStyle,Date.IntervalFormatStyle)", { $0 != $1 } as @Sendable (Date.IntervalFormatStyle, Date.IntervalFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.!=(Date.IntervalFormatStyle,Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.hashValue(Date.IntervalFormatStyle)", { $0.hashValue } as @Sendable (Date.IntervalFormatStyle) -> Int)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.hashValue(Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.calendar(Date.IntervalFormatStyle)", { $0.calendar } as @Sendable (Date.IntervalFormatStyle) -> Calendar)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.calendar(Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.day(Date.IntervalFormatStyle)", { $0.day() } as @Sendable (Date.IntervalFormatStyle) -> Date.IntervalFormatStyle)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.day(Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.locale(Date.IntervalFormatStyle)", { $0.locale } as @Sendable (Date.IntervalFormatStyle) -> Locale)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.locale(Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.minute(Date.IntervalFormatStyle)", { $0.minute() } as @Sendable (Date.IntervalFormatStyle) -> Date.IntervalFormatStyle)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.minute(Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.second(Date.IntervalFormatStyle)", { $0.second() } as @Sendable (Date.IntervalFormatStyle) -> Date.IntervalFormatStyle)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.second(Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.timeZone(Date.IntervalFormatStyle)", { $0.timeZone } as @Sendable (Date.IntervalFormatStyle) -> TimeZone)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.timeZone(Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.year(Date.IntervalFormatStyle)", { $0.year() } as @Sendable (Date.IntervalFormatStyle) -> Date.IntervalFormatStyle)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.year(Date.IntervalFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.IntervalFormatStyle.locale(Date.IntervalFormatStyle,Locale)", { $0.locale($1) } as @Sendable (Date.IntervalFormatStyle, Locale) -> Date.IntervalFormatStyle)
    } else {
        try обработать("Foundation.Date.IntervalFormatStyle.locale(Date.IntervalFormatStyle,Locale)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.init(presentation:Date.RelativeFormatStyle.Presentation,unitsStyle:Date.RelativeFormatStyle.UnitsStyle,locale:Locale,calendar:Calendar,capitalizationContext:FormatStyleCapitalizationContext)", { Date.RelativeFormatStyle(presentation: $0, unitsStyle: $1, locale: $2, calendar: $3, capitalizationContext: $4) } as @Sendable (Date.RelativeFormatStyle.Presentation, Date.RelativeFormatStyle.UnitsStyle, Locale, Calendar, FormatStyleCapitalizationContext) -> Date.RelativeFormatStyle)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.init(presentation:Date.RelativeFormatStyle.Presentation,unitsStyle:Date.RelativeFormatStyle.UnitsStyle,locale:Locale,calendar:Calendar,capitalizationContext:FormatStyleCapitalizationContext)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.==(Date.RelativeFormatStyle,Date.RelativeFormatStyle)", { $0 == $1 } as @Sendable (Date.RelativeFormatStyle, Date.RelativeFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.==(Date.RelativeFormatStyle,Date.RelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.!=(Date.RelativeFormatStyle,Date.RelativeFormatStyle)", { $0 != $1 } as @Sendable (Date.RelativeFormatStyle, Date.RelativeFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.!=(Date.RelativeFormatStyle,Date.RelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.hashValue(Date.RelativeFormatStyle)", { $0.hashValue } as @Sendable (Date.RelativeFormatStyle) -> Int)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.hashValue(Date.RelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.relative(presentation:Date.RelativeFormatStyle.Presentation,unitsStyle:Date.RelativeFormatStyle.UnitsStyle)", { Date.RelativeFormatStyle.relative(presentation: $0, unitsStyle: $1) } as @Sendable (Date.RelativeFormatStyle.Presentation, Date.RelativeFormatStyle.UnitsStyle) -> Date.RelativeFormatStyle)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.relative(presentation:Date.RelativeFormatStyle.Presentation,unitsStyle:Date.RelativeFormatStyle.UnitsStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.format(Date.RelativeFormatStyle,Date)", { $0.format($1) } as @Sendable (Date.RelativeFormatStyle, Date) -> String)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.format(Date.RelativeFormatStyle,Date)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.calendar(Date.RelativeFormatStyle)", { $0.calendar } as @Sendable (Date.RelativeFormatStyle) -> Calendar)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.calendar(Date.RelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.capitalizationContext(Date.RelativeFormatStyle)", { $0.capitalizationContext } as @Sendable (Date.RelativeFormatStyle) -> FormatStyleCapitalizationContext)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.capitalizationContext(Date.RelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.locale(Date.RelativeFormatStyle)", { $0.locale } as @Sendable (Date.RelativeFormatStyle) -> Locale)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.locale(Date.RelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.presentation(Date.RelativeFormatStyle)", { $0.presentation } as @Sendable (Date.RelativeFormatStyle) -> Date.RelativeFormatStyle.Presentation)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.presentation(Date.RelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.unitsStyle(Date.RelativeFormatStyle)", { $0.unitsStyle } as @Sendable (Date.RelativeFormatStyle) -> Date.RelativeFormatStyle.UnitsStyle)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.unitsStyle(Date.RelativeFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.RelativeFormatStyle.locale(Date.RelativeFormatStyle,Locale)", { $0.locale($1) } as @Sendable (Date.RelativeFormatStyle, Locale) -> Date.RelativeFormatStyle)
    } else {
        try обработать("Foundation.Date.RelativeFormatStyle.locale(Date.RelativeFormatStyle,Locale)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.==(Date.ComponentsFormatStyle,Date.ComponentsFormatStyle)", { $0 == $1 } as @Sendable (Date.ComponentsFormatStyle, Date.ComponentsFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.==(Date.ComponentsFormatStyle,Date.ComponentsFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.!=(Date.ComponentsFormatStyle,Date.ComponentsFormatStyle)", { $0 != $1 } as @Sendable (Date.ComponentsFormatStyle, Date.ComponentsFormatStyle) -> Bool)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.!=(Date.ComponentsFormatStyle,Date.ComponentsFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.Date.ComponentsFormatStyle.hashValue(Date.ComponentsFormatStyle)", { $0.hashValue } as @Sendable (Date.ComponentsFormatStyle) -> Int)
    } else {
        try обработать("Foundation.Date.ComponentsFormatStyle.hashValue(Date.ComponentsFormatStyle)") { _ in throw ПамятьAPI.Отказ.имя }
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
    try часть528(&память)
    try часть576(&память)
    try часть624(&память)
    try часть672(&память)
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
