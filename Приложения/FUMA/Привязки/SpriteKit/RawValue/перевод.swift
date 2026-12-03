// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
import SpriteKit
import SwiftUI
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
        try выполнить(&память, "SpriteKit.SKActionTimingMode.easeIn()", { SKActionTimingMode.easeIn } as @Sendable () -> SKActionTimingMode)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.easeIn()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)", { $0.rawValue } as @Sendable (SKActionTimingMode) -> Int)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.init(rawValue:Int)", { SKActionTimingMode(rawValue: $0) } as @Sendable (Int) -> SKActionTimingMode?)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.!=(SKActionTimingMode,SKActionTimingMode)", { $0 != $1 } as @Sendable (SKActionTimingMode, SKActionTimingMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.!=(SKActionTimingMode,SKActionTimingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.easeInEaseOut()", { SKActionTimingMode.easeInEaseOut } as @Sendable () -> SKActionTimingMode)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.easeInEaseOut()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)", { $0.rawValue } as @Sendable (SKActionTimingMode) -> Int)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.init(rawValue:Int)", { SKActionTimingMode(rawValue: $0) } as @Sendable (Int) -> SKActionTimingMode?)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.!=(SKActionTimingMode,SKActionTimingMode)", { $0 != $1 } as @Sendable (SKActionTimingMode, SKActionTimingMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.!=(SKActionTimingMode,SKActionTimingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.easeOut()", { SKActionTimingMode.easeOut } as @Sendable () -> SKActionTimingMode)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.easeOut()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)", { $0.rawValue } as @Sendable (SKActionTimingMode) -> Int)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.init(rawValue:Int)", { SKActionTimingMode(rawValue: $0) } as @Sendable (Int) -> SKActionTimingMode?)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.!=(SKActionTimingMode,SKActionTimingMode)", { $0 != $1 } as @Sendable (SKActionTimingMode, SKActionTimingMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.!=(SKActionTimingMode,SKActionTimingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.linear()", { SKActionTimingMode.linear } as @Sendable () -> SKActionTimingMode)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.linear()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)", { $0.rawValue } as @Sendable (SKActionTimingMode) -> Int)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.init(rawValue:Int)", { SKActionTimingMode(rawValue: $0) } as @Sendable (Int) -> SKActionTimingMode?)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKActionTimingMode.!=(SKActionTimingMode,SKActionTimingMode)", { $0 != $1 } as @Sendable (SKActionTimingMode, SKActionTimingMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKActionTimingMode.!=(SKActionTimingMode,SKActionTimingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.float()", { SKAttributeType.float } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.float()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.halfFloat()", { SKAttributeType.halfFloat } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.halfFloat()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.none()", { SKAttributeType.none } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть48(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.vectorFloat2()", { SKAttributeType.vectorFloat2 } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.vectorFloat2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.vectorFloat3()", { SKAttributeType.vectorFloat3 } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.vectorFloat3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.vectorFloat4()", { SKAttributeType.vectorFloat4 } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.vectorFloat4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.vectorHalfFloat2()", { SKAttributeType.vectorHalfFloat2 } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.vectorHalfFloat2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.vectorHalfFloat3()", { SKAttributeType.vectorHalfFloat3 } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.vectorHalfFloat3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.vectorHalfFloat4()", { SKAttributeType.vectorHalfFloat4 } as @Sendable () -> SKAttributeType)
    } else {
        try обработать("SpriteKit.SKAttributeType.vectorHalfFloat4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.rawValue(SKAttributeType)", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
    } else {
        try обработать("SpriteKit.SKAttributeType.rawValue(SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.init(rawValue:Int)", { SKAttributeType(rawValue: $0) } as @Sendable (Int) -> SKAttributeType?)
    } else {
        try обработать("SpriteKit.SKAttributeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)", { $0 != $1 } as @Sendable (SKAttributeType, SKAttributeType) -> Bool)
    } else {
        try обработать("SpriteKit.SKAttributeType.!=(SKAttributeType,SKAttributeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.add()", { SKBlendMode.add } as @Sendable () -> SKBlendMode)
    } else {
        try обработать("SpriteKit.SKBlendMode.add()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.init(rawValue:Int)", { SKBlendMode(rawValue: $0) } as @Sendable (Int) -> SKBlendMode?)
    } else {
        try обработать("SpriteKit.SKBlendMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)", { $0 != $1 } as @Sendable (SKBlendMode, SKBlendMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть96(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.alpha()", { SKBlendMode.alpha } as @Sendable () -> SKBlendMode)
    } else {
        try обработать("SpriteKit.SKBlendMode.alpha()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.init(rawValue:Int)", { SKBlendMode(rawValue: $0) } as @Sendable (Int) -> SKBlendMode?)
    } else {
        try обработать("SpriteKit.SKBlendMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)", { $0 != $1 } as @Sendable (SKBlendMode, SKBlendMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.multiply()", { SKBlendMode.multiply } as @Sendable () -> SKBlendMode)
    } else {
        try обработать("SpriteKit.SKBlendMode.multiply()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.init(rawValue:Int)", { SKBlendMode(rawValue: $0) } as @Sendable (Int) -> SKBlendMode?)
    } else {
        try обработать("SpriteKit.SKBlendMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)", { $0 != $1 } as @Sendable (SKBlendMode, SKBlendMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.multiplyAlpha()", { SKBlendMode.multiplyAlpha } as @Sendable () -> SKBlendMode)
    } else {
        try обработать("SpriteKit.SKBlendMode.multiplyAlpha()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.init(rawValue:Int)", { SKBlendMode(rawValue: $0) } as @Sendable (Int) -> SKBlendMode?)
    } else {
        try обработать("SpriteKit.SKBlendMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)", { $0 != $1 } as @Sendable (SKBlendMode, SKBlendMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.multiplyX2()", { SKBlendMode.multiplyX2 } as @Sendable () -> SKBlendMode)
    } else {
        try обработать("SpriteKit.SKBlendMode.multiplyX2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.init(rawValue:Int)", { SKBlendMode(rawValue: $0) } as @Sendable (Int) -> SKBlendMode?)
    } else {
        try обработать("SpriteKit.SKBlendMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)", { $0 != $1 } as @Sendable (SKBlendMode, SKBlendMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.replace()", { SKBlendMode.replace } as @Sendable () -> SKBlendMode)
    } else {
        try обработать("SpriteKit.SKBlendMode.replace()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.init(rawValue:Int)", { SKBlendMode(rawValue: $0) } as @Sendable (Int) -> SKBlendMode?)
    } else {
        try обработать("SpriteKit.SKBlendMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)", { $0 != $1 } as @Sendable (SKBlendMode, SKBlendMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.screen()", { SKBlendMode.screen } as @Sendable () -> SKBlendMode)
    } else {
        try обработать("SpriteKit.SKBlendMode.screen()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.init(rawValue:Int)", { SKBlendMode(rawValue: $0) } as @Sendable (Int) -> SKBlendMode?)
    } else {
        try обработать("SpriteKit.SKBlendMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)", { $0 != $1 } as @Sendable (SKBlendMode, SKBlendMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.subtract()", { SKBlendMode.subtract } as @Sendable () -> SKBlendMode)
    } else {
        try обработать("SpriteKit.SKBlendMode.subtract()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.rawValue(SKBlendMode)", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
    } else {
        try обработать("SpriteKit.SKBlendMode.rawValue(SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.init(rawValue:Int)", { SKBlendMode(rawValue: $0) } as @Sendable (Int) -> SKBlendMode?)
    } else {
        try обработать("SpriteKit.SKBlendMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)", { $0 != $1 } as @Sendable (SKBlendMode, SKBlendMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKBlendMode.!=(SKBlendMode,SKBlendMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.linear()", { SKInterpolationMode.linear } as @Sendable () -> SKInterpolationMode)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.linear()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.rawValue(SKInterpolationMode)", { $0.rawValue } as @Sendable (SKInterpolationMode) -> Int)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.rawValue(SKInterpolationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.init(rawValue:Int)", { SKInterpolationMode(rawValue: $0) } as @Sendable (Int) -> SKInterpolationMode?)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.!=(SKInterpolationMode,SKInterpolationMode)", { $0 != $1 } as @Sendable (SKInterpolationMode, SKInterpolationMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.!=(SKInterpolationMode,SKInterpolationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.spline()", { SKInterpolationMode.spline } as @Sendable () -> SKInterpolationMode)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.spline()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.rawValue(SKInterpolationMode)", { $0.rawValue } as @Sendable (SKInterpolationMode) -> Int)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.rawValue(SKInterpolationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.init(rawValue:Int)", { SKInterpolationMode(rawValue: $0) } as @Sendable (Int) -> SKInterpolationMode?)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.!=(SKInterpolationMode,SKInterpolationMode)", { $0 != $1 } as @Sendable (SKInterpolationMode, SKInterpolationMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.!=(SKInterpolationMode,SKInterpolationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.step()", { SKInterpolationMode.step } as @Sendable () -> SKInterpolationMode)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.step()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.rawValue(SKInterpolationMode)", { $0.rawValue } as @Sendable (SKInterpolationMode) -> Int)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.rawValue(SKInterpolationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.init(rawValue:Int)", { SKInterpolationMode(rawValue: $0) } as @Sendable (Int) -> SKInterpolationMode?)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKInterpolationMode.!=(SKInterpolationMode,SKInterpolationMode)", { $0 != $1 } as @Sendable (SKInterpolationMode, SKInterpolationMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKInterpolationMode.!=(SKInterpolationMode,SKInterpolationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.center()", { SKLabelHorizontalAlignmentMode.center } as @Sendable () -> SKLabelHorizontalAlignmentMode)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.center()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.rawValue(SKLabelHorizontalAlignmentMode)", { $0.rawValue } as @Sendable (SKLabelHorizontalAlignmentMode) -> Int)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.rawValue(SKLabelHorizontalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.init(rawValue:Int)", { SKLabelHorizontalAlignmentMode(rawValue: $0) } as @Sendable (Int) -> SKLabelHorizontalAlignmentMode?)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.!=(SKLabelHorizontalAlignmentMode,SKLabelHorizontalAlignmentMode)", { $0 != $1 } as @Sendable (SKLabelHorizontalAlignmentMode, SKLabelHorizontalAlignmentMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.!=(SKLabelHorizontalAlignmentMode,SKLabelHorizontalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.left()", { SKLabelHorizontalAlignmentMode.left } as @Sendable () -> SKLabelHorizontalAlignmentMode)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.left()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.rawValue(SKLabelHorizontalAlignmentMode)", { $0.rawValue } as @Sendable (SKLabelHorizontalAlignmentMode) -> Int)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.rawValue(SKLabelHorizontalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.init(rawValue:Int)", { SKLabelHorizontalAlignmentMode(rawValue: $0) } as @Sendable (Int) -> SKLabelHorizontalAlignmentMode?)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.!=(SKLabelHorizontalAlignmentMode,SKLabelHorizontalAlignmentMode)", { $0 != $1 } as @Sendable (SKLabelHorizontalAlignmentMode, SKLabelHorizontalAlignmentMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.!=(SKLabelHorizontalAlignmentMode,SKLabelHorizontalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.right()", { SKLabelHorizontalAlignmentMode.right } as @Sendable () -> SKLabelHorizontalAlignmentMode)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.right()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.rawValue(SKLabelHorizontalAlignmentMode)", { $0.rawValue } as @Sendable (SKLabelHorizontalAlignmentMode) -> Int)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.rawValue(SKLabelHorizontalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.init(rawValue:Int)", { SKLabelHorizontalAlignmentMode(rawValue: $0) } as @Sendable (Int) -> SKLabelHorizontalAlignmentMode?)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelHorizontalAlignmentMode.!=(SKLabelHorizontalAlignmentMode,SKLabelHorizontalAlignmentMode)", { $0 != $1 } as @Sendable (SKLabelHorizontalAlignmentMode, SKLabelHorizontalAlignmentMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKLabelHorizontalAlignmentMode.!=(SKLabelHorizontalAlignmentMode,SKLabelHorizontalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.baseline()", { SKLabelVerticalAlignmentMode.baseline } as @Sendable () -> SKLabelVerticalAlignmentMode)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.baseline()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)", { $0.rawValue } as @Sendable (SKLabelVerticalAlignmentMode) -> Int)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.init(rawValue:Int)", { SKLabelVerticalAlignmentMode(rawValue: $0) } as @Sendable (Int) -> SKLabelVerticalAlignmentMode?)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.!=(SKLabelVerticalAlignmentMode,SKLabelVerticalAlignmentMode)", { $0 != $1 } as @Sendable (SKLabelVerticalAlignmentMode, SKLabelVerticalAlignmentMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.!=(SKLabelVerticalAlignmentMode,SKLabelVerticalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.bottom()", { SKLabelVerticalAlignmentMode.bottom } as @Sendable () -> SKLabelVerticalAlignmentMode)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.bottom()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)", { $0.rawValue } as @Sendable (SKLabelVerticalAlignmentMode) -> Int)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.init(rawValue:Int)", { SKLabelVerticalAlignmentMode(rawValue: $0) } as @Sendable (Int) -> SKLabelVerticalAlignmentMode?)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.!=(SKLabelVerticalAlignmentMode,SKLabelVerticalAlignmentMode)", { $0 != $1 } as @Sendable (SKLabelVerticalAlignmentMode, SKLabelVerticalAlignmentMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.!=(SKLabelVerticalAlignmentMode,SKLabelVerticalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.center()", { SKLabelVerticalAlignmentMode.center } as @Sendable () -> SKLabelVerticalAlignmentMode)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.center()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)", { $0.rawValue } as @Sendable (SKLabelVerticalAlignmentMode) -> Int)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.init(rawValue:Int)", { SKLabelVerticalAlignmentMode(rawValue: $0) } as @Sendable (Int) -> SKLabelVerticalAlignmentMode?)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.!=(SKLabelVerticalAlignmentMode,SKLabelVerticalAlignmentMode)", { $0 != $1 } as @Sendable (SKLabelVerticalAlignmentMode, SKLabelVerticalAlignmentMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.!=(SKLabelVerticalAlignmentMode,SKLabelVerticalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.top()", { SKLabelVerticalAlignmentMode.top } as @Sendable () -> SKLabelVerticalAlignmentMode)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.top()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)", { $0.rawValue } as @Sendable (SKLabelVerticalAlignmentMode) -> Int)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.init(rawValue:Int)", { SKLabelVerticalAlignmentMode(rawValue: $0) } as @Sendable (Int) -> SKLabelVerticalAlignmentMode?)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKLabelVerticalAlignmentMode.!=(SKLabelVerticalAlignmentMode,SKLabelVerticalAlignmentMode)", { $0 != $1 } as @Sendable (SKLabelVerticalAlignmentMode, SKLabelVerticalAlignmentMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKLabelVerticalAlignmentMode.!=(SKLabelVerticalAlignmentMode,SKLabelVerticalAlignmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.dontCare()", { SKParticleRenderOrder.dontCare } as @Sendable () -> SKParticleRenderOrder)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.dontCare()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.rawValue(SKParticleRenderOrder)", { $0.rawValue } as @Sendable (SKParticleRenderOrder) -> UInt)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.rawValue(SKParticleRenderOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.init(rawValue:UInt)", { SKParticleRenderOrder(rawValue: $0) } as @Sendable (UInt) -> SKParticleRenderOrder?)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.!=(SKParticleRenderOrder,SKParticleRenderOrder)", { $0 != $1 } as @Sendable (SKParticleRenderOrder, SKParticleRenderOrder) -> Bool)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.!=(SKParticleRenderOrder,SKParticleRenderOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.oldestFirst()", { SKParticleRenderOrder.oldestFirst } as @Sendable () -> SKParticleRenderOrder)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.oldestFirst()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.rawValue(SKParticleRenderOrder)", { $0.rawValue } as @Sendable (SKParticleRenderOrder) -> UInt)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.rawValue(SKParticleRenderOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.init(rawValue:UInt)", { SKParticleRenderOrder(rawValue: $0) } as @Sendable (UInt) -> SKParticleRenderOrder?)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.!=(SKParticleRenderOrder,SKParticleRenderOrder)", { $0 != $1 } as @Sendable (SKParticleRenderOrder, SKParticleRenderOrder) -> Bool)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.!=(SKParticleRenderOrder,SKParticleRenderOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.oldestLast()", { SKParticleRenderOrder.oldestLast } as @Sendable () -> SKParticleRenderOrder)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.oldestLast()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.rawValue(SKParticleRenderOrder)", { $0.rawValue } as @Sendable (SKParticleRenderOrder) -> UInt)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.rawValue(SKParticleRenderOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.init(rawValue:UInt)", { SKParticleRenderOrder(rawValue: $0) } as @Sendable (UInt) -> SKParticleRenderOrder?)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKParticleRenderOrder.!=(SKParticleRenderOrder,SKParticleRenderOrder)", { $0 != $1 } as @Sendable (SKParticleRenderOrder, SKParticleRenderOrder) -> Bool)
    } else {
        try обработать("SpriteKit.SKParticleRenderOrder.!=(SKParticleRenderOrder,SKParticleRenderOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть240(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKRepeatMode.clamp()", { SKRepeatMode.clamp } as @Sendable () -> SKRepeatMode)
    } else {
        try обработать("SpriteKit.SKRepeatMode.clamp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKRepeatMode.rawValue(SKRepeatMode)", { $0.rawValue } as @Sendable (SKRepeatMode) -> Int)
    } else {
        try обработать("SpriteKit.SKRepeatMode.rawValue(SKRepeatMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKRepeatMode.init(rawValue:Int)", { SKRepeatMode(rawValue: $0) } as @Sendable (Int) -> SKRepeatMode?)
    } else {
        try обработать("SpriteKit.SKRepeatMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKRepeatMode.!=(SKRepeatMode,SKRepeatMode)", { $0 != $1 } as @Sendable (SKRepeatMode, SKRepeatMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKRepeatMode.!=(SKRepeatMode,SKRepeatMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKRepeatMode.loop()", { SKRepeatMode.loop } as @Sendable () -> SKRepeatMode)
    } else {
        try обработать("SpriteKit.SKRepeatMode.loop()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKRepeatMode.rawValue(SKRepeatMode)", { $0.rawValue } as @Sendable (SKRepeatMode) -> Int)
    } else {
        try обработать("SpriteKit.SKRepeatMode.rawValue(SKRepeatMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKRepeatMode.init(rawValue:Int)", { SKRepeatMode(rawValue: $0) } as @Sendable (Int) -> SKRepeatMode?)
    } else {
        try обработать("SpriteKit.SKRepeatMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKRepeatMode.!=(SKRepeatMode,SKRepeatMode)", { $0 != $1 } as @Sendable (SKRepeatMode, SKRepeatMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKRepeatMode.!=(SKRepeatMode,SKRepeatMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.aspectFill()", { SKSceneScaleMode.aspectFill } as @Sendable () -> SKSceneScaleMode)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.aspectFill()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)", { $0.rawValue } as @Sendable (SKSceneScaleMode) -> Int)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.init(rawValue:Int)", { SKSceneScaleMode(rawValue: $0) } as @Sendable (Int) -> SKSceneScaleMode?)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.!=(SKSceneScaleMode,SKSceneScaleMode)", { $0 != $1 } as @Sendable (SKSceneScaleMode, SKSceneScaleMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.!=(SKSceneScaleMode,SKSceneScaleMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.aspectFit()", { SKSceneScaleMode.aspectFit } as @Sendable () -> SKSceneScaleMode)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.aspectFit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)", { $0.rawValue } as @Sendable (SKSceneScaleMode) -> Int)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.init(rawValue:Int)", { SKSceneScaleMode(rawValue: $0) } as @Sendable (Int) -> SKSceneScaleMode?)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.!=(SKSceneScaleMode,SKSceneScaleMode)", { $0 != $1 } as @Sendable (SKSceneScaleMode, SKSceneScaleMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.!=(SKSceneScaleMode,SKSceneScaleMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.fill()", { SKSceneScaleMode.fill } as @Sendable () -> SKSceneScaleMode)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.fill()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)", { $0.rawValue } as @Sendable (SKSceneScaleMode) -> Int)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.init(rawValue:Int)", { SKSceneScaleMode(rawValue: $0) } as @Sendable (Int) -> SKSceneScaleMode?)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.!=(SKSceneScaleMode,SKSceneScaleMode)", { $0 != $1 } as @Sendable (SKSceneScaleMode, SKSceneScaleMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.!=(SKSceneScaleMode,SKSceneScaleMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.resizeFill()", { SKSceneScaleMode.resizeFill } as @Sendable () -> SKSceneScaleMode)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.resizeFill()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)", { $0.rawValue } as @Sendable (SKSceneScaleMode) -> Int)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.init(rawValue:Int)", { SKSceneScaleMode(rawValue: $0) } as @Sendable (Int) -> SKSceneScaleMode?)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKSceneScaleMode.!=(SKSceneScaleMode,SKSceneScaleMode)", { $0 != $1 } as @Sendable (SKSceneScaleMode, SKSceneScaleMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKSceneScaleMode.!=(SKSceneScaleMode,SKSceneScaleMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTextureFilteringMode.linear()", { SKTextureFilteringMode.linear } as @Sendable () -> SKTextureFilteringMode)
    } else {
        try обработать("SpriteKit.SKTextureFilteringMode.linear()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTextureFilteringMode.rawValue(SKTextureFilteringMode)", { $0.rawValue } as @Sendable (SKTextureFilteringMode) -> Int)
    } else {
        try обработать("SpriteKit.SKTextureFilteringMode.rawValue(SKTextureFilteringMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTextureFilteringMode.init(rawValue:Int)", { SKTextureFilteringMode(rawValue: $0) } as @Sendable (Int) -> SKTextureFilteringMode?)
    } else {
        try обработать("SpriteKit.SKTextureFilteringMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTextureFilteringMode.!=(SKTextureFilteringMode,SKTextureFilteringMode)", { $0 != $1 } as @Sendable (SKTextureFilteringMode, SKTextureFilteringMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKTextureFilteringMode.!=(SKTextureFilteringMode,SKTextureFilteringMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть288(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTextureFilteringMode.nearest()", { SKTextureFilteringMode.nearest } as @Sendable () -> SKTextureFilteringMode)
    } else {
        try обработать("SpriteKit.SKTextureFilteringMode.nearest()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTextureFilteringMode.rawValue(SKTextureFilteringMode)", { $0.rawValue } as @Sendable (SKTextureFilteringMode) -> Int)
    } else {
        try обработать("SpriteKit.SKTextureFilteringMode.rawValue(SKTextureFilteringMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTextureFilteringMode.init(rawValue:Int)", { SKTextureFilteringMode(rawValue: $0) } as @Sendable (Int) -> SKTextureFilteringMode?)
    } else {
        try обработать("SpriteKit.SKTextureFilteringMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTextureFilteringMode.!=(SKTextureFilteringMode,SKTextureFilteringMode)", { $0 != $1 } as @Sendable (SKTextureFilteringMode, SKTextureFilteringMode) -> Bool)
    } else {
        try обработать("SpriteKit.SKTextureFilteringMode.!=(SKTextureFilteringMode,SKTextureFilteringMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyAll()", { SKTileAdjacencyMask.adjacencyAll } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyAll()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyDown()", { SKTileAdjacencyMask.adjacencyDown } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyDown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyDownEdge()", { SKTileAdjacencyMask.adjacencyDownEdge } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyDownEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyLeft()", { SKTileAdjacencyMask.adjacencyLeft } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyLeftEdge()", { SKTileAdjacencyMask.adjacencyLeftEdge } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyLeftEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyLowerLeft()", { SKTileAdjacencyMask.adjacencyLowerLeft } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyLowerLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть336(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyLowerLeftCorner()", { SKTileAdjacencyMask.adjacencyLowerLeftCorner } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyLowerLeftCorner()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyLowerLeftEdge()", { SKTileAdjacencyMask.adjacencyLowerLeftEdge } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyLowerLeftEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyLowerRight()", { SKTileAdjacencyMask.adjacencyLowerRight } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyLowerRight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyLowerRightCorner()", { SKTileAdjacencyMask.adjacencyLowerRightCorner } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyLowerRightCorner()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyLowerRightEdge()", { SKTileAdjacencyMask.adjacencyLowerRightEdge } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyLowerRightEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyRight()", { SKTileAdjacencyMask.adjacencyRight } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyRight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyRightEdge()", { SKTileAdjacencyMask.adjacencyRightEdge } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyRightEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть384(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyUp()", { SKTileAdjacencyMask.adjacencyUp } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyUp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyUpEdge()", { SKTileAdjacencyMask.adjacencyUpEdge } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyUpEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyUpperLeft()", { SKTileAdjacencyMask.adjacencyUpperLeft } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyUpperLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyUpperLeftCorner()", { SKTileAdjacencyMask.adjacencyUpperLeftCorner } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyUpperLeftCorner()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyUpperLeftEdge()", { SKTileAdjacencyMask.adjacencyUpperLeftEdge } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyUpperLeftEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyUpperRight()", { SKTileAdjacencyMask.adjacencyUpperRight } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyUpperRight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyUpperRightCorner()", { SKTileAdjacencyMask.adjacencyUpperRightCorner } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyUpperRightCorner()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть432(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.adjacencyUpperRightEdge()", { SKTileAdjacencyMask.adjacencyUpperRightEdge } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.adjacencyUpperRightEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyAll()", { SKTileAdjacencyMask.hexFlatAdjacencyAll } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyAll()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyDown()", { SKTileAdjacencyMask.hexFlatAdjacencyDown } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyDown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyLowerLeft()", { SKTileAdjacencyMask.hexFlatAdjacencyLowerLeft } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyLowerLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyLowerRight()", { SKTileAdjacencyMask.hexFlatAdjacencyLowerRight } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyLowerRight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyUp()", { SKTileAdjacencyMask.hexFlatAdjacencyUp } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyUp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyUpperLeft()", { SKTileAdjacencyMask.hexFlatAdjacencyUpperLeft } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyUpperLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть480(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyUpperRight()", { SKTileAdjacencyMask.hexFlatAdjacencyUpperRight } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexFlatAdjacencyUpperRight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyAdd()", { SKTileAdjacencyMask.hexPointyAdjacencyAdd } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyAdd()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyLeft()", { SKTileAdjacencyMask.hexPointyAdjacencyLeft } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyLowerLeft()", { SKTileAdjacencyMask.hexPointyAdjacencyLowerLeft } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyLowerLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyLowerRight()", { SKTileAdjacencyMask.hexPointyAdjacencyLowerRight } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyLowerRight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyRight()", { SKTileAdjacencyMask.hexPointyAdjacencyRight } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyRight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyUpperLeft()", { SKTileAdjacencyMask.hexPointyAdjacencyUpperLeft } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyUpperLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyUpperRight()", { SKTileAdjacencyMask.hexPointyAdjacencyUpperRight } as @Sendable () -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.hexPointyAdjacencyUpperRight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)", { SKTileAdjacencyMask(rawValue: $0) } as @Sendable (UInt) -> SKTileAdjacencyMask)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)", { $0 != $1 } as @Sendable (SKTileAdjacencyMask, SKTileAdjacencyMask) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileAdjacencyMask.!=(SKTileAdjacencyMask,SKTileAdjacencyMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.rotation0()", { SKTileDefinitionRotation.rotation0 } as @Sendable () -> SKTileDefinitionRotation)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.rotation0()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)", { $0.rawValue } as @Sendable (SKTileDefinitionRotation) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.init(rawValue:UInt)", { SKTileDefinitionRotation(rawValue: $0) } as @Sendable (UInt) -> SKTileDefinitionRotation?)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.!=(SKTileDefinitionRotation,SKTileDefinitionRotation)", { $0 != $1 } as @Sendable (SKTileDefinitionRotation, SKTileDefinitionRotation) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.!=(SKTileDefinitionRotation,SKTileDefinitionRotation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.rotation180()", { SKTileDefinitionRotation.rotation180 } as @Sendable () -> SKTileDefinitionRotation)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.rotation180()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)", { $0.rawValue } as @Sendable (SKTileDefinitionRotation) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.init(rawValue:UInt)", { SKTileDefinitionRotation(rawValue: $0) } as @Sendable (UInt) -> SKTileDefinitionRotation?)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.!=(SKTileDefinitionRotation,SKTileDefinitionRotation)", { $0 != $1 } as @Sendable (SKTileDefinitionRotation, SKTileDefinitionRotation) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.!=(SKTileDefinitionRotation,SKTileDefinitionRotation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.rotation270()", { SKTileDefinitionRotation.rotation270 } as @Sendable () -> SKTileDefinitionRotation)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.rotation270()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)", { $0.rawValue } as @Sendable (SKTileDefinitionRotation) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.init(rawValue:UInt)", { SKTileDefinitionRotation(rawValue: $0) } as @Sendable (UInt) -> SKTileDefinitionRotation?)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.!=(SKTileDefinitionRotation,SKTileDefinitionRotation)", { $0 != $1 } as @Sendable (SKTileDefinitionRotation, SKTileDefinitionRotation) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.!=(SKTileDefinitionRotation,SKTileDefinitionRotation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.rotation90()", { SKTileDefinitionRotation.rotation90 } as @Sendable () -> SKTileDefinitionRotation)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.rotation90()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)", { $0.rawValue } as @Sendable (SKTileDefinitionRotation) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.init(rawValue:UInt)", { SKTileDefinitionRotation(rawValue: $0) } as @Sendable (UInt) -> SKTileDefinitionRotation?)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileDefinitionRotation.!=(SKTileDefinitionRotation,SKTileDefinitionRotation)", { $0 != $1 } as @Sendable (SKTileDefinitionRotation, SKTileDefinitionRotation) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileDefinitionRotation.!=(SKTileDefinitionRotation,SKTileDefinitionRotation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.grid()", { SKTileSetType.grid } as @Sendable () -> SKTileSetType)
    } else {
        try обработать("SpriteKit.SKTileSetType.grid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.rawValue(SKTileSetType)", { $0.rawValue } as @Sendable (SKTileSetType) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileSetType.rawValue(SKTileSetType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.init(rawValue:UInt)", { SKTileSetType(rawValue: $0) } as @Sendable (UInt) -> SKTileSetType?)
    } else {
        try обработать("SpriteKit.SKTileSetType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.!=(SKTileSetType,SKTileSetType)", { $0 != $1 } as @Sendable (SKTileSetType, SKTileSetType) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileSetType.!=(SKTileSetType,SKTileSetType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.hexagonalFlat()", { SKTileSetType.hexagonalFlat } as @Sendable () -> SKTileSetType)
    } else {
        try обработать("SpriteKit.SKTileSetType.hexagonalFlat()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.rawValue(SKTileSetType)", { $0.rawValue } as @Sendable (SKTileSetType) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileSetType.rawValue(SKTileSetType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.init(rawValue:UInt)", { SKTileSetType(rawValue: $0) } as @Sendable (UInt) -> SKTileSetType?)
    } else {
        try обработать("SpriteKit.SKTileSetType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.!=(SKTileSetType,SKTileSetType)", { $0 != $1 } as @Sendable (SKTileSetType, SKTileSetType) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileSetType.!=(SKTileSetType,SKTileSetType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.hexagonalPointy()", { SKTileSetType.hexagonalPointy } as @Sendable () -> SKTileSetType)
    } else {
        try обработать("SpriteKit.SKTileSetType.hexagonalPointy()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.rawValue(SKTileSetType)", { $0.rawValue } as @Sendable (SKTileSetType) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileSetType.rawValue(SKTileSetType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.init(rawValue:UInt)", { SKTileSetType(rawValue: $0) } as @Sendable (UInt) -> SKTileSetType?)
    } else {
        try обработать("SpriteKit.SKTileSetType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.!=(SKTileSetType,SKTileSetType)", { $0 != $1 } as @Sendable (SKTileSetType, SKTileSetType) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileSetType.!=(SKTileSetType,SKTileSetType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.isometric()", { SKTileSetType.isometric } as @Sendable () -> SKTileSetType)
    } else {
        try обработать("SpriteKit.SKTileSetType.isometric()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.rawValue(SKTileSetType)", { $0.rawValue } as @Sendable (SKTileSetType) -> UInt)
    } else {
        try обработать("SpriteKit.SKTileSetType.rawValue(SKTileSetType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.init(rawValue:UInt)", { SKTileSetType(rawValue: $0) } as @Sendable (UInt) -> SKTileSetType?)
    } else {
        try обработать("SpriteKit.SKTileSetType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTileSetType.!=(SKTileSetType,SKTileSetType)", { $0 != $1 } as @Sendable (SKTileSetType, SKTileSetType) -> Bool)
    } else {
        try обработать("SpriteKit.SKTileSetType.!=(SKTileSetType,SKTileSetType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.down()", { SKTransitionDirection.down } as @Sendable () -> SKTransitionDirection)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.down()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)", { $0.rawValue } as @Sendable (SKTransitionDirection) -> Int)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.init(rawValue:Int)", { SKTransitionDirection(rawValue: $0) } as @Sendable (Int) -> SKTransitionDirection?)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.!=(SKTransitionDirection,SKTransitionDirection)", { $0 != $1 } as @Sendable (SKTransitionDirection, SKTransitionDirection) -> Bool)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.!=(SKTransitionDirection,SKTransitionDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.left()", { SKTransitionDirection.left } as @Sendable () -> SKTransitionDirection)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.left()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)", { $0.rawValue } as @Sendable (SKTransitionDirection) -> Int)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.init(rawValue:Int)", { SKTransitionDirection(rawValue: $0) } as @Sendable (Int) -> SKTransitionDirection?)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.!=(SKTransitionDirection,SKTransitionDirection)", { $0 != $1 } as @Sendable (SKTransitionDirection, SKTransitionDirection) -> Bool)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.!=(SKTransitionDirection,SKTransitionDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.right()", { SKTransitionDirection.right } as @Sendable () -> SKTransitionDirection)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.right()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)", { $0.rawValue } as @Sendable (SKTransitionDirection) -> Int)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.init(rawValue:Int)", { SKTransitionDirection(rawValue: $0) } as @Sendable (Int) -> SKTransitionDirection?)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.!=(SKTransitionDirection,SKTransitionDirection)", { $0 != $1 } as @Sendable (SKTransitionDirection, SKTransitionDirection) -> Bool)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.!=(SKTransitionDirection,SKTransitionDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.up()", { SKTransitionDirection.up } as @Sendable () -> SKTransitionDirection)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.up()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)", { $0.rawValue } as @Sendable (SKTransitionDirection) -> Int)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.init(rawValue:Int)", { SKTransitionDirection(rawValue: $0) } as @Sendable (Int) -> SKTransitionDirection?)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKTransitionDirection.!=(SKTransitionDirection,SKTransitionDirection)", { $0 != $1 } as @Sendable (SKTransitionDirection, SKTransitionDirection) -> Bool)
    } else {
        try обработать("SpriteKit.SKTransitionDirection.!=(SKTransitionDirection,SKTransitionDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
}
@MainActor func часть624(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.float()", { SKUniformType.float } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.float()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.floatMatrix2()", { SKUniformType.floatMatrix2 } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.floatMatrix2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.floatMatrix3()", { SKUniformType.floatMatrix3 } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.floatMatrix3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.floatMatrix4()", { SKUniformType.floatMatrix4 } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.floatMatrix4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.floatVector2()", { SKUniformType.floatVector2 } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.floatVector2()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.floatVector3()", { SKUniformType.floatVector3 } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.floatVector3()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.floatVector4()", { SKUniformType.floatVector4 } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.floatVector4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
}
@MainActor func часть672(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.none()", { SKUniformType.none } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.texture()", { SKUniformType.texture } as @Sendable () -> SKUniformType)
    } else {
        try обработать("SpriteKit.SKUniformType.texture()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.rawValue(SKUniformType)", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    } else {
        try обработать("SpriteKit.SKUniformType.rawValue(SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.init(rawValue:Int)", { SKUniformType(rawValue: $0) } as @Sendable (Int) -> SKUniformType?)
    } else {
        try обработать("SpriteKit.SKUniformType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)", { $0 != $1 } as @Sendable (SKUniformType, SKUniformType) -> Bool)
    } else {
        try обработать("SpriteKit.SKUniformType.!=(SKUniformType,SKUniformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.showsDrawCount()", { SpriteView.DebugOptions.showsDrawCount } as @Sendable () -> SpriteView.DebugOptions)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.rawValue(SpriteView.DebugOptions)", { $0.rawValue } as @Sendable (SpriteView.DebugOptions) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.init(rawValue:Int)", { SpriteView.DebugOptions(rawValue: $0) } as @Sendable (Int) -> SpriteView.DebugOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)", { $0 != $1 } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.showsFPS()", { SpriteView.DebugOptions.showsFPS } as @Sendable () -> SpriteView.DebugOptions)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.rawValue(SpriteView.DebugOptions)", { $0.rawValue } as @Sendable (SpriteView.DebugOptions) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.init(rawValue:Int)", { SpriteView.DebugOptions(rawValue: $0) } as @Sendable (Int) -> SpriteView.DebugOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)", { $0 != $1 } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.showsFields()", { SpriteView.DebugOptions.showsFields } as @Sendable () -> SpriteView.DebugOptions)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.rawValue(SpriteView.DebugOptions)", { $0.rawValue } as @Sendable (SpriteView.DebugOptions) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.init(rawValue:Int)", { SpriteView.DebugOptions(rawValue: $0) } as @Sendable (Int) -> SpriteView.DebugOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)", { $0 != $1 } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.showsNodeCount()", { SpriteView.DebugOptions.showsNodeCount } as @Sendable () -> SpriteView.DebugOptions)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.rawValue(SpriteView.DebugOptions)", { $0.rawValue } as @Sendable (SpriteView.DebugOptions) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.init(rawValue:Int)", { SpriteView.DebugOptions(rawValue: $0) } as @Sendable (Int) -> SpriteView.DebugOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)", { $0 != $1 } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.showsPhysics()", { SpriteView.DebugOptions.showsPhysics } as @Sendable () -> SpriteView.DebugOptions)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.rawValue(SpriteView.DebugOptions)", { $0.rawValue } as @Sendable (SpriteView.DebugOptions) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.init(rawValue:Int)", { SpriteView.DebugOptions(rawValue: $0) } as @Sendable (Int) -> SpriteView.DebugOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)", { $0 != $1 } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть720(_ память: inout ПамятьAPI) throws {
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.showsQuadCount()", { SpriteView.DebugOptions.showsQuadCount } as @Sendable () -> SpriteView.DebugOptions)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.rawValue(SpriteView.DebugOptions)", { $0.rawValue } as @Sendable (SpriteView.DebugOptions) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.init(rawValue:Int)", { SpriteView.DebugOptions(rawValue: $0) } as @Sendable (Int) -> SpriteView.DebugOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)", { $0 != $1 } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.Options.allowsTransparency()", { SpriteView.Options.allowsTransparency } as @Sendable () -> SpriteView.Options)
    try выполнить(&память, "SpriteKit.SpriteView.Options.rawValue(SpriteView.Options)", { $0.rawValue } as @Sendable (SpriteView.Options) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.Options.init(rawValue:Int)", { SpriteView.Options(rawValue: $0) } as @Sendable (Int) -> SpriteView.Options)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.Options.!=(SpriteView.Options,SpriteView.Options)", { $0 != $1 } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.Options.!=(SpriteView.Options,SpriteView.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.Options.ignoresSiblingOrder()", { SpriteView.Options.ignoresSiblingOrder } as @Sendable () -> SpriteView.Options)
    try выполнить(&память, "SpriteKit.SpriteView.Options.rawValue(SpriteView.Options)", { $0.rawValue } as @Sendable (SpriteView.Options) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.Options.init(rawValue:Int)", { SpriteView.Options(rawValue: $0) } as @Sendable (Int) -> SpriteView.Options)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.Options.!=(SpriteView.Options,SpriteView.Options)", { $0 != $1 } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.Options.!=(SpriteView.Options,SpriteView.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try освободить(&память)
    try освободить(&память)
    try освободить(&память)
    try выполнить(&память, "SpriteKit.SpriteView.Options.shouldCullNonVisibleNodes()", { SpriteView.Options.shouldCullNonVisibleNodes } as @Sendable () -> SpriteView.Options)
    try выполнить(&память, "SpriteKit.SpriteView.Options.rawValue(SpriteView.Options)", { $0.rawValue } as @Sendable (SpriteView.Options) -> Int)
    try выполнить(&память, "SpriteKit.SpriteView.Options.init(rawValue:Int)", { SpriteView.Options(rawValue: $0) } as @Sendable (Int) -> SpriteView.Options)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SpriteKit.SpriteView.Options.!=(SpriteView.Options,SpriteView.Options)", { $0 != $1 } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool)
    } else {
        try обработать("SpriteKit.SpriteView.Options.!=(SpriteView.Options,SpriteView.Options)") { _ in throw ПамятьAPI.Отказ.имя }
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
    guard getchar() == EOF else { throw Отказ.поток }
} catch {
    exit(2)
}
